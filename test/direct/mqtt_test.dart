// The way to a broker over real sockets: TCP, TLS and WebSocket.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/features/direct/observer/mqtt.dart';

import '../support/fake_broker.dart';

/// Joins a client's socket to a [FakeBroker].
Future<void> serve(FakeBroker broker, Stream<List<int>> input, void Function(List<int>) out, void Function() close) async {
  final s = await broker.dial(const MqttAddress('', 0)) as BrokerSession;
  s.input.listen(out, onDone: close);
  input.listen((b) => s.write(Uint8List.fromList(b)), onDone: s.drop, onError: (_) => s.drop());
}

void main() {
  // The test's own certificate: signed by nobody, for this file only.
  final tls = SecurityContext()
    ..useCertificateChain('test/fixtures/test_only_cert.pem')
    ..usePrivateKey('test/fixtures/test_only_key.pem');
  late FakeBroker broker;
  setUp(() => broker = FakeBroker());

  /// Logs in, pings, publishes something long and leaves.
  Future<void> talk(MqttAddress to) async {
    final answered = Completer<int>(), pong = Completer<void>();
    final c = MqttConnection(
      await openMqttPipe(to),
      const MqttLogin(
          clientId: 'x', username: 'u', password: 'p', willTopic: 't/status', will: [0x7B, 0x7D], keepAlive: Duration(minutes: 15)),
      onAnswer: answered.complete,
      onPong: pong.complete,
      onLost: (why) => fail('lost: $why'),
    );
    expect(await answered.future, 0);
    c.ping();
    await pong.future;
    final long = 'ż' * 9000;
    expect(c.send(mqttPublish('t/packets', utf8.encode(long))), isTrue);
    await c.finish();
    final s = broker.last;
    for (var i = 0; i < 200 && !s.closed; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect((s.username, s.password, s.will, s.goodbye, s.closed), ('u', 'p', '{}', true, true));
    expect(broker.messages.single.text, long);
  }

  test('TCP', () async {
    final server = await ServerSocket.bind('127.0.0.1', 0);
    server.listen((s) => serve(broker, s, s.add, s.destroy));
    await talk(MqttAddress('127.0.0.1', server.port, tls: false));
    await server.close();
  });

  test('TLS: a certificate nobody signed is refused, unless the user said otherwise', () async {
    final server = await SecureServerSocket.bind('127.0.0.1', 0, tls);
    server.listen((s) => serve(broker, s, s.add, s.destroy), onError: (_) {});
    await expectLater(openMqttPipe(MqttAddress('127.0.0.1', server.port)), throwsA(isA<HandshakeException>()));
    expect(broker.dials, 0);
    await talk(MqttAddress('127.0.0.1', server.port, verify: false));
    await server.close();
  });

  for (final secure in [false, true]) {
    test('WebSocket${secure ? ' over TLS' : ''}', () async {
      final server = secure
          ? await HttpServer.bindSecure('127.0.0.1', 0, tls)
          : await HttpServer.bind('127.0.0.1', 0);
      String? path;
      server.listen((r) async {
        path = r.uri.path;
        final ws = await WebSocketTransformer.upgrade(r, protocolSelector: (p) => p.contains('mqtt') ? 'mqtt' : '');
        unawaited(serve(broker, ws.cast<List<int>>(), ws.add, ws.close));
      }, onError: (_) {});
      if (secure) {
        await expectLater(openMqttPipe(MqttAddress('127.0.0.1', server.port, webSocketPath: '/')),
            throwsA(isA<HandshakeException>()));
      }
      await talk(MqttAddress('127.0.0.1', server.port, webSocketPath: '/ws', tls: secure, verify: false));
      expect(path, '/ws');
      await server.close(force: true);
    });
  }

  test('a broker that closes is noticed', () async {
    final server = await ServerSocket.bind('127.0.0.1', 0);
    server.listen((s) => serve(broker..answer = (_) => 5, s, s.add, s.destroy));
    final lost = Completer<String>(), codes = <int>[];
    MqttConnection(
      await openMqttPipe(MqttAddress('127.0.0.1', server.port, tls: false)),
      const MqttLogin(clientId: 'x', willTopic: 't', will: [], keepAlive: Duration(minutes: 1)),
      onAnswer: codes.add,
      onPong: () {},
      onLost: lost.complete,
    );
    await lost.future.timeout(const Duration(seconds: 5));
    expect(codes, [5]);
    await server.close();
  });
}
