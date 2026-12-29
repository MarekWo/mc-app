import 'dart:async';

import '../../core/log.dart';
import '../notifications/service_link.dart';
import 'db/radio_db.dart';
import 'device_config.dart';
import 'device_secrets.dart';
import 'engine/engine_port.dart';
import 'engine/engine_wake.dart';
import 'engine/radio_engine.dart';
import 'observer/mqtt.dart';
import 'settings_library.dart' show LibraryData;
import 'transports/transport_factory.dart';

/// The service's link to one radio: its engine and its database.
class DeviceLink implements ServiceLink {
  DeviceLink({
    required DeviceConfig device,
    required this.db,
    required this.host,
    required DeviceSecretStore secrets,
    required this.onStateChanged,
    required AlertFn onAlert,
    ProfilesFn? profiles,
    Future<LibraryData> Function()? library,
    TransportFactory transport = openTransport,
    Duration answerMargin = const Duration(seconds: 3),
    Duration commandTimeout = const Duration(seconds: 5),
    DateTime Function()? clock,
    EngineWake? wake,
    MqttDial dial = openMqttPipe,
  }) : id = device.id {
    engine = RadioEngine(
      publicKey: device.publicKey,
      db: db,
      secrets: secrets,
      answerMargin: answerMargin,
      commandTimeout: commandTimeout,
      clock: clock,
      wake: wake,
      dial: dial,
      transport: transport(device.addresses.first, Log('link').i),
      onLink: (l) {
        host.linkChanged(id, l, engine.trouble);
        onStateChanged();
      },
      onChanged: (t) => host.changed(id, t),
      onAlert: onAlert,
      onPacket: (p) => host.packet(id, p),
      profiles: profiles,
      library: library,
    );
  }

  @override
  final String id;
  final RadioDb db;
  final EngineHost host;
  final void Function() onStateChanged;
  late final RadioEngine engine;

  @override
  String get stateName => engine.trouble?.name ?? engine.link.name;
  @override
  bool get isLive => engine.link == EngineLink.live || engine.link == EngineLink.syncing;

  @override
  void start() {
    host.add(engine);
    unawaited(engine.start().catchError((Object e) => Log('link').i('radio_start_failed', {'err': e.runtimeType})));
  }

  @override
  Future<void> stop() async {
    host.remove(id);
    try {
      // A fresh Bluetooth pairing may take 7 s to settle, the closing 5 s more.
      await engine.stop().timeout(const Duration(seconds: 13));
    } catch (e) {
      Log('link').i('radio_stop_failed', {'err': e.runtimeType});
    }
    await db.close();
  }

  @override
  void setNetworkAvailable(bool up) {
    if (!up) return;
    engine.kick('network');
    engine.observer.networkUp();
  }

  /// Whether the phone's network is Wi-Fi (or a cable).
  void setOnWifi(bool on) => engine.observer.networkIs(wifi: on);

  @override
  void reconnectNow() => engine.kick('user', byUser: true);
  @override
  void heartbeat() => engine.heartbeat();
}
