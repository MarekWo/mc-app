// Reconnecting client of /api/v1/ws (ADR-003, OpenAPI GET /api/v1/ws).
//
// Pure Dart: the socket, the clocks and the random source are injected, so
// the reconnect logic runs under fake_async in tests. Used by the background
// service isolate (notifications) and by the UI isolate when the service is
// off (sync hints). Behaviour measured in stage 4.1 (spike):
// - JSON ping every 45 s or so, always under 60 s (nginx's default idle
//   timeout, T34); the link is dead when no pong came for 20 s of wall
//   time AND 10 s of monotonic time (a CPU asleep in Doze stops the monotonic
//   clock, so a late timer alone does not kill a healthy socket);
// - backoff 1, 2, 5, 10, 30, 60 s with +-20 % jitter, reset once live;
// - when the network comes back: connect at once instead of waiting out the
//   backoff (4.1 measured 53 s of needless waiting);
// - close 4001: the token was revoked: stop, do not retry with it.
//
// Notify-only mode (api_revision 3, feature ws.notify_mode): the resume asks
// for `mode: notify`; the server then sends only alerts (each with its own
// notification cursor), caught_up, pong (with a cursor) and progress + 4008
// when far behind. 4010: a newer notify socket of this device took over, so
// this one stops. A server without the mode streams everything; caught_up
// then lacks `"mode": "notify"` and [WsClient.notifyActive] stays false.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// One open socket, as the client needs it.
abstract interface class WsConnection {
  Stream<dynamic> get stream;
  void add(String data);
  Future<void> close([int? code, String? reason]);
  int? get closeCode;
  String? get closeReason;
}

typedef WsConnector = Future<WsConnection> Function(
    Uri uri, Map<String, String> headers);

/// The real connector: dart:io WebSocket with the token (and proxy Basic
/// auth) in the handshake, as api-v1-gaps.md section 4 recommends.
Future<WsConnection> ioConnector(Uri uri, Map<String, String> headers) async {
  final ws = await WebSocket.connect(uri.toString(), headers: headers)
      .timeout(const Duration(seconds: 20));
  return _IoConnection(ws);
}

class _IoConnection implements WsConnection {
  _IoConnection(this._ws);
  final WebSocket _ws;
  @override
  Stream<dynamic> get stream => _ws;
  @override
  void add(String data) => _ws.add(data);
  @override
  Future<void> close([int? code, String? reason]) => _ws.close(code, reason);
  @override
  int? get closeCode => _ws.closeCode;
  @override
  String? get closeReason => _ws.closeReason;
}

enum WsState {
  idle,
  connecting,
  replaying,
  live,
  waiting,
  authRevoked,
  stopped,

  /// Close 4010: a newer notify socket of the same device took over. Not
  /// retried (only [WsClient.reconnectNow] revives it).
  replaced,
}

/// Things the client reports. Handlers run synchronously on the client's zone.
abstract class WsListener {
  void onState(WsState state) {}

  /// `ready` frame: role and the radio the server drives.
  void onReady(String? role, String? radio) {}

  /// A SyncEvent, replayed or live. [cursor] is the resume point after it.
  void onEvent(Map<String, dynamic> event, String cursor, {required bool replay}) {}

  /// The replay is over: everything up to [cursor] has been delivered.
  void onCaughtUp(String cursor) {}

  /// The cursor could not be continued: keep [cursor], re-read resources.
  void onResync(String cursor, String? reason, String? radio) {}

  /// A notify frame (NotifyFrame body). [replay]: it came before caught_up
  /// (notify mode replays the alerts missed since the resume cursor).
  void onNotify(Map<String, dynamic> notify, {required bool replay}) {}

  /// Notify mode: alerts were sent up to [cursor] (pong, progress).
  void onNotifyCursor(String cursor) {}

  /// The socket went away after being live (the caller fetches what it may
  /// have missed: /notifications, /sync).
  void onLinkLost({required int? code}) {}

