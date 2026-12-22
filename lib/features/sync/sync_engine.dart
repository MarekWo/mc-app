// Follows GET /api/v1/sync into one DataDb (one server + radio).
//
// Events say what changed, not the new state (OpenAPI SyncEvent), so every
// page is turned into reads of the resources: message ids -> GET /messages,
// anything else -> GET /conversations. The cursor is stored in the same
// transaction as the data it covers, after the reads succeeded: a failed
// read leaves the cursor where it was and the next run repeats the page.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mc_api/mc_api.dart';

import '../../core/log.dart';
import '../../core/net/http.dart';
import 'db/data_db.dart';
import 'sync_source.dart';

/// Outcome of one [SyncEngine.syncOnce].
sealed class SyncOutcome {
  const SyncOutcome();
}

class SyncDone extends SyncOutcome {
  const SyncDone({required this.pages, required this.resynced});
  final int pages;
  final bool resynced;
}

/// The server now drives another radio (or its log was replaced with
/// another radio's): this database is not the right one. Open the database
/// of [radio] and sync that.
class SyncRadioChanged extends SyncOutcome {
  const SyncRadioChanged(this.radio);
  final String? radio;
}

class SyncEngine {
  SyncEngine({
    required this.db,
    required this.api,
    required this.radio,
    this.pageLimit = 500,
    this.prefetchConversations = 20,
    this.maxPages = 200,
    this.maxContactReads = 50,
  });

  final DataDb db;
  final SyncSource api;

  /// The radio [db] belongs to (null: the server had no radio yet).
  final String? radio;
  final int pageLimit;

  /// After a resync, how many of the most recent conversations get their
  /// newest messages stored at once (the rest load when opened).
  final int prefetchConversations;

  /// Safety stop for one run.
  final int maxPages;

  /// More changed contacts in one page than this: read all of them.
  final int maxContactReads;

  final _log = Log('sync');
  Future<SyncOutcome>? _running;
  bool _again = false;

  /// Sync runs and full contact loads, one at a time: a contact snapshot
  /// written after events newer than it would undo them.
  Future<void> _queue = Future.value();

  Future<T> _serial<T>(Future<T> Function() f) {
    final next = _queue.then((_) => f());
    _queue = next.then<void>((_) {}, onError: (_) {});
    return next;
  }

  /// Reads every contact and replaces the stored ones, between sync runs.
  Future<void> reloadContacts() => _serial(() async {
        final rows = await loadAllContacts(api);
        await db.replaceContacts(rows);
      });

