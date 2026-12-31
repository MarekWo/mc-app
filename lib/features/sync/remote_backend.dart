// MeshBackend for one paired mc-server (remote mode).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mc_api/mc_api.dart' as v1;

import '../../core/backend/bulk_push.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import '../../core/net/http.dart';
import 'db/data_db.dart';
import 'manage_source.dart';
import 'outbox.dart';
import 'sync_engine.dart';
import 'sync_source.dart';

/// GET /server features of API revision 8 (the web UI inside the app).
const webSessionFeature = 'auth.web_session';
const webEmbedFeature = 'web.embed';

/// The GET /server feature behind each capability that depends on the
/// server's version. Every other one is part of the v1 API.
const _featureOf = {
  Cap.repeaterOwnerInfo: 'repeater.owner_info', // with the firmware version (T18)
  Cap.repeaterClockAnonymous: 'repeater.clock.anonymous', // revision 11
  Cap.repeaterRegionsAnonymous: 'repeater.regions.anonymous', // revision 12, T19
  Cap.dmEchoes: 'message.dm_echoes', // revision 13, T23
  Cap.echoState: 'message.echo_state', // revision 13, T25
  Cap.channelResend: 'settings.channel_resend', // T25
  Cap.contactsCleanup: 'contacts.cleanup', // revision 14
  Cap.cleanupNightly: 'contacts.cleanup.nightly',
  Cap.analyzersWrite: 'analyzers.write', // revision 10
  Cap.observer: 'observer',
  Cap.anyNotifyProfile: 'notify_any_profile', // revision 15, B16
};

/// Callbacks into the server list (owned by the UI's config).
abstract interface class ServerStateSink {
  Future<void> radioChanged(String serverId, String? radio);
  Future<void> authRevoked(String serverId);
}

class RemoteBackend implements MeshBackend {
  RemoteBackend({
    required this.serverId,
    required this.dataDir,
    required this.source,
    required this.writes,
    required this.sink,
    this.manage,
    String? lastRadio,
    DataDb Function(Directory dir, String serverId, String? radio)? openDb,
  })  : _radio = lastRadio,
        _openDb = openDb ?? DataDb.open;

  final String serverId;
  final Directory dataDir;
  final SyncSource source;
  final WriteSource writes;
  final ServerStateSink sink;
  final ManageSource? manage;
  final DataDb Function(Directory, String, String?) _openDb;
  final _log = Log('backend');

  String? _radio;
  DataDb? _db;
  SyncEngine? _engine;
  Outbox? _outbox;
  bool _knowsRadio = false;
  final _hasOlder = <String, bool>{};
  final _readUpTo = <String, String>{};
  final _dbs = StreamController<DataDb?>.broadcast();
  final _status = StreamController<BackendStatus>.broadcast();
  final _progress = StreamController<(String, OpProgress)>.broadcast();

  /// An `operation.progress` frame of the app's socket (ServerSession).
  void operationProgress(Map<String, dynamic> operation) {
    final id = operation['id'];
    if (id is String && !_progress.isClosed) _progress.add((id, OpProgress.of(operation['info'])));
  }
  BackendStatus _current = const BackendStatus(link: LinkState.offline);
  bool _disposed = false;

  BackendStatus get status => _current;

  @override
  Future<void> start() async {
    // Offline first: show what the last synced radio's database holds.
    if (_radio != null || await _hasDbFor(_radio)) {
      _use(_radio);
    }
  }

  Future<bool> _hasDbFor(String? radio) =>
      File('${dataDir.path}/${DataDb.fileName(serverId, radio)}').exists();

  void _use(String? radio) {
    final old = _db;
    _radio = radio;
    _knowsRadio = true;
    _db = _openDb(dataDir, serverId, radio);
    _engine = SyncEngine(db: _db!, api: source, radio: radio);
    _outbox?.dispose();
    _outbox = Outbox(
      db: _db!,
      api: writes,
      radio: radio,
      onRevoked: () => _revoked(),
    );
    _hasOlder.clear();
    _readUpTo.clear();
    _dbs.add(_db);
    // Sends left from before (restart): go on, or stall when too old, also
    // while the server is not reachable yet.
    unawaited(_outbox!.resume());
    _emit(_current.copyWith(radio: radio));
    old?.close();
  }

  void setLink(LinkState link) {
    // Back up after a drop (a server upgrade restarts it): read the
    // features again, they may have changed.
    if (link == LinkState.live && _current.link != LinkState.live) _features = null;
    _emit(_current.copyWith(link: link));
  }

  void _emit(BackendStatus s) {
    _current = s;
    if (!_disposed) _status.add(s);
  }

  @override
  Future<void> refresh() async {
    if (_disposed) return;
    _emit(_current.copyWith(syncing: true));
    try {
      if (!_knowsRadio || _engine == null) {
        // Learn which radio the server drives before opening a database.
        final head = await source.sync(null, limit: 1);
        await _switchTo(head.radio);
      }
      for (var i = 0; i < 3; i++) {
        final out = await _engine!.syncOnce();
        if (out is SyncRadioChanged) {
          await _switchTo(out.radio);
          continue;
        }
        break;
      }
      _emit(_current.copyWith(syncing: false, clearError: true));
      // The server answers: sends left over (restart, network back) go on.
      unawaited(_outbox?.resume());
      // Stored messages from before schema 4 get their new fields, once.
      unawaited(_engine?.backfillMessageMeta().catchError((Object e) {
        _log.i('backfill_failed', {'reason': describeError(e)});
      }));
      // Contacts shown in this run but gone (resync, new radio database):
      // read them again; a failure here is no sync failure.
      final db = _db;
      if (_contactsWanted && db != null && !await db.contactsLoaded()) {
        try {
          await _engine!.reloadContacts();
        } catch (e) {
          _log.i('contacts_failed', {'reason': describeError(e)});
        }
      }
    } catch (e) {
      final reason = describeError(e);
      _log.i('sync_failed', {'reason': reason});
      if (e is DioException && e.response?.statusCode == 401 && errorCode(e) != null) {
        await _revoked(reason);
        _emit(_current.copyWith(syncing: false));
        return;
      }
      _emit(_current.copyWith(syncing: false, lastSyncError: reason));
    }
  }

  Future<void> _revoked([String reason = 'unauthorized']) async {
    await sink.authRevoked(serverId);
    _emit(_current.copyWith(link: LinkState.authRevoked, lastSyncError: reason));
  }

  Future<void> _switchTo(String? radio) async {
    if (_knowsRadio && (radio ?? '') == (_radio ?? '') && _engine != null) return;
    _log.i('radio', {'known': radio != null});
    _use(radio);
    await sink.radioChanged(serverId, radio);
  }

  @override
  Future<void> loadConversation(String conversationId) async {
    final e = _engine;
    if (e == null) return;
    try {
      await e.loadLatest(conversationId);
    } catch (err) {
      _log.i('load_failed', {'reason': describeError(err)});
    }
  }

  @override
  Future<bool> loadOlder(String conversationId) async {
    final db = _db;
    if (db == null) return false;
    final oldest = await db.oldestMessage(conversationId);
    if (oldest == null) {
      await loadConversation(conversationId);
      return _hasOlder[conversationId] ?? true;
    }
    try {
      final page = await writes.olderMessages(conversationId, oldest.id);
      if (!identical(db, _db)) return false;
      await db.upsertMessages(page.messages.map(messageRow).nonNulls.toList());
      return _hasOlder[conversationId] = page.hasOlder || page.hasMore;
    } catch (e) {
      _log.i('older_failed', {'reason': describeError(e)});
      rethrow;
    }
  }

  @override
  Stream<List<OutgoingMessage>> watchOutgoing(String conversationId) => _perDb(
        (db) => db.watchOutbox(conversationId).map((rows) => rows.map(outgoingOf).toList()),
        const <OutgoingMessage>[],
      );

  @override
  Future<void> send(String conversationId, String text) async {
    final o = _outbox;
    if (o == null) throw StateError('no_data');
    await o.send(conversationId, text);
  }

  @override
  Future<void> retryOutgoing(String clientId) async => _outbox?.retry(clientId);

  @override
  Future<void> discardOutgoing(String clientId) async => _outbox?.discard(clientId);

  @override
  Future<String?> resend(String messageId) async =>
      (await _outbox?.resend(messageId)) ?? (_outbox == null ? 'no_data' : null);

  @override
  Future<void> markRead(String conversationId, String messageId) async {
    final db = _db;
    if (db == null || _readUpTo[conversationId] == messageId) return;
    _readUpTo[conversationId] = messageId;
    try {
      final c = await writes.markRead(conversationId, messageId, _radio);
      if (identical(db, _db)) await db.upsertConversation(conversationRow(c));
    } catch (e) {
      _readUpTo.remove(conversationId);
      _log.i('read_failed', {'reason': describeError(e)});
    }
  }

  @override
  Future<void> markReadAt(String conversationId, int ts) => _write(() async {
        final db = _db;
        final c = await writes.markReadAt(conversationId, ts, _radio);
        if (db != null && identical(db, _db)) await db.upsertConversation(conversationRow(c));
      });

  @override
  Future<SendLimits?> sendLimits() async {
    final db = _db;
    if (db == null) return null;
    final cached = await db.getState('limits');
    SendLimits? fromCache;
    if (cached != null) {
      try {
        fromCache = SendLimits.fromJson((jsonDecode(cached) as Map).cast<String, Object?>());
      } on FormatException {
        fromCache = null;
      }
    }
    try {
      final l = limitsOf(await writes.limits());
      if (identical(db, _db)) await db.setState('limits', jsonEncode(l.toJson()));
      return l;
    } catch (e) {
      _log.i('limits_failed', {'reason': describeError(e)});
      return fromCache;
    }
  }