  /// Close 4008 (lagging) or 4009 (event log changed): catch up via /sync.
  void onCatchUpNeeded(int code) {}

  /// An `operation` frame (owners, full mode): [event] operation.started,
  /// operation.progress (the operation carries `info`) or operation.finished.
  void onOperation(String event, Map<String, dynamic> operation) {}
}

class WsTiming {
  const WsTiming({
    this.pingEvery = const Duration(seconds: 40),
    this.pongWallLimit = const Duration(seconds: 20),
    this.pongMonoLimit = const Duration(seconds: 10),
    this.tick = const Duration(seconds: 15),
    this.connectStuck = const Duration(seconds: 30),
    this.backoff = const [1, 2, 5, 10, 30, 60],
  });

  /// Sent at the first [tick] after it, so up to one tick later: at most 55 s.
  final Duration pingEvery;
  final Duration pongWallLimit;
  final Duration pongMonoLimit;
  final Duration tick;
  final Duration connectStuck;

  /// Seconds, by attempt number; the last value repeats.
  final List<int> backoff;
}

class WsClient {
  WsClient({
    required this.uri,
    required this.headers,
    required this.token,
    required this.cursor,
    required this.listener,
    WsConnector? connector,
    DateTime Function()? wallClock,
    int Function()? monoMs,
    Random? random,
    this.timing = const WsTiming(),
    this.notifyMode = false,
    this.serverPingInterval,
  })  : _connector = connector ?? ioConnector,
        _wall = wallClock ?? DateTime.now,
        _mono = monoMs ?? _defaultMono,
        _rnd = random ?? Random();

  static final Stopwatch _sw = Stopwatch()..start();
  static int _defaultMono() => _sw.elapsedMilliseconds;

  final Uri uri;
  final Map<String, String> headers;
  final String token;

  /// The cursor to resume from (last one the caller stored), read at every
  /// connect. Null: the server answers resync_required with its head.
  final String? Function() cursor;
  final WsListener listener;
  final WsTiming timing;

  /// Ask for the notify-only stream (alerts only).
  final bool notifyMode;

  /// Seconds between the server's protocol pings, asked for in notify mode
  /// (honoured for device tokens only). The client's own JSON ping
  /// ([WsTiming.pingEvery]) keeps proxies with an idle timeout open.
  final int? serverPingInterval;

  final WsConnector _connector;
  final DateTime Function() _wall;
  final int Function() _mono;
  final Random _rnd;

  WsConnection? _conn;
  StreamSubscription<dynamic>? _sub;
  int _gen = 0;
  int _attempt = 0;
  WsState _state = WsState.idle;
  bool _networkUp = true;
  Timer? _ticker;
  Timer? _retryTimer;
  DateTime? _connectStart;
  DateTime? _pingWall;
  int? _pingMono;
  DateTime _lastPingSent = DateTime.fromMillisecondsSinceEpoch(0);
  String? _lastCursor;
  String? _resumedFrom;
  bool _notifyActive = false;
  int? _effectivePing;

  WsState get state => _state;

  /// The server confirmed notify mode on this connection (caught_up).
  bool get notifyActive => _notifyActive;

  /// The cursor the current connection resumed from.
  String? get resumedFrom => _resumedFrom;

  /// The server's ping interval in seconds, as caught_up said (notify mode).
  int? get effectivePingInterval => _effectivePing;
  int get attempt => _attempt;

  /// Last cursor seen on this socket (events, caught_up, resync_required).
  String? get lastCursor => _lastCursor;

  void start() {
    if (_state != WsState.idle && _state != WsState.stopped) return;
    _ticker = Timer.periodic(timing.tick, (_) => _tick());
    _connect();
  }

  Future<void> stop() async {
    _setState(WsState.stopped);
    _ticker?.cancel();
    _retryTimer?.cancel();
    await _closeCurrent(1000, 'stopped');
  }

