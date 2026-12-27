// As much of MQTT 3.1.1 as an observer needs: connect with a last will,
// publish at QoS 0, ping, disconnect. It has no timers and does not connect
// again by itself: that is up to its owner, whose deadlines work while the
// phone sleeps (docs/direct-mode-design.md, sections 2 and 15).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Where a broker is.
class MqttAddress {
  const MqttAddress(this.host, this.port, {this.webSocketPath, this.tls = true, this.verify = true});

  final String host;
  final int port;

  /// Null: MQTT directly over TCP.
  final String? webSocketPath;
  final bool tls;

  /// Whether the certificate must be right.
  final bool verify;
}

/// The bytes to and from a broker.
abstract interface class MqttPipe {
  Stream<List<int>> get input;

  /// Done when the system took [bytes]. Never called before the last one is
  /// done.
  Future<void> write(Uint8List bytes);
  Future<void> close();
}

typedef MqttDial = Future<MqttPipe> Function(MqttAddress to);

const _dialLimit = Duration(seconds: 30), _closeLimit = Duration(seconds: 2);

/// Fails after [limit] whatever hangs. A [TimeoutException] says that a socket
/// may be left: until TLS is agreed on, Dart gives no way to close it, and it
/// stays until the other side does. So not any number of these.
Future<MqttPipe> openMqttPipe(MqttAddress to, {Duration limit = _dialLimit}) async {
  final path = to.webSocketPath;
  Socket? socket;
  var late = false;
  Future<Socket> connect() async {
    final s = to.tls
        ? await SecureSocket.connect(to.host, to.port,
            timeout: limit, onBadCertificate: to.verify ? null : (_) => true)
        : await Socket.connect(to.host, to.port, timeout: limit);
    if (late) s.destroy();
    return socket = s;
  }

  Future<MqttPipe> open() async {
    if (path == null) return _SocketPipe(await connect());
    // Its own way to the socket: a WebSocket alone cannot be cut off.
    final http = HttpClient()
      ..findProxy = ((_) => 'DIRECT')
      ..connectionFactory = (_, _, _) async => ConnectionTask.fromSocket(connect(), () {});
    try {
      final ws = await WebSocket.connect(
        Uri(scheme: to.tls ? 'wss' : 'ws', host: to.host, port: to.port, path: path).toString(),
        protocols: const ['mqtt'],
        compression: CompressionOptions.compressionOff,
        customClient: http,
      );
      return _WebSocketPipe(ws, socket!);
    } finally {
      http.close(); // the open socket is no longer its own
    }
  }

  final opening = open();
  try {
    return await opening.timeout(limit);
  } on TimeoutException {
    late = true;
    opening.ignore();
    final s = socket;
    if (s == null) rethrow;
    s.destroy();
    throw const SocketException('no answer');
  }
}

class _SocketPipe implements MqttPipe {
  _SocketPipe(this._socket) {
    _socket.done.ignore(); // an error also ends [input] or a [write]
  }
  final Socket _socket;

  @override
  Stream<List<int>> get input => _socket;

  @override
  Future<void> write(Uint8List bytes) {
    _socket.add(bytes);
    return _socket.flush();
  }

  @override
  Future<void> close() async {
    try {
      await _socket.close().timeout(_closeLimit);
    } catch (_) {
      // gone already
    }
    _socket.destroy();
  }
}

class _WebSocketPipe implements MqttPipe {
  _WebSocketPipe(this._socket, this._under) {
    _socket.done.ignore();
  }
  final WebSocket _socket;
  final Socket _under;

  @override
  Stream<List<int>> get input =>
      _socket.map((d) => d is List<int> ? d : throw const FormatException('text from the broker'));

  /// `add` alone would gather without a limit what a slow link cannot take.
  @override
  Future<void> write(Uint8List bytes) => _socket.addStream(Stream.value(bytes));

  @override
  Future<void> close() async {
    try {
      await _socket.close().timeout(_closeLimit);
    } catch (_) {
      // gone already, the broker does not answer, or a write hangs
    }
    _under.destroy();
  }
}

// ---- packets

abstract final class MqttAnswer {
  static const ok = 0;
  static const badLogin = 4;
  static const notAuthorized = 5;
}

Uint8List _packet(int first, List<int> body) {
  final size = <int>[];
  var n = body.length;
  do {
    size.add((n & 0x7F) | (n > 0x7F ? 0x80 : 0));
    n >>= 7;
  } while (n > 0);
  return Uint8List.fromList([first, ...size, ...body]);
}

List<int> _u16(int v) => [v >> 8 & 0xFF, v & 0xFF];
List<int> _block(List<int> b) => [..._u16(b.length), ...b];

/// A message at QoS 0, ready for any number of brokers.
Uint8List mqttPublish(String topic, List<int> message, {bool retain = false}) =>
    _packet(0x30 | (retain ? 1 : 0), [..._block(utf8.encode(topic)), ...message]);

