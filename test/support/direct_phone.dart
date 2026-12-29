// A phone with the app and a simulated radio: the real DirectBackend and
// engine, with two connections to one database file, as the UI and the service
// have them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/db/radio_db.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/device_link.dart';
import 'package:mc_app/features/direct/device_secrets.dart';
import 'package:mc_app/features/direct/device_session.dart';
import 'package:mc_app/features/direct/direct_backend.dart';
import 'package:mc_app/features/direct/engine/engine_port.dart';
import 'package:mc_app/features/direct/engine/engine_wake.dart';
import 'package:mc_app/features/direct/engine/radio_engine.dart' show EngineLink;
import 'package:mc_app/features/direct/observer/mqtt.dart';
import 'package:mc_app/features/direct/settings_library.dart';
import 'package:mc_app/features/notifications/message_alert.dart';
import 'package:mc_protocol/mc_protocol.dart' show PathLen, RadioContact, channelIdOf, hashtagChannelKey, toHex;
import 'package:mc_protocol/testing.dart';

final radioKey = 'ab' * 32;
final alice = 'a1' * 32;
final bob = 'b2' * 32;
final testChannel = 'c:${channelIdOf(secret: hashtagChannelKey('#test'))}';

class LogLines implements LogSink {
  final lines = <String>[];
  @override
  void write(String line) => lines.add(line);

  /// Rules of every run: no PIN, no channel key, no text in the log.
  void check() {
    final all = lines.join('\n');
    expect(all, isNot(contains('${SimRadio.blePin}')));
    expect(all, isNot(contains(toHex(hashtagChannelKey('#test')))));
    expect(all, isNot(contains('hello')));
  }
}

/// Remembers until when the engine wanted the processor awake.
class FakeWake implements EngineWake {
  final asked = <DateTime?>[];
  DateTime? get until => asked.lastOrNull;
  @override
  void hold(DateTime? until) => asked.add(until);

  /// The alarm that is set, and what it calls.
  DateTime? alarmAt;
  void Function()? _ring;

  /// The alarm goes off, and is used up.
  void ring() {
    alarmAt = null;
    _ring!();
  }

  @override
  void alarm(DateTime? at, void Function() ring) {
    alarmAt = at;
    _ring = ring;
  }
}

/// A phone with the app: its files, and the two isolates as objects.
class Phone {
  Phone(this.radio);

  final SimRadio radio;
  final dir = Directory.systemTemp.createTempSync('mcapp_direct');
  final secrets = MemoryDeviceSecretStore();

  /// The app's; the service reads the same file by its own.
  late SettingsLibrary library;
  final alerts = <(MessageAlert, bool)>[];

  /// Conversations whose notification was taken away.
  final quiet = <String>[];
  final _ports = EnginePort.pair();
  EnginePort get _uiPort => _ports.$1;
  EnginePort get servicePort => _ports.$2;
  final wake = FakeWake();
  int _epoch = 0;

  /// The clock of the phone may be moved.
  Duration ahead = Duration.zero;
  DateTime now() => DateTime.now().add(ahead);

  DeviceLink? service;
  EngineHost? _host;
  DeviceSession? _ui;
  MeshBackend get app => _ui!.mesh;
  DirectBackend get backend => _ui!.backend;

  /// Added to the service's clock.
  Duration serviceAhead = Duration.zero;

  /// Plays the MQTT brokers.
  MqttDial dial = (_) => throw StateError('no broker in this test');

  void startService({DeviceConfig? device, Duration? commandTimeout, SimTransport Function()? transport}) {
    final host = _host = EngineHost(servicePort, epoch: '${_epoch++}');
    service = DeviceLink(
      device: device ?? DeviceConfig(publicKey: radioKey, name: 'Sim', addresses: const [TcpAddress('x', 1)], connect: true),
      db: RadioDb.openHere(dir, device?.publicKey ?? radioKey),
      host: host,
      secrets: secrets,
      onStateChanged: () {},
      onAlert: (a, {required live}) async => alerts.add((a, live)),
      profiles: SettingsLibrary(dir).profilesFor,
      library: SettingsLibrary(dir).load,
      transport: (_, _) => transport?.call() ?? SimTransport(radio),
      commandTimeout: commandTimeout ?? const Duration(seconds: 5),
      clock: () => DateTime.now().add(serviceAhead),
      answerMargin: const Duration(milliseconds: 300),
      wake: wake,
      dial: dial,
    )..start();
  }

  /// Time passes; the service's minute event comes.
  void later(Duration d) {
    ahead += d;
    serviceAhead += d;
    service!.heartbeat();
  }

  Future<void> stopService() async {
    await service?.stop();
    await _host?.dispose();
    service = null;
  }

  Future<void> openApp() async {
    _ui = DeviceSession(DirectBackend(publicKey: radioKey, db: RadioDb.openHere(dir, radioKey), port: _uiPort, secrets: secrets, library: library = SettingsLibrary(dir), clock: now, onQuiet: quiet.add));
    await _ui!.start(serviceMode: service != null);
  }

  Future<void> closeApp() async {
    await _ui?.dispose();
    _ui = null;
  }

  Future<void> dispose() async {
    await closeApp();
    await stopService();
    dir.deleteSync(recursive: true);
  }

  /// The service has the radio; no app is needed.
  Future<void> serviceLive() => until(() => service!.engine.link == EngineLink.live);

  Future<void> live() => app.watchStatus().firstWhere((s) => s.link == LinkState.live && !s.syncing).timeout(const Duration(seconds: 5));

  /// Waits until the messages of [conv] fulfil [ok] on the screen.
  Future<List<ChatMessage>> messages(String conv, bool Function(List<ChatMessage> m) ok) =>
      app.watchMessages(conv).firstWhere(ok).timeout(const Duration(seconds: 5));

  Future<OutgoingMessage> outgoing(String conv, OutgoingState state) async =>
      (await app.watchOutgoing(conv).firstWhere((l) => l.any((o) => o.state == state)).timeout(const Duration(seconds: 5)))
          .firstWhere((o) => o.state == state);
}

SimRadio newRadio() => SimRadio(publicKey: radioKey, name: 'Marek')
  ..addChannel(0, '#test')
  ..addContact(RadioContact(publicKey: alice, name: 'Alice', type: 1, flags: 1, lastMod: 100, outPathLen: const PathLen(2, 1), path: 'a1b2'));

/// Waits for something no stream tells; a fixed delay fails on a busy machine.
Future<void> until(bool Function() ok) async {
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('did not happen in 5 s');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

Iterable<String> texts(List<ChatMessage> l) => l.map((m) => m.text);