  /// Connectivity changed. Up: connect now (backoff reset). Down: drop the
  /// socket and wait for the network instead of burning retries.
  void setNetworkAvailable(bool up) {
    final wasUp = _networkUp;
    _networkUp = up;
    if (_isFinal) return;
    if (up && !wasUp) {
      _attempt = 0;
      if (_state == WsState.waiting) {
        _retryTimer?.cancel();
        _connect();
      } else if (_state == WsState.live) {
        // The route may have changed (Wi-Fi <-> mobile): prove the link now.
        _sendPing();
      }
    } else if (!up && wasUp && _state != WsState.live) {
      _retryTimer?.cancel();
      _setState(WsState.waiting);
    }
  }

  /// Force a fresh connection (the user tapped reconnect).
  void reconnectNow() {
    if (_state == WsState.stopped || _state == WsState.authRevoked) return;
    if (_state == WsState.replaced) {
      _ticker?.cancel();
      _ticker = Timer.periodic(timing.tick, (_) => _tick());
    }
    _attempt = 0;
    _retryTimer?.cancel();
    _drop('manual', retry: false);
    _connect();
  }

  // ---------------------------------------------------------------- connect

  Future<void> _connect() async {
    if (_isFinal) return;
    if (_state == WsState.connecting || _state == WsState.replaying) return;
    if (!_networkUp) {
      _setState(WsState.waiting);
      return;
    }
    final gen = ++_gen;
    _attempt++;
    _notifyActive = false;
    _connectStart = _wall();
    _setState(WsState.connecting);
    try {
      final conn = await _connector(uri, headers);
      if (gen != _gen || _state == WsState.stopped) {
        unawaited(conn.close(1000));
        return;
      }
      _conn = conn;
      _sub = conn.stream.listen(
        (raw) => _onFrame(gen, raw),
        onDone: () => _onClosed(gen, conn.closeCode),
        onError: (Object _) => _onClosed(gen, null),
        cancelOnError: true,
      );
      conn.add(jsonEncode({'type': 'auth', 'token': token}));
    } catch (_) {
      if (gen != _gen) return;
      _scheduleRetry();
    }
  }

  void _onFrame(int gen, dynamic raw) {
    if (gen != _gen || raw is! String) return;
    final Map<String, dynamic> f;
    try {
      f = (jsonDecode(raw) as Map).cast<String, dynamic>();
    } catch (_) {
      return;
    }
    switch (f['type']) {
      case 'ready':
        _setState(WsState.replaying);
        listener.onReady(f['role'] as String?, f['radio'] as String?);
        _resumedFrom = cursor();
        _conn?.add(jsonEncode({
          'type': 'resume',
          'cursor': _resumedFrom,
          if (notifyMode) 'mode': 'notify',
          if (notifyMode && serverPingInterval != null) 'ping_interval': serverPingInterval,
        }));
      case 'resync_required':
        final c = f['cursor'] as String?;
        if (c != null) {
          _lastCursor = c;
          listener.onResync(c, f['reason'] as String?, f['radio'] as String?);
        }
      case 'event':
        final e = (f['event'] as Map?)?.cast<String, dynamic>();
        final c = e?['cursor'] as String?;
        if (e == null || c == null) return;
        _lastCursor = c;
        listener.onEvent(e, c, replay: _state != WsState.live);
      case 'caught_up':
        final c = f['cursor'] as String?;
        if (c != null) _lastCursor = c;
        _notifyActive = notifyMode && f['mode'] == 'notify';
        final pi = f['ping_interval'];
        _effectivePing = pi is int ? pi : null;
        _attempt = 0;
        _pingWall = null;
        _lastPingSent = _wall();
        _setState(WsState.live);
        if (c != null) listener.onCaughtUp(c);
      case 'notify':
        final n = (f['notify'] as Map?)?.cast<String, dynamic>();
        if (n == null) return;
        final c = n['cursor'];
        if (c is String && notifyMode) _lastCursor = c;
        listener.onNotify(n, replay: _state != WsState.live);
      case 'pong':
        _pingWall = null;
        _pingMono = null;
        final c = f['cursor'];
        if (c is String && _notifyActive) {
          _lastCursor = c;
          listener.onNotifyCursor(c);
        }
      case 'progress':
        // Notify mode, far behind: the alerts up to here came; 4008 follows.
        final c = f['cursor'];
        if (c is String && notifyMode) {
          _lastCursor = c;
          listener.onNotifyCursor(c);
        }
      case 'operation':
        final op = (f['operation'] as Map?)?.cast<String, dynamic>();
        final ev = f['event'];
        if (op != null && ev is String) listener.onOperation(ev, op);
      default:
        break; // device_status, operation.result, error, unknown types: ignored here
    }
  }