  /// Emits [build] of the current database, again whenever it changes.
  Stream<T> _perDb<T>(Stream<T> Function(DataDb db) build, T empty) {
    late StreamController<T> out;
    StreamSubscription<T>? inner;
    StreamSubscription<DataDb?>? outer;
    void attach(DataDb? db) {
      inner?.cancel();
      if (db == null) {
        out.add(empty);
        return;
      }
      inner = build(db).listen(out.add, onError: out.addError);
    }

    out = StreamController<T>(
      onListen: () {
        outer = _dbs.stream.listen(attach);
        attach(_db);
      },
      onCancel: () async {
        await inner?.cancel();
        await outer?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Stream<List<ConversationSummary>> watchConversations() => _perDb(
        (db) => db.watchConversationRows().map((rows) => rows.map(_summary).toList()),
        const <ConversationSummary>[],
      );

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) => _perDb(
        (db) => db
            .watchMessageRows(conversationId)
            .map((rows) => rows.map(_message).toList()),
        const <ChatMessage>[],
      );

  @override
  Stream<BackendStatus> watchStatus() async* {
    yield _current;
    yield* _status.stream;
  }

  static ConversationSummary _summary(ConversationRow r) => ConversationSummary(
        id: r.id,
        kind: switch (r.kind) {
          'channel' => ConversationKind.channel,
          'direct' => ConversationKind.direct,
          'room' => ConversationKind.room,
          _ => ConversationKind.unknown,
        },
        name: r.name,
        unreadCount: r.unreadCount,
        attentionCount: r.attentionCount,
        muted: r.muted,
        favorite: r.favorite,
        lastText: r.lastText,
        lastSender: r.lastSender,
        lastTs: r.lastTs,
        readTs: r.readTs,
        notifyProfile: r.notifyProfile,
      );

  static ChatMessage _message(MessageRow r) => ChatMessage(
        id: r.id,
        conversationId: r.conversationId,
        text: r.body,
        ts: r.ts,
        own: r.own,
        sender: r.sender,
        deliveryStatus: r.deliveryStatus,
        hops: r.hops,
        canResend: r.canResend,
        echoes: r.echoes,
        snr: r.snr,
        hashSize: r.hashSize,
        region: r.region,
        packetHash: r.packetHash,
        txtType: r.txtType,
        deliveryAttempt: r.deliveryAttempt,
        deliveryMaxAttempts: r.deliveryMaxAttempts,
        deliveryPath: r.deliveryPath,
        deliveryHashSize: r.deliveryHashSize,
        echoState: r.echoState,
        autoResent: r.autoResent,
        rssi: r.rssi,
      );

  // ------------------------------------------------------- message details

  @override
  Future<MessageDetails> messageDetails(String messageId) => _write(() async {
        final results = await Future.wait([
          _m.message(messageId),
          await _hasEchoes(messageId) ? _m.echoes(messageId) : Future<v1.EchoList?>.value(null),
        ]);
        final m = results[0] as v1.Message;
        final echoes = results[1] as v1.EchoList?;
        // What the list shows is refreshed too (the echo count moves on).
        final db = _db;
        final row = messageRow(m);
        if (db != null && row != null) await db.upsertMessages([row]);
        return MessageDetails(
          message: row == null ? chatMessageFromApi(m) : _message(_rowOf(row)),
          echoes: [for (final e in echoes?.echoes ?? const <v1.Echo>[]) echoFromApi(e)],
          senderTs: m.senderTs,
          hasMore: echoes?.hasMore ?? false,
        );
      });

  @override
  Future<List<EchoInfo>> echoes(String messageId) => _write(() async {
        if (!await _hasEchoes(messageId)) return const <EchoInfo>[];
        final l = await _m.echoes(messageId);
        return [for (final e in l.echoes) echoFromApi(e)];
      });

  /// Channel messages have copies heard; direct ones from revision 13
  /// (T23), asked only then (older servers have no such list).
  Future<bool> _hasEchoes(String messageId) async {
    if (messageId.startsWith('cm:')) return true;
    if (!messageId.startsWith('dm:')) return false;
    try {
      return (await loadCapabilities()).has(Cap.dmEchoes);
    } catch (_) {
      return false;
    }
  }

  List<AnalyzerLink>? _analyzers;
  DateTime? _analyzersAt;

  @override
  Future<List<AnalyzerLink>> analyzers() async {
    // Changes rarely; read again after 10 minutes.
    final at = _analyzersAt;
    if (_analyzers != null && at != null && DateTime.now().difference(at) < const Duration(minutes: 10)) {
      return _analyzers!;
    }
    return _write(() async {
      final list = [
        for (final a in await _m.analyzers())
          AnalyzerLink(name: a.name, urlTemplate: a.urlTemplate, isDefault: a.isDefault),
      ];
      _analyzers = list;
      _analyzersAt = DateTime.now();
      return list;
    });
  }

  @override
  Future<String?> channelRegion(String conversationId) => _write(() async {
        if (!conversationId.startsWith('c:')) return null;
        final c = await _m.channel(conversationId.substring(2));
        final r = c.region;
        return (r == null || r.isEmpty) ? null : r;
      });

  @override
  Future<void> blockSender({String? name, String? publicKey}) => _write(() async {
        final db = _db;
        await _flagBlocklist();
        if (publicKey != null) {
          final c = await _m.updateContact(publicKey, v1.ContactUpdate(blocked: true), _radio);
          await _storeContact(c);
          if (db != null) {
            await db.deleteBlocked({c.name}, {'d:${publicKey.toLowerCase()}'});
          }
        } else if (name != null) {
          final b = await _m.blockName(name, _radio);
          if (db != null) await deleteBlockedMessages(db, b);
        }
        unawaited(refresh());
      });

  // ------------------------------------------------------------------ drafts

  @override
  Future<String?> draft(String conversationId) async => _db?.draft(conversationId);

  @override
  Future<void> saveDraft(String conversationId, String text) async {
    final db = _db;
    if (db == null || _disposed) return;
    await db.setDraft(conversationId, text);
  }

  @override
  Stream<Map<String, String>> watchDrafts() => _perDb((db) => db.watchDrafts(), const <String, String>{});

  @override
  Future<bool> cancelDmRetry(String messageId) => _write(() async {
        final n = messageId.startsWith('dm:') ? int.tryParse(messageId.substring(3)) : null;
        if (n == null) throw const ActionFailed('not_a_dm');
        final op = await _m.startOperation('dm.cancel_retry', {'dm_id': n}, _radio);
        try {
          await followOperation(_m, op, limit: const Duration(seconds: 20));
        } on ActionFailed catch (e) {
          // No retry task any more: delivered meanwhile, given up, or only the
          // grace period for a late ACK.
          if (e.code == 'LookupError') return false;
          rethrow;
        } finally {
          // The message turns failed (message.updated): read it now.
          unawaited(refresh());
        }
        return true;
      });

  /// A block or unblock written here stores the contact row at once, so the
  /// sync could not tell from it that the blocklist moved: this asks it to
  /// read the blocklist again (an unblock brings the conversation back, a
  /// block drops it). A new value each time, so a run that started before
  /// clears only what it saw.
  Future<void> _flagBlocklist() async =>
      _db?.setState('blocklist_check', '${DateTime.now().microsecondsSinceEpoch}');

  @override
  Future<BlockedList> blocklist() => _write(() async {
        final b = await source.blocklist();
        return BlockedList(
          names: [for (final n in b.names) BlockedName(name: n.name, since: n.since)],
          contacts: [for (final c in b.contacts) BlockedContact(name: c.name, publicKey: c.publicKey.toLowerCase())],
        );
      });

  @override
  Future<void> unblockName(String name) => _write(() async {
        await _flagBlocklist();
        await _m.unblockName(name, _radio);
        // The sync sees the blocklist change and reads the conversations of
        // that name again (its stored snapshot is what tells it what came back).
        unawaited(refresh());
      });

  @override
  Future<String> channelShareUri(String conversationId) => _write(() async {
        if (!conversationId.startsWith('c:')) throw const ActionFailed('not_a_channel');
        return (await _m.shareChannel(conversationId.substring(2))).uri;
      });

  // ---------------------------------------------------------------- channels

  static String _channelOf(String conversationId) {
    if (!conversationId.startsWith('c:') || conversationId.length < 3) {
      throw const ActionFailed('not_a_channel');
    }
    return conversationId.substring(2);
  }

  @override
  Future<ChannelInfo> channelInfo(String conversationId) => _write(() async {
        final c = await _m.channel(_channelOf(conversationId));
        final r = c.region;
        return ChannelInfo(
          id: c.id,
          conversationId: c.conversation,
          name: c.name,
          slot: c.slot,
          region: (r == null || r.isEmpty) ? null : r,
          isPublic: c.isPublic,
        );
      });

  @override
  Future<ChannelShareInfo> channelShare(String conversationId) => _write(() async {
        final s = await _m.shareChannel(_channelOf(conversationId));
        final r = s.region;
        return ChannelShareInfo(name: s.name, key: s.key, uri: s.uri, region: (r == null || r.isEmpty) ? null : r);
      });

  @override
  Future<String> addChannel(ChannelInvite invite, {String? region}) => _write(() async {
        // A #name goes without its key: the server derives the same one, and
        // refuses any other (the user then reads why).
        final key = invite.hashtag && invite.key == hashtagKeyHex(invite.name) ? null : invite.key;
        final v1.Channel c;
        try {
          c = await _m.createChannel(
              v1.ChannelCreate(name: invite.name.trim(), key: key, region: region), _radio);
        } catch (e) {
          final a = actionFailedOf(e);
          // Already on the radio (also: a repeat after a lost answer):
          // the caller opens it. The sync may not have it yet.
          if (a.code == 'channel_exists') unawaited(refresh());
          rethrow;
        }
        _log.i('channel_added', {'hashtag': invite.hashtag, 'region': region != null});
        // The conversation is stored by the sync: wait for it, so the caller
        // can open it.
        await refresh();
        return c.conversation;
      });

  @override
  Future<bool> deleteChannel(String conversationId) => _write(() async {
        await _m.deleteChannel(_channelOf(conversationId), _radio);
        _log.i('channel_deleted');
        // channel.messages_cleared + channel.removed: the sync drops it (a
        // channel in two slots stays, so nothing is removed here by hand).
        await refresh();
        final db = _db;
        if (db == null) return true;
        final rows = await db.watchConversationRows().first;
        if (rows.any((r) => r.id == conversationId)) return false;
        // Its unsent text has nowhere to go any more.
        await db.setDraft(conversationId, '');
        return true;
      });

  @override
  Future<void> setChannelRegion(String conversationId, String? region) => _write(() async {
        // An empty string clears it (null would be "unchanged").
        await _m.updateChannel(_channelOf(conversationId), v1.ChannelUpdate(region: region ?? ''), _radio);
      });

  @override
  Future<RegionInfo> addRegion(String name) => _write(() async {
        final r = await _m.createRegion(name.trim(), _radio);
        return RegionInfo(id: r.id, name: r.name, isDefault: r.isDefault);
      });

  /// Done in the web UI.
  @override
  Future<void> deleteRegion(int id) => Future.error(const ActionFailed.notSupported());

  // ---------------------------------------------------------------- contacts

  ManageSource get _m => manage ?? (throw const ActionFailed('no_server'));
  DeviceRole? _role;

  /// Runs a write; maps failures to [ActionFailed]. A radio swap or a
  /// revoked token is acted on.
  Future<T> _write<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      final a = actionFailedOf(e);
      _log.i('write_failed', {'reason': a.code});
      if (a.code == 'radio_changed') unawaited(refresh());
      if (e is DioException && e.response?.statusCode == 401 && errorCode(e) != null) {
        await _revoked(a.code);
      }
      throw a;
    }
  }