/// What the broker is told at the start.
class MqttLogin {
  const MqttLogin({
    required this.clientId,
    this.username = '',
    this.password = '',
    required this.willTopic,
    required this.will,
    required this.keepAlive,
  });

  /// [password]: goes only with a [username], as the protocol wants it.
  final String clientId, username, password, willTopic;

  /// Published by the broker, retained, when the connection is lost.
  final List<int> will;
  final Duration keepAlive;

  Uint8List get _bytes {
    final user = username.isNotEmpty, pass = user && password.isNotEmpty;
    const clean = 0x02, hasWill = 0x04, willRetain = 0x20;
    return _packet(0x10, [
      ..._block(utf8.encode('MQTT')),
      4, // 3.1.1
      clean | hasWill | willRetain | (pass ? 0x40 : 0) | (user ? 0x80 : 0),
      ..._u16(keepAlive.inSeconds),
      ..._block(utf8.encode(clientId)),
      ..._block(utf8.encode(willTopic)),
      ..._block(will),
      if (user) ..._block(utf8.encode(username)),
      if (pass) ..._block(utf8.encode(password)),
    ]);
  }
}

/// One connection, from the login to its end.
class MqttConnection {
  MqttConnection(this._pipe, MqttLogin login, {required this.onAnswer, required this.onPong, required this.onLost}) {
    _sub = _pipe.input.listen(_onBytes, onError: (Object e) => _lost('${e.runtimeType}'), onDone: () => _lost('closed'));
    _put(login._bytes);
  }

  final MqttPipe _pipe;

  /// The answer to the login, see [MqttAnswer].
  final void Function(int code) onAnswer;
  final void Function() onPong;

  /// Not called after [finish] or [abort]. The reason holds no address.
  final void Function(String why) onLost;

  /// What waits for a slow broker, in bytes; more is not taken.
  static const maxWaiting = 64 * 1024;

  /// The broker has nothing long to say to us.
  static const _maxIncoming = 4 * 1024;

  late final StreamSubscription<List<int>> _sub;
  final _waiting = <Uint8List>[];
  int _waitingBytes = 0;
  Future<void>? _writing;
  bool _over = false;
  var _in = <int>[];

  /// False: not sent, as the broker is too slow or gone.
  bool send(Uint8List packet) {
    if (_over || _waitingBytes + packet.length > maxWaiting) return false;
    _put(packet);
    return true;
  }

  void ping() => _put(Uint8List.fromList(const [0xC0, 0]));

  /// Says goodbye, so the broker keeps the last will to itself. What was sent
  /// before still goes out, if that does not take long.
  Future<void> finish() async {
    if (_over) return;
    _put(Uint8List.fromList(const [0xE0, 0]));
    _over = true;
    try {
      await _writing?.timeout(_closeLimit);
    } on TimeoutException {
      // closed all the same
    }
    await _close();
  }

  void abort() {
    if (_over) return;
    _over = true;
    unawaited(_close());
  }

  Future<void> _close() async {
    _waiting.clear();
    unawaited(_sub.cancel());
    await _pipe.close();
  }

  void _lost(String why) {
    if (_over) return;
    abort();
    onLost(why);
  }

  void _put(Uint8List packet) {
    if (_over) return;
    _waiting.add(packet);
    _waitingBytes += packet.length;
    _writing ??= _write();
  }

  Future<void> _write() async {
    try {
      while (_waiting.isNotEmpty) {
        final b = BytesBuilder(copy: false);
        _waiting.forEach(b.add);
        _waiting.clear();
        final all = b.takeBytes();
        await _pipe.write(all);
        _waitingBytes -= all.length;
      }
    } catch (e) {
      _lost('${e.runtimeType}');
    } finally {
      _writing = null;
    }
  }

  void _onBytes(List<int> bytes) {
    _in.addAll(bytes);
    while (!_over && _in.isNotEmpty) {
      // The answer to the login or to a ping: we asked for nothing else.
      if (_in[0] != 0x20 && _in[0] != 0xD0) return _lost('bad data');
      var size = 0, at = 1;
      for (;; at++) {
        if (at >= _in.length) return;
        size |= (_in[at] & 0x7F) << 7 * (at - 1);
        if (_in[at] & 0x80 == 0) break;
        if (at == 4) return _lost('bad data');
      }
      if (size > _maxIncoming) return _lost('bad data');
      final end = at + 1 + size;
      if (_in.length < end) return;
      final pong = _in[0] == 0xD0, body = _in.sublist(at + 1, end);
      _in = _in.sublist(end);
      if (body.length != (pong ? 0 : 2)) return _lost('bad data');
      pong ? onPong() : onAnswer(body[1]);
    }
  }
}
