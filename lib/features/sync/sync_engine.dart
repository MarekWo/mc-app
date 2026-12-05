// Follows GET /api/v1/sync into one DataDb (one server + radio).
//
// Events say what changed, not the new state (OpenAPI SyncEvent), so every
// page is turned into reads of the resources: message ids -> GET /messages,
// anything else -> GET /conversations. The cursor is stored in the same
// transaction as the data it covers, after the reads succeeded: a failed
// read leaves the cursor where it was and the next run repeats the page.
import 'package:drift/drift.dart';
import 'package:mc_api/mc_api.dart';

import '../../core/log.dart';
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

  final _log = Log('sync');
  Future<SyncOutcome>? _running;
  bool _again = false;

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
      out = await _run();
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
    final convs = await api.conversations();
    final rows = convs.map(conversationRow).toList();
    // Newest messages of the most recent conversations, for offline reading.
    final recent = [...convs]
      ..sort((a, b) => (b.lastMessage?.ts ?? 0).compareTo(a.lastMessage?.ts ?? 0));
    final msgRows = <MessagesCompanion>[];
    for (final c in recent.take(prefetchConversations)) {
      if (c.lastMessage == null) continue;
      final page = await api.latestMessages(c.id);
      msgRows.addAll(page.messages.map(messageRow).nonNulls);
    }
    await db.transaction(() async {
      await db.clearData();
      await db.replaceConversations(rows);
      await db.upsertMessages(msgRows);
      await db.setState('cursor', cursor);
      await db.setState('radio', radio);
    });
  }

  Future<void> _apply(SyncPage page) async {
    final ids = <String>{};
    final cleared = <String>{};
    var conversationsDirty = false;
    for (final e in page.events) {
      switch (e.type) {
        case 'message.added' || 'message.updated':
          final id = messageIdOf(e);
          if (id != null) ids.add(id);
          conversationsDirty = true;
        case 'channel.messages_cleared':
          if (!e.id.startsWith('slot:')) cleared.add('c:${e.id}');
          conversationsDirty = true;
        case 'conversation.relinked':
          final c = e.conversation;
          if (c != null) cleared.add(c);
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
    // A cleared or relinked conversation is re-read (its newest page).
    final refill = <MessagesCompanion>[];
    for (final c in cleared) {
      final p = await api.latestMessages(c);
      refill.addAll(p.messages.map(messageRow).nonNulls);
    }
    final convs = conversationsDirty ? await api.conversations() : null;
    await db.transaction(() async {
      for (final c in cleared) {
        await db.deleteMessagesOf(c);
      }
      await db.upsertMessages([...messages.map(messageRow).nonNulls, ...refill]);
      if (convs != null) {
        await db.replaceConversations(convs.map(conversationRow).toList());
      }
      await db.setState('cursor', page.cursor);
    });
  }

  /// Stores the newest page of one conversation.
  Future<void> loadLatest(String conversationId, {int limit = 50}) async {
    final page = await api.latestMessages(conversationId, limit: limit);
    await db.upsertMessages(page.messages.map(messageRow).nonNulls.toList());
  }
}

/// `cm:<n>` / `dm:<n>` of a message event, or null.
String? messageIdOf(SyncEvent e) {
  if (e.id.contains(':')) return e.id;
  return switch (e.kind) {
    'channel_message' => 'cm:${e.id}',
    'direct_message' => 'dm:${e.id}',
    _ => null,
  };
}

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
  );
}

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
  );
}

/// Channel sender, or the author of a room post; null for a DM.
String? senderOf(Message m) =>
    m.author?.name ?? m.author?.prefix ?? m.sender;