  Future<void> _storeContact(v1.Contact c) async {
    final db = _db;
    if (db != null) await db.upsertContacts([contactRow(c)]);
  }

  @override
  Stream<List<Contact>> watchContacts() => _perDb(
        (db) => db.watchContactRows().map((rows) => rows.map(contactOf).toList()),
        const <Contact>[],
      );

  @override
  Stream<Contact?> watchContact(String publicKey) => _perDb(
        (db) => db.watchContactRow(publicKey.toLowerCase()).map((r) => r == null ? null : contactOf(r)),
        null,
      );

  /// Contacts were shown in this run: keep them loaded after a resync or a
  /// radio swap (a new database).
  bool _contactsWanted = false;

  @override
  Future<void> refreshContacts() async {
    _contactsWanted = true;
    final engine = _engine;
    if (engine == null) {
      await refresh();
      return;
    }
    try {
      await engine.reloadContacts();
    } catch (e) {
      _log.i('contacts_failed', {'reason': describeError(e)});
      throw actionFailedOf(e);
    }
  }

  @override
  Future<DeviceRole> role() async {
    if (_role != null) return _role!;
    final db = _db;
    try {
      final me = await _m.me();
      _role = me.role == v1.MeRoleEnum.owner ? DeviceRole.owner : DeviceRole.viewer;
      await db?.setState('role', _role!.name);
      return _role!;
    } catch (e) {
      final cached = await db?.getState('role');
      return DeviceRole.values.firstWhere((r) => r.name == cached, orElse: () => DeviceRole.unknown);
    }
  }

  @override
  Future<OwnRadio?> ownRadio() async {
    final db = _db;
    OwnRadio? cached;
    final s = await db?.getState('own_radio');
    if (s != null) {
      try {
        final j = (jsonDecode(s) as Map).cast<String, Object?>();
        cached = OwnRadio(
          publicKey: j['key'] as String?,
          name: j['name'] as String?,
          lat: (j['lat'] as num?)?.toDouble(),
          lon: (j['lon'] as num?)?.toDouble(),
        );
      } on FormatException {
        cached = null;
      }
    }
    try {
      final r = await _m.radio();
      if (r == null) return cached;
      final own = OwnRadio(
        publicKey: r.publicKey,
        name: r.name,
        lat: r.lat?.toDouble(),
        lon: r.lon?.toDouble(),
      );
      if (db != null && identical(db, _db)) {
        await db.setState('own_radio',
            jsonEncode({'key': own.publicKey, 'name': own.name, 'lat': own.lat, 'lon': own.lon}));
      }
      return own;
    } catch (e) {
      _log.i('radio_failed', {'reason': describeError(e)});
      return cached;
    }
  }

  @override
  Future<void> setFavourite(String publicKey, bool on) => _write(() async {
        final op = await _m.startOperation(
            'contact.flags', {'contact': publicKey, 'favourite': on}, _radio);
        await followOperation(_m, op);
        final c = await source.contact(publicKey);
        if (c != null) await _storeContact(c);
      });

  @override
  Future<void> setContactState(String publicKey,
          {bool? protected, bool? ignored, bool? blocked}) =>
      _write(() async {
        final c = await _m.updateContact(
          publicKey,
          v1.ContactUpdate(protected: protected, ignored: ignored, blocked: blocked),
          _radio,
        );
        if (blocked != null) {
          await _flagBlocklist();
          await _storeContact(c);
          unawaited(refresh());
          return;
        }
        await _storeContact(c);
      });

  @override
  Future<void> setKeepPath(String publicKey, bool on) => _write(() async =>
      _storeContact(await _m.updateContact(publicKey, v1.ContactUpdate(noAutoFlood: on), _radio)));

  @override
  Future<Contact> addContact(ContactInvite invite, {bool toCache = false}) => _write(() async {
        // A contact/add link is sent as the fields the user confirmed; only a
        // signed advert (no fields) goes as its URI (the server checks it).
        final asUri = invite.publicKey == null;
        final body = v1.ContactCreate(
          uri: asUri ? invite.uri : null,
          publicKey: asUri ? null : invite.publicKey,
          name: asUri ? null : invite.name,
          type: asUri ? null : _createType(invite.type),
          target: toCache ? v1.ContactCreateTargetEnum.cache : v1.ContactCreateTargetEnum.device,
        );
        final c = await _m.addContact(body, _radio);
        await _storeContact(c);
        return contactFromApi(c);
      });

  static v1.ContactCreateTypeEnum? _createType(NodeType t) => switch (t) {
        NodeType.repeater => v1.ContactCreateTypeEnum.number2,
        NodeType.room => v1.ContactCreateTypeEnum.number3,
        NodeType.sensor => v1.ContactCreateTypeEnum.number4,
        _ => v1.ContactCreateTypeEnum.number1,
      };

  @override
  Future<void> deleteContact(String publicKey, String scope) => _write(() async {
        await _m.deleteContact(publicKey, scope, _radio);
        final c = await source.contact(publicKey);
        final db = _db;
        if (c != null) {
          await _storeContact(c);
        } else if (db != null) {
          await db.deleteContacts([publicKey.toLowerCase()]);
        }
      });

  @override
  Future<void> pushToRadio(String publicKey) =>
      _write(() async => _storeContact(await _m.pushContact(publicKey, _radio)));

  @override
  Future<void> moveToCache(String publicKey) =>
      _write(() async => _storeContact(await _m.moveToCache(publicKey, _radio)));

  @override
  Future<void> shareAdvert(String publicKey) =>
      _write(() async => _m.shareAdvert(publicKey, _radio));

  @override
  Future<ContactLink> contactLink(String publicKey) => _write(() async {
        final u = await _m.contactUri(publicKey);
        return ContactLink(uri: u.uri, card: u.card);
      });

  @override
  Future<void> setPath(String publicKey, String path, int hashSize) =>
      _write(() async => _storeContact(await _m.setPath(publicKey, path, hashSize, _radio)));

  @override
  Future<void> resetPath(String publicKey) =>
      _write(() async => _storeContact(await _m.resetPath(publicKey, _radio)));

  @override
  Future<List<SavedPath>> savedPaths(String publicKey) => _write(() async {
        final list = await _m.savedPaths(publicKey);
        return [
          for (final p in list)
            SavedPath(
              id: p.id,
              path: p.path,
              hashSize: p.hashSize,
              label: p.label,
              primary: p.primary,
              order: p.order,
            ),
        ]..sort((a, b) => a.order.compareTo(b.order));
      });

  @override
  Future<void> addSavedPath(String publicKey, String path, int hashSize,
          {String? label, bool primary = false}) =>
      _write(() async => _m.addSavedPath(
            publicKey,
            v1.SavedPathCreate(
              path: path,
              hashSize: switch (hashSize) {
                2 => v1.SavedPathCreateHashSizeEnum.number2,
                3 => v1.SavedPathCreateHashSizeEnum.number3,
                _ => v1.SavedPathCreateHashSizeEnum.number1,
              },
              label: (label == null || label.isEmpty) ? null : label,
              primary: primary,
            ),
            _radio,
          ));

  @override
  Future<void> setPrimaryPath(String publicKey, int pathId) => _write(() async =>
      _m.updateSavedPath(publicKey, pathId, v1.SavedPathUpdate(primary: true), _radio));

  @override
  Future<void> deleteSavedPath(String publicKey, int pathId) =>
      _write(() async => _m.deleteSavedPath(publicKey, pathId, _radio));

  @override
  Future<void> applySavedPath(String publicKey, int pathId) =>
      _write(() async => _storeContact(await _m.applySavedPath(publicKey, pathId, _radio)));

  @override
  Future<List<PendingContact>> pendingContacts() => _write(() async => [
        for (final p in await _m.pending())
          PendingContact(
            publicKey: p.publicKey.toLowerCase(),
            name: p.name,
            type: NodeType.of(p.type),
            lastAdvert: p.lastAdvert,
            lat: p.lat?.toDouble(),
            lon: p.lon?.toDouble(),
          ),
      ]);

  @override
  Future<Map<String, String>> approvePending(List<String> keys) => _write(() async {
        final started = await _m.approve(keys, _radio);
        final res = await followOperation(_m, await _m.operation(started.id),
            limit: Duration(seconds: 30 + 10 * keys.length));
        final out = <String, String>{};
        if (res is Map && res['outcomes'] is List) {
          for (final o in res['outcomes'] as List) {
            if (o is Map && o['public_key'] is String) {
              out[(o['public_key'] as String).toLowerCase()] = '${o['outcome']}';
            }
          }
        }
        return out;
      });

  @override
  Future<CleanupPreview> previewCleanup(CleanupScope scope, CleanupFilters filters) => _write(() async =>
      cleanupPreviewOf(scope, await _m.previewCleanup({'scope': scope.name, 'filters': filters.toJson()}, _radio)));

