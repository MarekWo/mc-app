// MeshBackend for one paired mc-server (remote mode).
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import '../../core/net/http.dart';
import 'db/data_db.dart';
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
    required this.sink,
    String? lastRadio,
    DataDb Function(Directory dir, String serverId, String? radio)? openDb,
  })  : _radio = lastRadio,
        _openDb = openDb ?? DataDb.open;

  final String serverId;
  final Directory dataDir;
  final SyncSource source;
  final ServerStateSink sink;
  final DataDb Function(Directory, String, String?) _openDb;
  final _log = Log('backend');

  String? _radio;
  DataDb? _db;
  SyncEngine? _engine;
  bool _knowsRadio = false;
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
    _dbs.add(_db);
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
    } catch (e) {
      final reason = describeError(e);
      _log.i('sync_failed', {'reason': reason});
      if (e is DioException && e.response?.statusCode == 401 && errorCode(e) != null) {
        await sink.authRevoked(serverId);
        _emit(_current.copyWith(syncing: false, link: LinkState.authRevoked, lastSyncError: reason));
        return;
      }
      _emit(_current.copyWith(syncing: false, lastSyncError: reason));
    }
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
      );

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _dbs.close();
    await _status.close();
    await _db?.close();
  }
}