  void _onClosed(int gen, int? code) {
    if (gen != _gen) return;
    final wasLive = _state == WsState.live;
    _cleanup();
    if (wasLive) listener.onLinkLost(code: code);
    if (code == 4001) {
      _ticker?.cancel();
      _setState(WsState.authRevoked);
      return;
    }
    if (code == 4010) {
      _ticker?.cancel();
      _retryTimer?.cancel();
      _setState(WsState.replaced);
      return;
    }
    if (code == 4008 || code == 4009) {
      listener.onCatchUpNeeded(code!);
      _attempt = 0;
    }
    _scheduleRetry();
  }

  void _drop(String why, {bool retry = true}) {
    final wasLive = _state == WsState.live;
    final conn = _conn;
    _gen++;
    _cleanup();
    if (conn != null) unawaited(conn.close(1000, why).catchError((_) {}));
    _setState(WsState.waiting);
    if (wasLive) listener.onLinkLost(code: null);
    if (retry) _scheduleRetry();
  }

  void _cleanup() {
    unawaited(_sub?.cancel());
    _sub = null;
    _conn = null;
    _pingWall = null;
    _pingMono = null;
  }

  Future<void> _closeCurrent(int code, String reason) async {
    final conn = _conn;
    _gen++;
    _cleanup();
    try {
      // dart:io waits for the peer's close frame with no limit; a server that
      // already dropped us (4001) or a dead route never sends one.
      await conn?.close(code, reason).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  /// Delay before the next attempt, by [attempt] (1-based), with jitter.
  Duration backoffFor(int attempt) {
    final b = timing.backoff;
    final base = b[min(max(attempt - 1, 0), b.length - 1)];
    final ms = (base * 1000 * (0.8 + 0.4 * _rnd.nextDouble())).round();
    return Duration(milliseconds: ms);
  }

  bool get _isFinal =>
      _state == WsState.stopped || _state == WsState.authRevoked || _state == WsState.replaced;

  void _scheduleRetry() {
    if (_isFinal) return;
    _setState(WsState.waiting);
    _retryTimer?.cancel();
    if (!_networkUp) return; // setNetworkAvailable(true) connects
    _retryTimer = Timer(backoffFor(_attempt), _connect);
  }

  // --------------------------------------------------------------- liveness

  void _tick() {
    final now = _wall();
    if ((_state == WsState.connecting || _state == WsState.replaying) &&
        _connectStart != null &&
        now.difference(_connectStart!) > timing.connectStuck) {
      _drop('connect_stuck');
      return;
    }
    if (_state != WsState.live) return;
    if (_pingWall != null) {
      final wallLate = now.difference(_pingWall!) > timing.pongWallLimit;
      final monoLate =
          _mono() - (_pingMono ?? _mono()) > timing.pongMonoLimit.inMilliseconds;
      if (wallLate && monoLate) _drop('liveness');
      return;
    }
    if (now.difference(_lastPingSent) >= timing.pingEvery) _sendPing();
  }

  void _sendPing() {
    if (_state != WsState.live || _pingWall != null) return;
    _pingWall = _wall();
    _pingMono = _mono();
    _lastPingSent = _pingWall!;
    try {
      _conn?.add('{"type":"ping"}');
    } catch (_) {
      _drop('ping_failed');
    }
  }

  void _setState(WsState s) {
    if (_state == s) return;
    _state = s;
    listener.onState(s);
  }
}