  @override
  Future<MeshOp<CleanupResult>> cleanupContacts(CleanupScope scope, List<String> publicKeys) => _write(() async {
        final started = await _m.startCleanup(scope.name, publicKeys, _radio);
        // The counts of a cancelled one are in its last progress only.
        OpProgress? last;
        final sub = _progress.stream.where((p) => p.$1 == started.id).listen((p) => last = p.$2);
        final result = () async {
          try {
            // Thousands from the memory take a minute, a radio some seconds
            // per contact.
            return cleanupResultOf(await followOperation(_m, started, limit: const Duration(hours: 1), onPoll: (op) {
              // Also without the socket (operations.progress).
              final p = op.progress;
              if (p == null) return;
              last = OpProgress.of(p.toJson());
              if (!_progress.isClosed) _progress.add((started.id, last!));
            }));
          } catch (e) {
            final a = actionFailedOf(e);
            if (a.code == 'cancelled') {
              return CleanupResult(deleted: last?.deleted ?? 0, failed: last?.failed ?? 0, cancelled: true);
            }
            _log.i('op_failed', {'kind': started.kind, 'reason': a.code});
            throw a;
          } finally {
            unawaited(sub.cancel());
            unawaited(refresh());
          }
        }();
        return MeshOp<CleanupResult>(
          id: started.id,
          result: result,
          cancellable: started.cancellable,
          progress: _progress.stream.where((p) => p.$1 == started.id).map((p) => p.$2),
          cancel: () => _cancelOp(started.id),
        );
      });

  @override
  Future<MeshOp<CleanupResult>> pushContacts(List<String> publicKeys) async => pushOneByOne(publicKeys,
      push: (key) async {
        // The server refuses a hidden one.
        if ((await watchContact(key).first)?.ignored ?? false) await setContactState(key, ignored: false);
        await pushToRadio(key);
      },
      nameOf: (key) async => (await watchContact(key).first)?.name,
      onEnd: () => unawaited(refresh()));

  @override
  Future<CleanupNightly> cleanupNightly() => _write(() async => cleanupNightlyOf(await _m.cleanupSettings()));

  @override
  Future<CleanupNightly> setCleanupNightly(
          {required bool enabled, required int hour, required CleanupScope scope, required CleanupFilters filters}) =>
      _write(() async => cleanupNightlyOf(await _m.cleanupSettings(
            changes: {'enabled': enabled, 'hour': hour, 'scope': scope.name, 'filters': filters.toJson()},
            radio: _radio,
          )));

  Future<void> _cancelOp(String id) async {
    try {
      await _m.cancelOperation(id, _radio);
    } catch (e) {
      _log.i('cancel_failed', {'reason': describeError(e)});
    }
  }

  @override
  Future<void> rejectPending(List<String> keys) => _write(() async => _m.reject(keys, _radio));
  @override
  Future<void> keepPending(List<String> keys) => Future.error(const ActionFailed.notSupported());
  @override
  Future<TakenContacts> takeContacts(List<Contact> contacts) => Future.error(const ActionFailed.notSupported());

  @override
  Future<AutoAddPolicy> autoAddPolicy() => _write(() async {
        final op = await _m.startOperation('device.autoadd', const {}, _radio);
        final res = await followOperation(_m, op);
        final settings = await _m.settings();
        return autoAddOf(res, settings.contacts.autoIgnoreNewAdverts);
      });

  @override
  Future<AutoAddPolicy> setAutoAddPolicy({
    bool? manual,
    Map<String, bool>? types,
    bool? overwriteOldest,
    bool setHopLimit = false,
    int? hopLimit,
    bool? autoIgnore,
  }) =>
      _write(() async {
        Object? res;
        if (manual != null || types != null || overwriteOldest != null || setHopLimit) {
          final op = await _m.startOperation('device.autoadd.set', {
            'manual': ?manual,
            'types': ?types,
            'overwrite_oldest': ?overwriteOldest,
            if (setHopLimit) 'hop_limit': hopLimit,
          }, _radio);
          res = await followOperation(_m, op);
        }
        var ignore = autoIgnore;
        if (autoIgnore != null) {
          final s = await _m.updateSettings(v1.SettingsUpdate(
              contacts: v1.SettingsUpdateContacts(autoIgnoreNewAdverts: autoIgnore)));
          ignore = s.contacts.autoIgnoreNewAdverts;
        }
        if (res == null) return autoAddPolicy();
        ignore ??= (await _m.settings()).contacts.autoIgnoreNewAdverts;
        return autoAddOf(res, ignore);
      });

  @override
  Future<DmRetrySettings> dmRetry() => _write(() async => dmRetryOf((await _m.settings()).dmRetry));

  @override
  Future<DmRetrySettings> setDmRetry(Map<DmRetryField, int> changes) => _write(() async {
        int? v(DmRetryField f) => changes[f];
        final s = await _m.updateSettings(v1.SettingsUpdate(
          dmRetry: v1.SettingsUpdateDmRetry(
            directMaxRetries: v(DmRetryField.directMaxRetries),
            directFloodRetries: v(DmRetryField.directFloodRetries),
            directInterval: v(DmRetryField.directInterval),
            floodMaxRetries: v(DmRetryField.floodMaxRetries),
            floodInterval: v(DmRetryField.floodInterval),
            gracePeriod: v(DmRetryField.gracePeriod),
          ),
        ));
        return dmRetryOf(s.dmRetry);
      });

  @override
  Future<ChannelResendSettings> channelResend() => _write(() async => channelResendOf((await _m.settings()).channelResend));

  @override
  Future<ChannelResendSettings> setChannelResend({bool? enabled, int? delay}) => _write(() async {
        final s = await _m.updateSettings(v1.SettingsUpdate(
          channelResend: v1.SettingsUpdateChannelResend(enabled: enabled, delay: delay),
        ));
        return channelResendOf(s.channelResend);
      });

  // ------------------------------------------------------------------- rooms

  @override
  Future<List<RoomInfo>> rooms() => _write(() async => [for (final r in await _m.rooms()) roomInfoOf(r)]);

  @override
  Future<RoomInfo> room(String publicKey) => _write(() async => roomInfoOf(await _m.room(publicKey)));

  @override
  Future<RoomInfo> updateRoom(
    String publicKey, {
    bool? autoLogin,
    bool? muted,
    RoomViewers? viewers,
    String? password,
  }) =>
      _write(() async {
        final r = await _m.updateRoom(
          publicKey,
          v1.RoomUpdate(
            autoLogin: autoLogin,
            muted: muted,
            viewers: switch (viewers) {
              null => null,
              RoomViewers.hidden => v1.RoomUpdateViewersEnum.hidden,
              RoomViewers.read => v1.RoomUpdateViewersEnum.read,
              RoomViewers.post => v1.RoomUpdateViewersEnum.post,
            },
            password: password,
          ),
          _radio,
        );
        // Never the password itself.
        _log.i('room_updated', {
          'auto_login': ?autoLogin,
          'muted': ?muted,
          'viewers': ?viewers?.name,
          'password': ?(password == null ? null : (password.isEmpty ? 'forgotten' : 'set')),
        });
        // Mute changes the room's conversation row.
        if (muted != null) unawaited(refresh());
        return roomInfoOf(r);
      });

  // ------------------------------------------- notifications and search (4.8)

  @override
  Future<List<NotifyProfile>> notifyProfiles() =>
      _write(() async => [for (final p in await _m.notifyProfiles()) notifyProfileOf(p)]);

  @override
  Future<NotifyProfile> saveNotifyProfile(NotifyProfile profile, {String? id}) => _write(() async {
        final body = v1.NotificationProfileWrite(
          name: profile.name.trim(),
          match: profile.matchAll ? v1.NotificationProfileWriteMatchEnum.all : v1.NotificationProfileWriteMatchEnum.any,
          rules: [
            for (final r in profile.rules)
              v1.NotificationProfileWriteRulesInner(
                type: switch (r.type) {
                  NotifyRuleType.mention => v1.NotificationProfileWriteRulesInnerTypeEnum.mention,
                  NotifyRuleType.text => v1.NotificationProfileWriteRulesInnerTypeEnum.text,
                  NotifyRuleType.sender => v1.NotificationProfileWriteRulesInnerTypeEnum.sender,
                },
                value: r.type == NotifyRuleType.mention ? null : r.value?.trim(),
              ),
          ],
        );
        final saved = id == null
            ? await _m.createNotifyProfile(body, _radio)
            : await _m.updateNotifyProfile(id, body, _radio);
        _log.i('profile_saved', {'new': id == null, 'rules': profile.rules.length});
        return notifyProfileOf(saved);
      });

  @override
  Future<List<String>> deleteNotifyProfile(String id) => _write(() async {
        final d = await _m.deleteNotifyProfile(id, _radio);
        _log.i('profile_deleted', {'channels': d.channels.length});
        // Those channels alert for every message now: their rows change.
        unawaited(refresh());
        return [for (final c in d.channels) 'c:$c'];
      });

  @override
  Future<void> setChannelFavourite(String conversationId, bool on) => _write(() async {
        await _m.updateChannel(_channelOf(conversationId), v1.ChannelUpdate(favorite: on), _radio);
        _log.i('channel_favourite', {'on': on});
        await refresh();
      });

  @override
  Future<void> setChannelNotify(String conversationId, ChannelNotify notify) => _write(() async {
        // A mute clears the profile on the server; a profile unmutes; ''
        // clears the profile (null would be "unchanged").
        final body = switch (notify.mode) {
          ChannelNotifyMode.muted => v1.ChannelUpdate(muted: true),
          ChannelNotifyMode.all => v1.ChannelUpdate(muted: false, notifyProfile: ''),
          // Any of them is `*` there too ([Cap.anyNotifyProfile]).
          ChannelNotifyMode.profile || ChannelNotifyMode.anyProfile => v1.ChannelUpdate(notifyProfile: notify.profileId),
        };
        await _m.updateChannel(_channelOf(conversationId), body, _radio);
        _log.i('channel_notify', {'mode': notify.mode.name});
        await refresh();
      });

  @override
  Future<SearchResults> searchMessages(String query, {String? conversationId, String? before, int limit = 50}) =>
      _write(() async {
        final page = await _m.search(query, conversation: conversationId, before: before, limit: limit);
        return SearchResults(
          hits: [
            for (final r in page.results)
              SearchHit(
                messageId: r.message.id,
                conversationId: r.message.conversation,
                ts: r.message.ts,
                own: r.message.own,
                sender: senderOf(r.message),
                snippet: r.snippet.text,
                ranges: [
                  for (final g in r.snippet.ranges)
                    if (g.length == 2) (g[0], g[1]),
                ],
              ),
          ],
          next: page.next,
          truncated: page.truncated,
        );
      });

