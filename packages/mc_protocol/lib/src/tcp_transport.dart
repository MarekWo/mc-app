import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'serial_codec.dart';
import 'transport.dart';

/// A radio with Wi-Fi. It serves one client: a new one replaces the old.
class TcpTransport extends RadioTransport {
  TcpTransport({required this.host, required this.port, this.log, this.connectTimeout = const Duration(seconds: 10)});

  final String host;
  final int port;
  final RadioLog? log;
  final Duration connectTimeout;

  Socket? _socket;
  Timer? _retry;
  int _failures = 0;
  bool _stopped = true, _connecting = false;
  final _decoder = SerialDecoder();

  @override
  TransportKind get kind => TransportKind.tcp;
  @override
  bool get isUp => _socket != null;

  @override
  Future<void> start() async {
    _stopped = false;
    unawaited(_connect());
  }

  Future<void> _connect() async {
    if (_stopped || _connecting || _socket != null) return;
    _connecting = true;
    _retry?.cancel();
    try {
      final s = await Socket.connect(host, port, timeout: connectTimeout);
      if (_stopped) {
        s.destroy();
        return;
      }
      s.setOption(SocketOption.tcpNoDelay, true);
      _socket = s;
      _failures = 0;
      _decoder.reset();
      s.listen((d) {
        for (final f in _decoder.add(d)) {
          if (!identical(_socket, s)) return;
          onEvent?.call(TransportFrame(f));
        }
      }, onError: (Object _) => _lost(s, 'error'), onDone: () => _lost(s, 'closed'), cancelOnError: true);
      unawaited(s.done.then((_) {}, onError: (Object _) => _lost(s, 'write error')));
      onEvent?.call(const TransportUp());
    } catch (e) {
      // Never the address: it is in the user's network.
      log?.call('tcp_connect_failed', {'n': ++_failures, 'err': e.runtimeType});
      _schedule(backoffSeconds(_failures));
    } finally {
      _connecting = false;
    }
  }

  void _schedule(int seconds) {
    if (_stopped) return;
    _retry?.cancel();
    _retry = Timer(Duration(seconds: seconds), _connect);
  }

  void _lost(Socket s, String why) {
    if (!identical(_socket, s)) return;
    _socket = null;
    s.destroy();
    onEvent?.call(TransportDown(why));
    _schedule(1);
  }

  @override
  Future<void> send(Uint8List frame) async {
    final s = _socket;
    if (s == null) throw StateError('tcp down');
    s.add(encodeSerial(frame));
  }

  @override
  Future<void> reset(String why) async {
    final s = _socket;
    if (s != null) _lost(s, 'reset: $why');
  }

  @override
  void kick(String why) {
    if (_stopped || _socket != null) return;
    _failures = 0;
    unawaited(_connect());
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    _retry?.cancel();
    final s = _socket;
    _socket = null;
    s?.destroy();
  }
}