  /// Runs the sync until the server says there is no more. Concurrent calls
  /// coalesce: a call during a run makes the run go once more.
  Future<SyncOutcome> syncOnce() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    final f = _loop();
    _running = f;
    return f.whenComplete(() => _running = null);
  }

  Future<SyncOutcome> _loop() async {
    SyncOutcome out;
    do {
      _again = false;
      out = await _serial(_run);
    } while (_again && out is SyncDone);
    return out;
  }

  Future<SyncOutcome> _run() async {
    var pages = 0;
    var resynced = false;
    var cursor = await db.getState('cursor');
    while (pages < maxPages) {
      final page = await api.sync(cursor, limit: pageLimit);
      pages++;
      if (!_sameRadio(page.radio, radio)) {
        _log.i('radio_changed', {'pages': pages});
        return SyncRadioChanged(page.radio);
      }
      if (page.resyncRequired) {
        _log.i('resync', {'reason': page.resyncReason});
        await _resync(page.cursor);
        resynced = true;
      } else {
        await _apply(page);
      }
      cursor = page.cursor;
      if (!page.more) break;
    }
    return SyncDone(pages: pages, resynced: resynced);
  }

  static bool _sameRadio(String? a, String? b) =>
      (a ?? '').toLowerCase() == (b ?? '').toLowerCase();

  /// Keep the cursor, drop local state, re-read the resources.
  Future<void> _resync(String cursor) async {
    // Contacts loaded before are read again with the rest (else the list and
    // the map would stay empty until the next manual refresh).
    final contacts = await db.contactsLoaded() ? await loadAllContacts(api) : null;
    final convs = await api.conversations();
    final rows = convs.map(conversationRow).toList();
    // Newest messages of the most recent conversations, for offline reading.
    final recent = [...convs]
      ..sort((a, b) => (b.lastMessage?.ts ?? 0).compareTo(a.lastMessage?.ts ?? 0));
    final msgRows = <MessagesCompanion>[];
    for (final c in recent.take(prefetchConversations)) {
      if (c.lastMessage == null) continue;
      final page = await _latestOrGone(c.id);
      if (page == null) {
        // Removed since the list was read: the next page of events says so.
        rows.removeWhere((r) => r.id.value == c.id);
        continue;
      }
      msgRows.addAll(page.messages.map(messageRow).nonNulls);
    }
    await db.transaction(() async {
      await db.clearData();
      if (contacts != null) await db.replaceContacts(contacts);
      await db.replaceConversations(rows);
      await db.upsertMessages(msgRows);
      await db.setState('cursor', cursor);
      await db.setState('radio', radio);
    });
  }

  /// The newest page of a conversation, or null when the server no longer
  /// has it (404 not_found): a channel removed, a contact deleted, a prefix
  /// conversation moved into its contact. Never a reason to stop the sync.
  Future<MessagePage?> _latestOrGone(String conversationId) async {
    try {
      return await api.latestMessages(conversationId);
    } catch (e) {
      if (!isGone(e)) rethrow;
      _log.i('conversation_gone', {'kind': conversationId.split(':').first});
      return null;
    }
  }

  Future<void> _apply(SyncPage page) async {
    final ids = <String>{};
    final cleared = <String>{};
    int? prunedChannels;
    int? prunedDms;
    final contactKeys = <String>{};
    final deletedContacts = <String>{};
    var allContacts = false;
    // A block or unblock this app wrote stored the contact already, so the
    // comparison below cannot see it: the backend leaves this flag.
    final blocklistFlag = await db.getState('blocklist_check');
    var blocklistDirty = blocklistFlag != null;
    // Set by a schema upgrade that added a conversation field.
    final reloadFlag = await db.getState('conversations_reload');
    var conversationsDirty = reloadFlag != null;
    for (final e in page.events) {
      switch (e.type) {
        case 'contact.changed' || 'contact.deleted' || 'contact.pending_changed':
          if (e.id == '*') {
            allContacts = true;
            conversationsDirty = true;
          } else {
            final key = e.id.toLowerCase();
            // A DM's name follows its contact; decided below once the
            // contact is read (unknown when contacts are not loaded).
            if (e.type == 'contact.deleted') {
              // Gone for good: not read (a cleanup deletes thousands).
              contactKeys.remove(key);
              deletedContacts.add(key);
              conversationsDirty = true;
            } else {
              deletedContacts.remove(key);
              contactKeys.add(key);
            }
          }
        case 'contacts.changed':
          allContacts = true;
          conversationsDirty = true;
        case 'message.added' || 'message.updated' || 'message.echoes_changed':
          final id = messageIdOf(e);
          if (id != null) ids.add(id);
          conversationsDirty = true;
        case 'blocklist.changed':
          // The conversations are read again only when it really changed.
          blocklistDirty = true;
        case 'channel.messages_cleared':
          if (!e.id.startsWith('slot:')) cleared.add('c:${e.id}');
          conversationsDirty = true;
        case 'conversation.relinked':
          final c = e.conversation;
          if (c != null) cleared.add(c);
          // Both sides of every move; a side that is gone answers 404.
          for (final (from, to) in movedPairs(e)) {
            cleared
              ..add(from)
              ..add(to);
          }
          conversationsDirty = true;
        case 'channel.removed':
          // The id moved from the name to the key (data.replaced_by): the
          // messages follow it on the server.
          final to = e.data?['replaced_by'];
          if (to is String && to.isNotEmpty) {
            cleared
              ..add('c:${e.id}')
              ..add('c:$to');
          }
          conversationsDirty = true;
        case 'messages.pruned':
          // Retention removed old messages on the server: drop our copies.
          final c = _intOf(e.data?['channel_before']);
          final d = _intOf(e.data?['dm_before']);
          if (c != null) prunedChannels = c;
          if (d != null) prunedDms = d;
          conversationsDirty = true;
        default:
          // read_marker.moved, channel.prefs_changed, contact.*, room.*, ...:
          // names, counts or flags of conversations may have changed. Unknown
          // types are treated the same way (cheap and always correct).
          conversationsDirty = true;
      }
    }
    final messages = <Message>[];
    final list = ids.toList();
    for (var i = 0; i < list.length; i += 200) {
      final end = i + 200 > list.length ? list.length : i + 200;
      messages.addAll(await api.messagesByIds(list.sublist(i, end)));
    }
    // Contacts only once they were loaded (the contacts screen or the map).
    List<ContactsCompanion>? allContactRows;
    final changedContacts = <ContactsCompanion>[];
    final goneContacts = <String>[...deletedContacts];
    final loaded = await db.contactsLoaded();
    if ((allContacts || contactKeys.isNotEmpty) && loaded) {
      if (allContacts || contactKeys.length > maxContactReads) {
        allContactRows = await loadAllContacts(api);
        conversationsDirty = true;
        blocklistDirty = true;
      } else {
        final keys = contactKeys.toList();
        for (var i = 0; i < keys.length; i += 10) {
          final chunk = keys.sublist(i, i + 10 > keys.length ? keys.length : i + 10);
          final got = await Future.wait(chunk.map(api.contact));
          for (var j = 0; j < chunk.length; j++) {
            final c = got[j];
            if (c == null) {
              goneContacts.add(chunk[j]);
              conversationsDirty = true;
            } else {
              final old = await db.contactRow(chunk[j]);
              if (old == null || old.name != c.name) conversationsDirty = true;
              // Blocked or unblocked (no event of its own).
              if (old == null || old.blocked != c.blocked) blocklistDirty = true;
              changedContacts.add(contactRow(c));
            }
          }
        }
      }
    } else if (contactKeys.isNotEmpty) {
      conversationsDirty = true;
      // Contacts not here to compare with: one of them may be (un)blocked.
      if (page.events.any((e) => e.type == 'contact.changed')) blocklistDirty = true;
    }
    // Blocked senders are in no list: drop what is stored of them; what an
    // unblock brings back is read again.
    Blocklist? blocked;
    String? blockedSnap;
    if (blocklistDirty) {
      final b = await api.blocklist();
      final snap = blocklistSnapshot(b);
      final prev = await db.getState('blocklist');
      if (snap != prev) {
        blocked = b;
        blockedSnap = snap;
        conversationsDirty = true;
        if (prev != null) {
          final (names, keys) = unblockedSince(prev, b);
          for (final k in keys) {
            cleared.add('d:$k');
          }
          if (names.isNotEmpty) {
            for (final c in await db.watchConversationRows().first) {
              if (c.kind == 'channel') cleared.add(c.id);
            }
          }
        }
      }
    }
    // A cleared, relinked or unblocked conversation is re-read (its newest
    // page); one the server no longer has keeps nothing here.
    final refill = <MessagesCompanion>[];
    for (final c in cleared) {
      final p = await _latestOrGone(c);
      if (p != null) refill.addAll(p.messages.map(messageRow).nonNulls);
    }
    final convs = conversationsDirty ? await api.conversations() : null;
    await db.transaction(() async {
      if (allContactRows != null) {
        await db.replaceContacts(allContactRows);
      } else {
        await db.upsertContacts(changedContacts);
        await db.deleteContacts(goneContacts);
      }
      if (prunedChannels != null || prunedDms != null) {
        await db.deleteMessagesBefore(channelBefore: prunedChannels, dmBefore: prunedDms);
      }
      for (final c in cleared) {
        await db.deleteMessagesOf(c);
      }
      await db.upsertMessages([...messages.map(messageRow).nonNulls, ...refill]);
      if (convs != null) {
        await db.replaceConversations(convs.map(conversationRow).toList());
        if (reloadFlag != null) await db.setState('conversations_reload', null);
      }
      if (blocked != null) {
        await deleteBlockedMessages(db, blocked);
        await db.setState('blocklist', blockedSnap);
      }
      // Cleared only when no newer write flagged it meanwhile.
      if (blocklistFlag != null && await db.getState('blocklist_check') == blocklistFlag) {
        await db.setState('blocklist_check', null);
      }
      await db.setState('cursor', page.cursor);
    });
  }

  /// Reads every stored message again (schema 4 added fields the old rows
  /// lack), 200 at a time, each chunk on its own between sync runs so new
  /// messages are not held up. Resumes where it stopped; stops when the
  /// server drives another radio (ids are per radio). Messages the server no
  /// longer has stay as they are.
  Future<void> backfillMessageMeta() async {
    if (await db.getState('meta_backfill') == null) return;
    // read_ts came with schema 4 too: read the conversations once.
    await _serial(() async {
      if (await db.getState('meta_backfill') != '1') return;
      final convs = await api.conversations();
      await db.transaction(() async {
        await db.replaceConversations(convs.map(conversationRow).toList());
        await db.setState('meta_backfill', '0');
      });
    });
    final ids = await db.allMessageIds();
    var done = 0;
    while (true) {
      final more = await _serial(() async {
        final state = await db.getState('meta_backfill');
        if (state == null) return false;
        final from = int.tryParse(state) ?? 0;
        if (from >= ids.length) {
          await db.setState('meta_backfill', null);
          return false;
        }
        final head = await api.sync(await db.getState('cursor'), limit: 1);
        if ((head.radio ?? '').toLowerCase() != (radio ?? '').toLowerCase()) return false;
        final end = from + 200 > ids.length ? ids.length : from + 200;
        final got = await api.messagesByIds(ids.sublist(from, end));
        await db.transaction(() async {
          await db.upsertMessages(got.map(messageRow).nonNulls.toList());
          await db.setState('meta_backfill', '$end');
        });
        done += end - from;
        return true;
      });
      if (!more) break;
    }
    _log.i('meta_backfill', {'messages': done});
  }

  /// Stores the newest page of one conversation.
  Future<void> loadLatest(String conversationId, {int limit = 50}) async {
    final page = await api.latestMessages(conversationId, limit: limit);
    await db.upsertMessages(page.messages.map(messageRow).nonNulls.toList());
  }
}