  @override
  Future<bool> loadUntil(String conversationId, String messageId, {int maxMessages = 3000}) async {
    final db = _db;
    if (db == null) return false;
    Future<bool> stored() async => (await db.messageById(messageId))?.conversationId == conversationId;
    if (await stored()) return true;
    if (await db.oldestMessage(conversationId) == null) await loadConversation(conversationId);
    var loaded = 0;
    while (loaded < maxMessages) {
      if (await stored()) return true;
      if (!identical(db, _db)) return false;
      final oldest = await db.oldestMessage(conversationId);
      if (oldest == null) return false;
      final page = await writes.olderMessages(conversationId, oldest.id, limit: 200);
      if (!identical(db, _db)) return false;
      await db.upsertMessages(page.messages.map(messageRow).nonNulls.toList());
      loaded += page.messages.length;
      final more = _hasOlder[conversationId] = page.hasOlder || page.hasMore;
      if (!more || page.messages.isEmpty) return stored();
    }
    return stored();
  }

  // ------------------------------------------------------- paired devices

  @override
  Future<List<PairedDevice>> pairedDevices() => _write(() async {
        final me = await _m.me();
        return [
          for (final d in await _m.devices())
            PairedDevice(
              id: d.id,
              name: d.name,
              owner: d.role == v1.DeviceRoleEnum.owner,
              pairedVia: d.pairedVia.value,
              createdAt: d.createdAt,
              lastSeenAt: d.lastSeenAt,
              isThis: me.deviceId == d.id,
            ),
        ];
      });

  @override
  Future<void> revokeDevice(int id) => _write(() async {
        await _m.revokeDevice(id);
        _log.i('device_revoked');
      });

  @override
  Future<PairingCode> issuePairingCode({required bool owner, String? deviceName}) => _write(() async {
        final name = deviceName?.trim();
        final c = await _m.createPairingCode(v1.PairingCodeRequest(
          role: owner ? v1.PairingCodeRequestRoleEnum.owner : v1.PairingCodeRequestRoleEnum.viewer,
          deviceName: (name == null || name.isEmpty) ? null : name,
        ));
        // The code is shown once: never logged.
        _log.i('pairing_code', {'owner': owner});
        return PairingCode(
          code: c.code,
          qrPayload: c.qrPayload,
          expiresAt: c.expiresAt,
          owner: c.role == v1.PairingCodeIssuedRoleEnum.owner,
          deviceName: c.deviceName,
        );
      });

  @override
  Future<PairingCodeState> pairingCodeState() => _write(() async {
        final s = await _m.pairingStatus();
        return switch (s?.state) {
          null => PairingCodeState.none,
          v1.PairingStateStateEnum.pending => PairingCodeState.pending,
          v1.PairingStateStateEnum.used => PairingCodeState.used,
          _ => PairingCodeState.expired,
        };
      });

  @override
  Future<void> cancelPairingCode() => _write(() async => _m.cancelPairingCode());

  /// Cleared when the link comes up again ([setLink]).
  Set<String>? _features;

  /// The server's API has no such thing.
  static const _radioOnly = {Cap.contactMute, Cap.bluetoothPin};

  @override
  Future<void> setBluetoothPin(int? pin) => Future.error(const ActionFailed.notSupported());
  @override
  Future<MeshOp<RepeaterCliReply>> radioCli(String command, {String? confirmName}) => Future.error(const ActionFailed.notSupported());
  @override
  Future<RadioWifi?> radioWifi() => Future.error(const ActionFailed.notSupported());
  @override
  Future<void> setRadioWifi({String? ssid, String? password, bool? enabled}) => Future.error(const ActionFailed.notSupported());
  @override
  Future<String> exportIdentity() => Future.error(const ActionFailed.notSupported());
  @override
  Future<String> importIdentity(String privateKey) => Future.error(const ActionFailed.notSupported());
  @override
  Future<bool> factoryReset(String confirmName) => Future.error(const ActionFailed.notSupported());
  @override
  Stream<HeardPacketInfo> watchPackets() => Stream.error(const ActionFailed.notSupported());
  @override
  Future<void> setContactMuted(String publicKey, bool on) => Future.error(const ActionFailed.notSupported());

  @override
  Capabilities get capabilities {
    final f = _features;
    return Capabilities({
      for (final c in Cap.values)
        if (!_radioOnly.contains(c) && !_featureOf.containsKey(c) || (f?.contains(_featureOf[c]) ?? false)) c,
    }, unknown: f == null ? _featureOf.keys.toSet() : const {});
  }

  @override
  Future<Capabilities> loadCapabilities() async {
    await _serverFeatures();
    return capabilities;
  }

  Future<Set<String>> _serverFeatures() async {
    final known = _features;
    if (known != null) return known;
    try {
      return _features = (await _m.serverInfo()).features.toSet();
    } catch (e) {
      // Not remembered: the next screen asks again.
      _log.i('features_failed', {'reason': describeError(e)});
      throw actionFailedOf(e);
    }
  }

  @override
  Future<WebUiSupport> webUiSupport() async {
    final f = await _serverFeatures();
    return WebUiSupport(signOn: f.contains(webSessionFeature), embed: f.contains(webEmbedFeature));
  }

  // ------------------------------------- analyzer and observer settings (rev 10)

  static AnalyzerInfo _analyzerOf(v1.Analyzer a) => AnalyzerInfo(
        id: a.id,
        name: a.name,
        urlTemplate: a.urlTemplate,
        isDefault: a.isDefault,
        isDisabled: a.isDisabled ?? false,
      );

  /// The message links read the list again after a change.
  T _analyzersChanged<T>(T out) {
    _analyzers = null;
    _analyzersAt = null;
    return out;
  }

  @override
  Future<List<AnalyzerInfo>> analyzerList() =>
      _write(() async => [for (final a in await _m.allAnalyzers()) _analyzerOf(a)]);

  @override
  Future<AnalyzerInfo> createAnalyzer({required String name, required String urlTemplate, bool disabled = false}) =>
      _write(() async {
        final a = await _m.createAnalyzer(
          v1.AnalyzerCreate(name: name.trim(), urlTemplate: urlTemplate.trim(), isDisabled: disabled ? true : null),
          _radio,
        );
        _log.i('analyzer_added', {'disabled': disabled});
        return _analyzersChanged(_analyzerOf(a));
      });

  @override
  Future<AnalyzerInfo> updateAnalyzer(int id, {String? name, String? urlTemplate, bool? disabled}) =>
      _write(() async {
        final a = await _m.updateAnalyzer(
          id,
          v1.AnalyzerUpdate(name: name?.trim(), urlTemplate: urlTemplate?.trim(), isDisabled: disabled),
          _radio,
        );
        _log.i('analyzer_changed', {'disabled': ?disabled});
        return _analyzersChanged(_analyzerOf(a));
      });

  @override
  Future<List<AnalyzerInfo>> deleteAnalyzer(int id) => _write(() async {
        final left = await _m.deleteAnalyzer(id, _radio);
        _log.i('analyzer_deleted', {'left': left.length});
        return _analyzersChanged([for (final a in left) _analyzerOf(a)]);
      });

  @override
  Future<List<AnalyzerInfo>> setDefaultAnalyzer(int? id) => _write(() async {
        final all = await _m.setDefaultAnalyzer(id, _radio);
        _log.i('analyzer_default', {'cleared': id == null});
        return _analyzersChanged([for (final a in all) _analyzerOf(a)]);
      });

  static ObserverConfig _configOf(v1.ObserverSettings s) =>
      ObserverConfig(enabled: s.enabled, iata: s.iata, advertIntervalHours: s.advertIntervalHours);

  static ObserverBrokerInfo _brokerOf(v1.ObserverBroker b) => ObserverBrokerInfo(
        id: b.id,
        name: b.name,
        host: b.host,
        port: b.port,
        preset: (b.preset?.isEmpty ?? true) ? null : b.preset,
        tokenAuth: b.tokenAuth,
        username: b.username,
        hasPassword: b.hasPassword,
        useTls: b.useTls,
        tlsVerify: b.tlsVerify,
        isDisabled: b.isDisabled,
        connected: b.connected,
        lastError: (b.lastError?.trim().isEmpty ?? true) ? null : b.lastError!.trim(),
      );

  @override
  Future<ObserverState> observer() => _write(() async {
        final o = await _m.observer();
        final st = o.status;
        return ObserverState(
          config: _configOf(o.settings),
          status: ObserverRunState(
            enabled: st.enabled,
            running: st.running,
            reason: (st.reason?.trim().isEmpty ?? true) ? null : st.reason!.trim(),
            originId: st.originId,
            packetsSeen: st.packetsSeen,
            packetsPublished: st.packetsPublished,
          ),
          brokers: [for (final b in o.brokers) _brokerOf(b)],
          presets: [
            for (final p in o.presets)
              ObserverPresetInfo(
                id: p.id,
                label: p.label,
                host: p.host,
                port: p.port,
                url: p.url,
                auth: p.auth,
                requiresIata: p.requiresIata,
                approvalContact: (p.approvalContact?.trim().isEmpty ?? true) ? null : p.approvalContact!.trim(),
              ),
          ],
        );
      });

  @override
  Future<ObserverConfig> updateObserver({bool? enabled, String? iata, int? advertIntervalHours, bool? wifiOnly}) =>
      _write(() async {
        if (wifiOnly != null) throw const ActionFailed.notSupported(); // a radio of the phone's own only
        final s = await _m.updateObserverSettings(
          v1.ObserverSettingsUpdate(enabled: enabled, iata: iata?.trim(), advertIntervalHours: advertIntervalHours),
          _radio,
        );
        _log.i('observer_settings', {'enabled': ?enabled, 'iata': iata != null, 'advert': ?advertIntervalHours});
        return _configOf(s);
      });

  @override
  Future<ObserverBrokerInfo> saveObserverBroker(ObserverBrokerWrite w, {int? id}) => _write(() async {
        v1.ObserverBroker b;
        if (id == null) {
          b = await _m.createObserverBroker(
            v1.ObserverBrokerCreate(
              preset: w.preset,
              name: w.name?.trim(),
              host: w.host?.trim(),
              port: w.port,
              username: w.username?.trim(),
              password: w.password,
              useTls: w.useTls,
              tlsVerify: w.tlsVerify,
              isDisabled: w.isDisabled,
            ),
            _radio,
          );
          // Revision 10 at 134b94d stores a new broker enabled whatever
          // is_disabled says: switch it off at once.
          if (w.isDisabled == true && !b.isDisabled) {
            b = await _m.updateObserverBroker(b.id, v1.ObserverBrokerUpdate(isDisabled: true), _radio);
          }
        } else {
          b = await _m.updateObserverBroker(
            id,
            v1.ObserverBrokerUpdate(
              preset: w.preset,
              name: w.name?.trim(),
              host: w.host?.trim(),
              port: w.port,
              username: w.username?.trim(),
              password: w.password,
              useTls: w.useTls,
              tlsVerify: w.tlsVerify,
              isDisabled: w.isDisabled,
            ),
            _radio,
          );
        }
        // Never the password itself, nor the host.
        _log.i('observer_broker_saved', {
          'new': id == null,
          'preset': w.preset != null && w.preset!.isNotEmpty,
          'password': ?(w.password == null ? null : (w.password!.isEmpty ? 'cleared' : 'set')),
        });
        return _brokerOf(b);
      });

