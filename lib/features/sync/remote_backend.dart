// MeshBackend for one paired mc-server (remote mode).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import '../../core/net/http.dart';
import 'db/data_db.dart';
import 'outbox.dart';
import 'sync_engine.dart';
import 'sync_source.dart';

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
    String? lastRadio,
    DataDb Function(Directory dir, String serverId, String? radio)? openDb,
  })  : _radio = lastRadio,
        _openDb = openDb ?? DataDb.open;

  final String serverId;
  final Directory dataDir;
  final SyncSource source;
  final WriteSource writes;
  final ServerStateSink sink;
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

  void setLink(LinkState link) => _emit(_current.copyWith(link: link));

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
    await _db?.close();
  }
}