/// Every contact of the server, as rows.
Future<List<ContactsCompanion>> loadAllContacts(SyncSource api) async {
  final rows = <ContactsCompanion>[];
  String? after;
  for (var i = 0; i < 100; i++) {
    final page = await api.contacts(after: after);
    rows.addAll(page.contacts.map(contactRow));
    if (!page.hasMore || page.contacts.isEmpty) break;
    after = page.contacts.last.publicKey;
  }
  return rows;
}

ContactsCompanion contactRow(Contact c) => ContactsCompanion.insert(
      publicKey: c.publicKey.toLowerCase(),
      name: c.name,
      type: c.type,
      flags: Value(c.flags),
      lastSeen: Value(c.lastSeen),
      lastAdvert: Value(c.lastAdvert),
      firstSeen: Value(c.firstSeen),
      lat: Value(c.lat?.toDouble()),
      lon: Value(c.lon?.toDouble()),
      path: Value(c.path),
      outPathLen: Value(c.outPathLen),
      hashSize: Value(c.hashSize),
      onDevice: Value(c.onDevice),
      pending: Value(c.pending),
      blocked: Value(c.blocked),
      ignored: Value(c.ignored),
      isProtected: Value(c.protected),
      noAutoFlood: Value(c.noAutoFlood),
      source: Value(c.source_),
      conversation: Value(c.conversation),
    );