  @override
  Future<void> deleteObserverBroker(int id) => _write(() async {
        await _m.deleteObserverBroker(id, _radio);
        _log.i('observer_broker_deleted', const {});
      });

  @override
  Future<WebSignOnCode> webSignOnCode() => _write(() async {
        final c = await _m.webSessionCode();
        // Only a same-site path of the server's own; anything else is ignored.
        final path = c.signinPath.startsWith('/') && !c.signinPath.startsWith('//')
            ? c.signinPath
            : '/auth/app-signin';
        return WebSignOnCode(code: c.code, signinPath: path);
      });

  @override
  Future<bool> loginRoom(String publicKey, String? password, {bool save = false}) =>
      _write(() async {
        final started = await _m.loginRoom(publicKey, password, save, _radio);
        await followOperation(_m, await _m.operation(started.id));
        unawaited(refresh());
        return true;
      });

  @override
  Future<void> logoutRoom(String publicKey) => _write(() async {
        await _m.logoutRoom(publicKey, _radio);
        unawaited(refresh());
      });

  // ------------------------------------------------- own radio (stage 4.5)

  @override
  Future<RadioDetails?> radioDetails() => _write(() async {
        final r = await _m.radio();
        return r == null ? null : radioDetailsOf(r);
      });

  @override
  Future<RadioStatsInfo?> radioStats({bool fresh = false}) => _write(() async {
        if (fresh) {
          final op = await _m.startOperation('device.stats', const {}, _radio);
          return radioStatsOf(await followOperation(_m, op, readOnly: true));
        }
        return radioStatsOf(await _m.radioStats());
      });

  @override
  Future<ConfigureOutcome> configureRadio({
    String? name,
    double? lat,
    double? lon,
    AdvertLocation? advertLocation,
    int? txPower,
    RadioParams? params,
    int? hashSize,
    TelemetryMode? telemetryBase,
    TelemetryMode? telemetryLocation,
    TelemetryMode? telemetryEnvironment,
  }) =>
      _write(() async {
        final telemetry = {
          'base': ?telemetryBase?.name,
          'location': ?telemetryLocation?.name,
          'environment': ?telemetryEnvironment?.name,
        };
        final fields = <String, Object?>{
          'name': ?name,
          'lat': ?lat,
          'lon': ?lon,
          'advert_location': ?advertLocation?.name,
          'tx_power': ?txPower,
          if (params != null)
            'radio': {'freq': params.freq, 'bw': params.bw, 'sf': params.sf, 'cr': params.cr},
          'hash_size': ?hashSize,
          if (telemetry.isNotEmpty) 'telemetry': telemetry,
        };
        if (fields.isEmpty) return const ConfigureOutcome(fields: {});
        final op = await _m.startOperation('device.configure', fields, _radio);
        final out = configureOutcomeOf(await followOperation(_m, op));
        // Name and position are cached for the map and the byte counter.
        unawaited(ownRadio());
        return out;
      });

  @override
  Future<void> sendAdvert({required bool flood}) => _write(() async {
        final op = await _m.startOperation('device.advert', {'flood': flood}, _radio);
        await followOperation(_m, op);
      });

  @override
  Future<void> rebootRadio() => _write(() async {
        final op = await _m.startOperation('device.reboot', const {}, _radio);
        await followOperation(_m, op);
      });

  @override
  Future<ClockState> radioClock() => _write(() async {
        final op = await _m.startOperation('device.time', const {}, _radio);
        return clockStateOf(await followOperation(_m, op, readOnly: true));
      });

  @override
  Future<ClockState> syncRadioClock() => _write(() async {
        final op = await _m.startOperation('device.sync_clock', const {}, _radio);
        return clockStateOf(await followOperation(_m, op));
      });

  @override
  Future<List<LppValue>> ownTelemetry() => _write(() async {
        final op = await _m.startOperation('device.telemetry', const {}, _radio);
        return lppOf(await followOperation(_m, op, readOnly: true));
      });

