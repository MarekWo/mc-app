import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_ble/universal_ble.dart';

import '../../core/log.dart';
import '../notifications/service_bridge.dart';
import '../notifications/service_control.dart';
import '../notifications/service_handler.dart' show ServiceMsg;
import 'device_config.dart';
import 'radio_probe.dart';
import 'transports/ble_transport.dart' show meshcoreBleService;

/// A radio seen while searching over Bluetooth.
typedef FoundRadio = ({String id, String name, int? rssi});

/// What the screens for radios need from the phone. An interface, so that
/// tests can play the phone.
abstract interface class RadioPhone {
  Future<bool> bluetoothOn();

  /// Android's own question; false when the user says no.
  Future<bool> turnBluetoothOn();
  Future<bool> bluetoothAllowed();

  /// Android's own question; false when the user says no.
  Future<bool> askBluetooth();

  /// MeshCore radios nearby, for as long as someone listens.
  Stream<FoundRadio> search();

  /// See [probeRadio].
  Future<DeviceConfig> probe(RadioAddress address, {Future<void>? cancel});

  /// Done when no [probe] holds a link any more.
  Future<void> probesDone();

  /// The permanent notice of the background service.
  Future<bool> askNotifications();
  Future<bool> batteryExempt();

  /// Done when the background service has closed the link and the database of
  /// radio [id], which was switched off before. False: it did not in time.
  Future<bool> released(String id);

  /// Radio [id], waiting for something, tries now.
  void reconnectNow(String id);
}

final radioPhoneProvider = Provider<RadioPhone>((ref) => const AndroidRadioPhone());

class AndroidRadioPhone implements RadioPhone {
  const AndroidRadioPhone();

  @override
  Future<bool> bluetoothOn() async =>
      await UniversalBle.getBluetoothAvailabilityState() == AvailabilityState.poweredOn;

  @override
  Future<bool> turnBluetoothOn() async {
    try {
      return await UniversalBle.enableBluetooth(timeout: const Duration(minutes: 1));
    } catch (e) {
      Log('ble-ui').i('enable_failed', {'err': e.runtimeType});
      return false;
    }
  }

  @override
  Future<bool> bluetoothAllowed() => UniversalBle.hasPermissions();

  @override
  Future<bool> askBluetooth() async {
    try {
      await UniversalBle.requestPermissions();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<FoundRadio> search() {
    late final StreamController<FoundRadio> out;
    StreamSubscription<BleDevice>? sub;
    out = StreamController(
      onListen: () async {
        sub = UniversalBle.scanStream.listen((d) => out.add((id: d.deviceId, name: d.name ?? '', rssi: d.rssi)));
        try {
          await UniversalBle.startScan(scanFilter: ScanFilter(withServices: [meshcoreBleService]));
        } catch (e, st) {
          if (!out.isClosed) out.addError(e, st);
        }
      },
      onCancel: () async {
        await sub?.cancel();
        try {
          await UniversalBle.stopScan();
        } catch (_) {
          // it may not have started
        }
      },
    );
    return out.stream;
  }

  @override
  Future<DeviceConfig> probe(RadioAddress address, {Future<void>? cancel}) {
    final p = probeRadio(address, cancel: cancel);
    _probe = p.then<void>((_) {}, onError: (_) {});
    return p;
  }

  static Future<void> _probe = Future.value();
  @override
  Future<void> probesDone() => _probe;

  @override
  Future<bool> askNotifications() => ServiceControl.ensureNotificationPermission();
  @override
  Future<bool> batteryExempt() => ServiceControl.isBatteryExempt;

  @override
  Future<bool> released(String id) async {
    final bridge = ServiceBridge.instance;
    final done = Completer<void>();
    final sub = bridge.released.listen((r) {
      if (r == id && !done.isCompleted) done.complete();
    });
    try {
      // More than an engine may take to stop (13 s) and its database to close.
      for (var i = 0; i < 20; i++) {
        final running = await ServiceControl.isRunning;
        // No service, and none that was just closing it.
        if (!running && !bridge.heldRadios.contains(id)) return true;
        if (running) FlutterForegroundTask.sendDataToTask({ServiceMsg.release: id});
        try {
          await done.future.timeout(const Duration(seconds: 1));
          return true;
        } on TimeoutException {
          // asked again: the service may just have been starting
        }
      }
      // A service that the system killed says nothing; it holds nothing either.
      final running = await ServiceControl.isRunning;
      Log('radio-ui').i('not_released', {'running': running});
      if (!running) bridge.heldRadios.remove(id);
      return !running;
    } finally {
      await sub.cancel();
    }
  }

  @override
  void reconnectNow(String id) => FlutterForegroundTask.sendDataToTask({ServiceMsg.reconnect: id});
}

/// The links of the background service by session id, as it reports them (see
/// `ServiceLink.stateName`).
final serviceLinksProvider = StreamProvider<Map<String, String>>((ref) => Stream.multi((c) {
      final bridge = ServiceBridge.instance;
      final sub = bridge.links.listen(c.add);
      c.onCancel = sub.cancel;
      c.add(bridge.lastLinks);
      bridge.queryLinks();
    }));