/// `cm:<n>` / `dm:<n>` of a message event, or null.
String? messageIdOf(SyncEvent e) {
  if (e.id.contains(':')) return e.id;
  return switch (e.kind) {
    'channel_message' => 'cm:${e.id}',
    'direct_message' => 'dm:${e.id}',
    _ => null,
  };
}

/// The {from, to} conversation pairs of a conversation.relinked event
/// (data.moved, revision 4).
List<(String, String)> movedPairs(SyncEvent e) {
  final moved = e.data?['moved'];
  if (moved is! List) return const [];
  return [
    for (final m in moved)
      if (m is Map && m['from'] is String && m['to'] is String)
        (m['from'] as String, m['to'] as String),
  ];
}

int? _intOf(Object? v) => v is int ? v : (v is num ? v.toInt() : null);

int _seqOf(String id) => int.tryParse(id.split(':').last) ?? 0;

ConversationsCompanion conversationRow(Conversation c) {
  final last = c.lastMessage;
  return ConversationsCompanion.insert(
    id: c.id,
    kind: c.kind.value,
    name: c.name,
    unreadCount: Value(c.unreadCount),
    attentionCount: Value(c.attentionCount),
    muted: Value(c.muted),
    favorite: Value(c.favorite),
    lastMessageId: Value(last?.id),
    lastText: Value(last?.text),
    lastSender: Value(last == null ? null : senderOf(last)),
    lastTs: Value(last?.ts),
    readTs: Value(c.readTs),
    notifyProfile: Value(c.notifyProfile),
  );
}