  @override
  Future<List<RegionInfo>> regions() => _write(() async => [
        for (final r in await _m.regions()) RegionInfo(id: r.id, name: r.name, isDefault: r.isDefault),
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())));

  @override
  Future<String?> setDefaultRegion(int? id) =>
      _write(() async => (await _m.setDefaultRegion(id, _radio)).warning);

  // ------------------------------------------------- probes and telemetry

  /// Starts an operation that only waits for the mesh and hands back its
  /// follower: the result, and a cancel when the kind allows it.
  Future<MeshOp<T>> _track<T>(String kind, Map<String, Object?> params, T Function(Object?) parse,
          {Duration limit = const Duration(seconds: 200), bool readOnly = true}) =>
      _write(() async {
        final started = await _m.startOperation(kind, params, _radio);
        final result = () async {
          try {
            return parse(await followOperation(_m, started, limit: limit, readOnly: readOnly));
          } catch (e) {
            final a = actionFailedOf(e);
            _log.i('op_failed', {'kind': kind, 'reason': a.code});
            if (a.code == 'RadioChanged' || a.code == 'radio_changed') unawaited(refresh());
            throw a;
          }
        }();
        return MeshOp<T>(
          id: started.id,
          result: result,
          cancellable: started.cancellable,
          progress: _progress.stream.where((p) => p.$1 == started.id).map((p) => p.$2),
          cancel: () => _cancelOp(started.id),
        );
      });

  @override
  Future<MeshOp<TraceResult>> trace(String path) =>
      _track('path.trace', {'path': path}, TraceResult.of);

  @override
  Future<MeshOp<PingResult>> ping(String publicKey) =>
      _track('node.ping', {'contact': publicKey}, PingResult.of, limit: const Duration(seconds: 60));

  @override
  Future<MeshOp<List<DiscoveredNode>>> discoverNodes({NodeType? type}) => _track(
        'mesh.discover',
        {
          'type': switch (type) {
            NodeType.chat => 'com',
            NodeType.repeater => 'rep',
            NodeType.room => 'room',
            NodeType.sensor => 'sensor',
            _ => null,
          },
        },
        DiscoveredNode.listOf,
        // The server waits up to 45 s for the radio.
        limit: const Duration(seconds: 90),
      );

  @override
  Future<MeshOp<List<LppValue>>> contactTelemetry(String publicKey) async {
    // The database of the radio that was asked (a swap meanwhile must not
    // file the answer under another radio).
    final db = _db;
    final op = await _track('contact.telemetry', {'contact': publicKey}, lppOf);
    return MeshOp<List<LppValue>>(
      id: op.id,
      cancellable: op.cancellable,
      cancel: op.cancel,
      result: op.result.then((values) async {
        if (db != null && !_disposed) {
          try {
            await db.putTelemetry(publicKey, jsonEncode(lppToJson(values)), DateTime.now().millisecondsSinceEpoch);
          } catch (e) {
            _log.i('telemetry_cache_failed', {'reason': describeError(e)});
          }
        }
        return values;
      }),
    );
  }

  @override
  Future<CachedTelemetry?> cachedTelemetry(String publicKey) async {
    final row = await _db?.telemetry(publicKey);
    if (row == null) return null;
    try {
      return CachedTelemetry(
        values: lppOf(jsonDecode(row.lpp)),
        receivedAt: DateTime.fromMillisecondsSinceEpoch(row.receivedAt),
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> setContactPermission(String publicKey, ContactPermission flag, bool on) => _write(() async {
        // Only this flag: two quick taps never undo each other.
        final op = await _m.startOperation('contact.flags', {'contact': publicKey, flag.field: on}, _radio);
        await followOperation(_m, op);
        final c = await source.contact(publicKey);
        if (c != null) await _storeContact(c);
      });

  // ---------------------------------------------------------- repeaters

  @override
  Future<List<RepeaterInfo>> repeaters() => _write(() async {
        final listed = await _m.repeaters();
        final out = <String, RepeaterInfo>{};
        for (final r in listed) {
          if (r.type == v1.RepeaterTypeEnum.number3) continue; // rooms have their own tab
          out[r.publicKey.toLowerCase()] = repeaterInfoOf(r);
        }
        // The sessions of repeaters not in the list (revision 7); without
        // them the page knows only its own login.
        Map<String, v1.RepeaterSession>? open;
        try {
          open = {
            for (final s in await _m.repeaterSessions())
              if (s.type == v1.RepeaterSessionInfoTypeEnum.number2) s.publicKey.toLowerCase(): s.session,
          };
        } catch (e) {
          _log.i('repeater_sessions_failed', {'reason': describeError(e)});
        }
        final db = _db;
        if (db != null) {
          for (final c in await db.watchContactRows().first) {
            if (c.type != NodeType.repeater.code || !c.onDevice || out.containsKey(c.publicKey)) continue;
            final s = open?[c.publicKey.toLowerCase()];
            out[c.publicKey] = RepeaterInfo(
              publicKey: c.publicKey,
              name: c.name,
              sessionKnown: open != null,
              loggedIn: s?.loggedIn ?? false,
              isAdmin: s?.isAdmin ?? false,
              stale: s?.stale ?? false,
              loggedInAt: s?.loggedInAt?.toInt(),
              permissions: s?.permissions,
            );
          }
        }
        return out.values.toList()
          ..sort((a, b) {
            if (a.listed != b.listed) return a.listed ? -1 : 1;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
      });

  @override
  Future<RepeaterLogin> loginRepeater(String publicKey, String? password, {bool save = false}) =>
      _write(() async {
        final op = await _m.startOperation('repeater.login', {
          'public_key': publicKey,
          'password': ?password,
          'save': save,
        }, _radio);
        final res = await followOperation(_m, op, readOnly: true);
        final m = res is Map ? res : const {};
        return RepeaterLogin(
          role: m['role'] as String?,
          isAdmin: m['is_admin'] == true,
          permissions: (m['permissions'] as num?)?.toInt(),
          nodeTime: (m['node_time'] as num?)?.toInt(),
          passwordSaved: m['password_saved'] == true,
          warning: m['warning'] as String?,
        );
      });

  @override
  Future<void> logoutRepeater(String publicKey) => _write(() async {
        final op = await _m.startOperation('repeater.logout', {'public_key': publicKey}, _radio);
        await followOperation(_m, op);
      });

  @override
  Future<MeshOp<RepeaterStatus>> repeaterStatus(String publicKey) =>
      _track('repeater.status', {'public_key': publicKey}, RepeaterStatus.of);

  @override
  Future<MeshOp<List<LppValue>>> repeaterTelemetry(String publicKey) =>
      _track('repeater.telemetry', {'public_key': publicKey}, lppOf);

  @override
  Future<MeshOp<RepeaterOwnerInfo>> repeaterOwnerInfo(String publicKey, {bool withVersion = false}) async {
    if (!withVersion) return _track('repeater.owner', {'contact': publicKey}, RepeaterOwnerInfo.of);
    final first = await _track(
        'repeater.owner_info', {'public_key': publicKey}, (r) => RepeaterOwnerInfo.of(r, versionAsked: true));
    // Firmware before 1.12 (fw_ver_level < 2) does not know 0x07: the
    // server refuses before sending; the anonymous request has the rest.
    final result = first.result.catchError(
      (Object _) async {
        final r = await (await repeaterOwnerInfo(publicKey)).result;
        return RepeaterOwnerInfo(name: r.name, owner: r.owner, versionAsked: true, versionTooOld: true);
      },
      test: (e) => e is ActionFailed && (e.code == 'RadioRejected' || e.code == 'radio_rejected'),
    );
    return MeshOp(
        id: first.id, result: result, cancellable: first.cancellable, cancel: first.cancel, progress: first.progress);
  }

  @override
  Future<MeshOp<RepeaterClock>> repeaterClock(String publicKey) =>
      _track('repeater.clock', {'public_key': publicKey}, RepeaterClock.of);

  // The command text is never logged: it may hold a password.
  @override
  Future<MeshOp<RepeaterCliReply>> repeaterCli(String publicKey, String command, {String? confirmName}) => _track(
        'repeater.cli',
        {'public_key': publicKey, 'command': command, 'confirm_name': ?confirmName},
        RepeaterCliReply.of,
        readOnly: false,
      );

  @override
  Future<MeshOp<RepeaterNeighbours>> repeaterNeighbours(String publicKey) =>
      _track('repeater.neighbours', {'public_key': publicKey}, RepeaterNeighbours.of);

  @override
  Future<MeshOp<RepeaterOutcome>> removeRepeaterNeighbour(String publicKey, String prefix) {
    final p = prefix.trim().toLowerCase();
    // '' would be every neighbour; the server refuses it, and so does this.
    if (p.isEmpty || p.length.isOdd || !RegExp(r'^[0-9a-f]+$').hasMatch(p)) {
      throw ArgumentError.value(prefix, 'prefix', 'hex, an even number of digits');
    }
    return _track('repeater.neighbour_remove', {'public_key': publicKey, 'prefix': p}, RepeaterOutcome.of,
        readOnly: false);
  }

  @override
  Future<MeshOp<RepeaterOutcome>> removeAllRepeaterNeighbours(String publicKey) =>
      _track('repeater.neighbour_remove', {'public_key': publicKey, 'all': true}, RepeaterOutcome.of, readOnly: false);

  @override
  Future<MeshOp<RepeaterOutcome>> discoverRepeaterNeighbours(String publicKey) =>
      repeaterAction(publicKey, RepeaterAction.discoverNeighbours);

  /// Up to 30 s per field (the server's FIELD_TIMEOUT), the wait for the
  /// radio's request slot and a margin.
  static Duration settingsLimit(int fields) => Duration(seconds: 30 * fields + 90);

  @override
  Future<MeshOp<Map<String, RepeaterSettingRead>>> readRepeaterSettings(String publicKey, List<String> fields) {
    if (fields.isEmpty || fields.contains('password')) {
      throw ArgumentError.value(fields, 'fields', 'not empty, never the write-only password');
    }
    return _track('repeater.settings.read', {'public_key': publicKey, 'fields': fields}, repeaterSettingsReadOf,
        limit: settingsLimit(fields.length));
  }

  // The values are never logged: two of them are passwords.
  @override
  Future<MeshOp<RepeaterSettingsWritten>> writeRepeaterSettings(String publicKey, Map<String, String> values) {
    if (values.isEmpty) throw ArgumentError.value(values, 'values', 'not empty');
    return _track('repeater.settings.write', {'public_key': publicKey, 'values': values}, RepeaterSettingsWritten.of,
        limit: settingsLimit(values.length), readOnly: false);
  }

  @override
  Future<MeshOp<RepeaterRegions>> repeaterRegions(String publicKey) =>
      _track('repeater.regions.read', {'public_key': publicKey}, RepeaterRegions.of);

  // Not in the generated client before revision 12: the kind is a string.
  @override
  Future<MeshOp<RepeaterRegionNames>> repeaterRegionsAnonymous(String publicKey) =>
      _track('repeater.regions.anonymous', {'public_key': publicKey}, RepeaterRegionNames.of);

  @override
  Future<MeshOp<RegionEditResult>> editRepeaterRegion(String publicKey, RegionEdit action,
      {String? name, String? parent}) {
    final n = name?.trim() ?? '';
    final needsName = action != RegionEdit.save && action != RegionEdit.clearDefault;
    if (needsName && n.isEmpty) throw ArgumentError.value(name, 'name', 'needed for ${action.wire}');
    final p = parent?.trim() ?? '';
    return _track(
      'repeater.regions.edit',
      {
        'public_key': publicKey,
        'action': action.wire,
        if (needsName) 'name': n,
        if (action == RegionEdit.add || action == RegionEdit.move) 'parent': p,
      },
      RegionEditResult.of,
      readOnly: false,
    );
  }

  @override
  Future<MeshOp<RepeaterOutcome>> repeaterAction(String publicKey, RepeaterAction action, {String? confirmName}) =>
      _track(
        'repeater.action',
        {'public_key': publicKey, 'action': action.wire, 'confirm_name': ?confirmName},
        RepeaterOutcome.of,
        readOnly: false,
      );

  @override
  Future<void> dispose() async {
    _disposed = true;
    _outbox?.dispose();
    // Not awaited: close() of a broadcast controller completes only when every
    // listener got "done", and Riverpod 3 pauses the providers of screens
    // that are not shown, so that can be never (re-pair hang, stage 4.3).
    unawaited(_dbs.close());
    unawaited(_status.close());
    unawaited(_progress.close());
    await _db?.close();
  }
}

MessageRow _rowOf(MessagesCompanion c) => MessageRow(
      id: c.id.value,
      conversationId: c.conversationId.value,
      seq: c.seq.value,
      body: c.body.value,
      ts: c.ts.value,
      own: c.own.value,
      sender: c.sender.value,
      deliveryStatus: c.deliveryStatus.value,
      hops: c.hops.value,
      canResend: c.canResend.value,
      echoes: c.echoes.value,
      snr: c.snr.value,
      hashSize: c.hashSize.value,
      region: c.region.value,
      packetHash: c.packetHash.value,
      txtType: c.txtType.value,
      deliveryAttempt: c.deliveryAttempt.value,
      deliveryMaxAttempts: c.deliveryMaxAttempts.value,
      deliveryPath: c.deliveryPath.value,
      deliveryHashSize: c.deliveryHashSize.value,
      echoState: c.echoState.present ? c.echoState.value : null,
      autoResent: c.autoResent.present ? c.autoResent.value : false,
      rssi: c.rssi.present ? c.rssi.value : null,
    );

/// A message of no conversation (DM of an unknown contact) as the UI's model.
ChatMessage chatMessageFromApi(v1.Message m) => ChatMessage(
      id: m.id,
      conversationId: m.conversation ?? '',
      text: m.text,
      ts: m.ts,
      own: m.own,
      sender: senderOf(m),
      deliveryStatus: m.delivery?.status,
      hops: m.hops,
      canResend: m.canResend,
      echoes: m.echoes,
      snr: m.snr?.toDouble(),
      hashSize: m.hashSize,
      region: m.region,
      packetHash: m.packetHash,
      txtType: m.txtType,
      deliveryAttempt: m.delivery?.attempt,
      deliveryMaxAttempts: m.delivery?.maxAttempts,
      deliveryPath: m.delivery?.path,
      deliveryHashSize: m.delivery?.hashSize,
      echoState: echoStateOf(m),
      autoResent: m.autoResent ?? false,
      rssi: m.rssi,
    );

EchoInfo echoFromApi(v1.Echo e) => EchoInfo(
      path: e.path,
      snr: e.snr?.toDouble(),
      hops: e.hops,
      hashSize: e.hashSize,
      ts: e.ts,
      sent: e.direction == v1.EchoDirectionEnum.sent,
      rssi: e.rssi,
    );

Contact contactOf(ContactRow r) => Contact(
      publicKey: r.publicKey,
      name: r.name,
      type: NodeType.of(r.type),
      flags: r.flags,
      lastSeen: r.lastSeen,
      lastAdvert: r.lastAdvert,
      firstSeen: r.firstSeen,
      lat: r.lat,
      lon: r.lon,
      path: r.path,
      outPathLen: r.outPathLen,
      hashSize: r.hashSize,
      onDevice: r.onDevice,
      pending: r.pending,
      blocked: r.blocked,
      ignored: r.ignored,
      protected: r.isProtected,
      noAutoFlood: r.noAutoFlood,
      source: r.source,
      conversationId: r.conversation,
    );

/// The result of device.autoadd(.set): {manual, supported, types,
/// overwrite_oldest, hop_limit}.
AutoAddPolicy autoAddOf(Object? res, bool autoIgnore) {
  final m = res is Map ? res : const {};
  final types = <String, bool>{};
  if (m['types'] is Map) {
    (m['types'] as Map).forEach((k, v) => types['$k'] = v == true);
  }
  return AutoAddPolicy(
    manual: m['manual'] == true,
    supported: m['supported'] != false && m.containsKey('types'),
    types: types,
    overwriteOldest: m['overwrite_oldest'] is bool ? m['overwrite_oldest'] as bool : null,
    hopLimit: m['hop_limit'] is int ? m['hop_limit'] as int : null,
    autoIgnore: autoIgnore,
  );
}

Contact contactFromApi(v1.Contact c) => Contact(
      publicKey: c.publicKey.toLowerCase(),
      name: c.name,
      type: NodeType.of(c.type),
      flags: c.flags,
      lastSeen: c.lastSeen,
      lastAdvert: c.lastAdvert,
      firstSeen: c.firstSeen,
      lat: c.lat?.toDouble(),
      lon: c.lon?.toDouble(),
      path: c.path,
      outPathLen: c.outPathLen,
      hashSize: c.hashSize,
      onDevice: c.onDevice,
      pending: c.pending,
      blocked: c.blocked,
      ignored: c.ignored,
      protected: c.protected,
      noAutoFlood: c.noAutoFlood,
      source: c.source_,
      conversationId: c.conversation,
    );

RadioDetails radioDetailsOf(v1.Radio r) {
  double? d(num? v) => v?.toDouble();
  final freq = r.radioFreq, bw = r.radioBw, sf = r.radioSf, cr = r.radioCr;
  return RadioDetails(
    publicKey: r.publicKey,
    name: r.name,
    model: r.model,
    firmware: r.firmware.version,
    connected: r.connected,
    lat: d(r.lat),
    lon: d(r.lon),
    advertLocation: AdvertLocation.of(r.advertLocation?.value),
    hashSize: r.hashSize,
    params: freq != null && bw != null && sf != null && cr != null
        ? RadioParams(freq: freq.toDouble(), bw: bw.toDouble(), sf: sf.toInt(), cr: cr.toInt())
        : null,
    txPower: r.txPower?.toInt(),
    maxTxPower: r.maxTxPower?.toInt(),
    telemetryBase: TelemetryMode.of(r.telemetry?.base_?.value),
    telemetryLocation: TelemetryMode.of(r.telemetry?.location?.value),
    telemetryEnvironment: TelemetryMode.of(r.telemetry?.environment?.value),
    manualAdd: r.manualAdd,
    multiAcks: r.multiAcks,
    contactsUsed: r.limits.contactsUsed,
    contactsMax: r.limits.contactsMax,
    channelsUsed: r.limits.channelsUsed,
    channelsMax: r.limits.channelsMax,
  );
}

/// GET /device/stats or the device.stats result (same members).
RadioStatsInfo? radioStatsOf(Object? res) {
  if (res is! Map) return null;
  Map sub(String k) => res[k] is Map ? res[k] as Map : const {};
  num? n(Map m, String k) => m[k] is num ? m[k] as num : null;
  final radio = sub('radio'), pk = sub('packets'), st = sub('storage');
  return RadioStatsInfo(
    readAt: n(res, 'read_at')?.toInt(),
    batteryMv: n(res, 'battery_mv'),
    batteryReadAt: n(res, 'battery_read_at')?.toInt(),
    uptimeSecs: n(res, 'uptime_secs'),
    queueLen: n(res, 'queue_len'),
    errors: n(res, 'errors'),
    storageUsedKb: n(st, 'used_kb'),
    storageTotalKb: n(st, 'total_kb'),
    lastRssi: n(radio, 'last_rssi'),
    lastSnr: n(radio, 'last_snr'),
    noiseFloor: n(radio, 'noise_floor'),
    txAirSecs: n(radio, 'tx_air_secs'),
    rxAirSecs: n(radio, 'rx_air_secs'),
    sent: n(pk, 'sent'),
    recv: n(pk, 'recv'),
    floodTx: n(pk, 'flood_tx'),
    directTx: n(pk, 'direct_tx'),
    floodRx: n(pk, 'flood_rx'),
    directRx: n(pk, 'direct_rx'),
    recvErrors: n(pk, 'recv_errors'),
  );
}

ClockState clockStateOf(Object? res) {
  final m = res is Map ? res : const {};
  int? i(String k) => (m[k] as num?)?.toInt();
  return ClockState(
    radioTime: i('radio_time'),
    serverTime: i('server_time'),
    offset: i('offset'),
    outcome: m['outcome'] as String?,
  );
}

/// The device.configure result: {fields: {field: {status, error?}}, name}.
ConfigureOutcome configureOutcomeOf(Object? res) {
  final m = res is Map ? res : const {};
  final fields = <String, FieldOutcome>{};
  if (m['fields'] is Map) {
    (m['fields'] as Map).forEach((k, v) {
      final f = v is Map ? v : const {};
      fields['$k'] = FieldOutcome(applied: f['status'] == 'applied', error: f['error'] as String?);
    });
  }
  return ConfigureOutcome(fields: fields, name: m['name'] as String?);
}

RepeaterInfo repeaterInfoOf(v1.Repeater r) => RepeaterInfo(
      publicKey: r.publicKey.toLowerCase(),
      name: r.name,
      isRoom: r.type == v1.RepeaterTypeEnum.number3,
      listed: true,
      hasPassword: r.hasPassword,
      lastLoginAt: r.lastLoginAt,
      lastLoginRole: r.lastLoginRole?.value,
      loggedIn: r.session.loggedIn,
      isAdmin: r.session.isAdmin,
      stale: r.session.stale,
      loggedInAt: r.session.loggedInAt?.toInt(),
      permissions: r.session.permissions,
    );

RoomInfo roomInfoOf(v1.Room r) => RoomInfo(
      publicKey: r.publicKey.toLowerCase(),
      name: r.name,
      conversationId: r.conversation,
      canPost: r.canPost,
      loggedIn: r.session?.loggedIn ?? false,
      role: r.session?.role?.value ?? r.lastLoginRole?.value,
      stale: r.session?.stale ?? false,
      hasPassword: r.hasPassword ?? false,
      autoLogin: r.autoLogin ?? false,
      lastLoginAt: r.lastLoginAt,
      lastHeard: r.session?.lastHeard?.toInt(),
      muted: r.muted ?? false,
      viewers: switch (r.viewers) {
        v1.RoomViewersEnum.hidden => RoomViewers.hidden,
        v1.RoomViewersEnum.read => RoomViewers.read,
        v1.RoomViewersEnum.post => RoomViewers.post,
        _ => null,
      },
    );

NotifyProfile notifyProfileOf(v1.NotificationProfile p) => NotifyProfile(
      id: p.id,
      name: p.name,
      matchAll: p.match == v1.NotificationProfileMatchEnum.all,
      hasUnknownRules: p.rules.any((r) => r.type == v1.NotificationProfileRulesInnerTypeEnum.unknownDefaultOpenApi),
      rules: [
        for (final r in p.rules)
          if (switch (r.type) {
            v1.NotificationProfileRulesInnerTypeEnum.mention => NotifyRuleType.mention,
            v1.NotificationProfileRulesInnerTypeEnum.text => NotifyRuleType.text,
            v1.NotificationProfileRulesInnerTypeEnum.sender => NotifyRuleType.sender,
            _ => null,
          }
              case final t?)
            NotifyRule(t, t == NotifyRuleType.mention ? null : r.value),
      ],
    );

DmRetrySettings dmRetryOf(v1.SettingsDmRetry r) => DmRetrySettings({
      DmRetryField.directMaxRetries: r.directMaxRetries,
      DmRetryField.directFloodRetries: r.directFloodRetries,
      DmRetryField.directInterval: r.directInterval,
      DmRetryField.floodMaxRetries: r.floodMaxRetries,
      DmRetryField.floodInterval: r.floodInterval,
      DmRetryField.gracePeriod: r.gracePeriod,
    });

ChannelResendSettings channelResendOf(v1.SettingsChannelResend? r) =>
    r == null ? ChannelResendSettings.defaults : ChannelResendSettings(enabled: r.enabled, delay: r.delay);

/// The answer of POST /contacts/cleanup/preview.
CleanupPreview cleanupPreviewOf(CleanupScope scope, Map<String, Object?> j) {
  int? n(Object? v) => v is num ? v.toInt() : null;
  final kept = j['kept_back'];
  final reasons = kept is Map ? kept['reasons'] : null;
  return CleanupPreview(
    scope: scope,
    contacts: [
      for (final c in j['contacts'] as List)
        if (c is Map && c['public_key'] is String)
          CleanupContact(
            publicKey: (c['public_key'] as String).toLowerCase(),
            name: c['name'] is String ? c['name'] as String : '',
            type: NodeType.of(n(c['type'])),
            onDevice: c['on_device'] == true,
            firstSeen: n(c['first_seen']),
            lastSeen: n(c['last_seen']),
            distanceKm: (c['distance_km'] as num?)?.toDouble(),
            reasons: [for (final r in c['reasons'] as List? ?? const []) '$r'],
            newerKey: c['newer'] is Map ? (c['newer'] as Map)['public_key'] as String? : null,
            newerLastSeen: c['newer'] is Map ? n((c['newer'] as Map)['last_seen']) : null,
          ),
    ],
    keptBack: kept is Map ? n(kept['total']) ?? 0 : 0,
    keptReasons: {
      if (reasons is Map)
        for (final e in reasons.entries) '${e.key}': n(e.value) ?? 0,
    },
  );
}

/// The `settings` of GET /contacts/cleanup/settings.
CleanupNightly cleanupNightlyOf(Map<String, Object?> j) => CleanupNightly(
      enabled: j['enabled'] == true,
      hour: (j['hour'] as num?)?.toInt() ?? 1,
      scope: CleanupScope.values.asNameMap()[j['scope']] ?? CleanupScope.device,
      filters: CleanupFilters.fromJson(j['filters'] as Map? ?? const {}),
      paused: j['paused'] == true,
      timezone: j['timezone'] as String?,
    );

/// The result of a `contacts.cleanup` operation.
CleanupResult cleanupResultOf(Object? res) {
  final m = res is Map ? res : const {};
  int n(Object? v) => v is num ? v.toInt() : 0;
  return CleanupResult(
    deleted: n(m['deleted']),
    failed: n(m['failed']),
    backup: m['backup'] is String ? m['backup'] as String : null,
    failures: [
      for (final f in m['failures'] as List? ?? const [])
        if (f is Map)
          CleanupFailure(
              publicKey: '${f['public_key']}', name: f['name'] is String ? f['name'] as String : '', outcome: '${f['outcome']}'),
    ],
  );
}