/// The blocklist as a stable string (to see whether it changed).
String blocklistSnapshot(Blocklist b) => jsonEncode({
      'n': [for (final n in b.names) n.name]..sort(),
      'k': [for (final c in b.contacts) c.publicKey.toLowerCase()]..sort(),
    });

/// Names and contact keys in [prevSnapshot] that [now] no longer blocks.
(List<String>, List<String>) unblockedSince(String prevSnapshot, Blocklist now) {
  try {
    final j = jsonDecode(prevSnapshot) as Map<String, dynamic>;
    final names = {for (final n in now.names) n.name};
    final keys = {for (final c in now.contacts) c.publicKey.toLowerCase()};
    return (
      [for (final n in (j['n'] as List).cast<String>()) if (!names.contains(n)) n],
      [for (final k in (j['k'] as List).cast<String>()) if (!keys.contains(k)) k],
    );
  } on Object {
    return (const [], const []);
  }
}

/// Drops stored messages the [Blocklist] hides on the server.
Future<int> deleteBlockedMessages(DataDb db, Blocklist b) => db.deleteBlocked(
      {for (final n in b.names) n.name, for (final c in b.contacts) c.name},
      {for (final c in b.contacts) 'd:${c.publicKey.toLowerCase()}'},
    );

/// Null for a message that belongs to no conversation (DM of an unknown
/// contact): it cannot be shown anywhere yet.
MessagesCompanion? messageRow(Message m) {
  final conv = m.conversation;
  if (conv == null) return null;
  return MessagesCompanion.insert(
    id: m.id,
    conversationId: conv,
    seq: _seqOf(m.id),
    body: m.text,
    ts: m.ts,
    own: Value(m.own),
    sender: Value(senderOf(m)),
    deliveryStatus: Value(m.delivery?.status),
    hops: Value(m.hops),
    canResend: Value(m.canResend),
    echoes: Value(m.echoes),
    snr: Value(m.snr?.toDouble()),
    hashSize: Value(m.hashSize),
    region: Value(m.region),
    packetHash: Value(m.packetHash),
    txtType: Value(m.txtType),
    deliveryAttempt: Value(m.delivery?.attempt),
    deliveryMaxAttempts: Value(m.delivery?.maxAttempts),
    deliveryPath: Value(m.delivery?.path),
    deliveryHashSize: Value(m.delivery?.hashSize),
    echoState: Value(echoStateOf(m)),
    autoResent: Value(m.autoResent ?? false),
    rssi: Value(m.rssi),
  );
}

/// echo_state as its wire name (T25); null when absent or unknown.
String? echoStateOf(Message m) => switch (m.echoState) {
      MessageEchoStateEnum.waiting => 'waiting',
      MessageEchoStateEnum.resent => 'resent',
      MessageEchoStateEnum.heard => 'heard',
      MessageEchoStateEnum.failed => 'failed',
      _ => null,
    };

/// Channel sender, or the author of a room post; null for a DM.
String? senderOf(Message m) =>
    m.author?.name ?? m.author?.prefix ?? m.sender;
