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

  /// The permanent notice of the background service.
  Future<bool> askNotifications();
  Future<bool> batteryExempt();

  /// Done when the background service has let go of radio [id].
  Future<void> released(String id);

  /// A connection that waits for something tries now.
  void reconnectNow();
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
  Future<DeviceConfig> probe(RadioAddress address, {Future<void>? cancel}) => probeRadio(address, cancel: cancel);

  @override
  Future<bool> askNotifications() => ServiceControl.ensureNotificationPermission();
  @override
  Future<bool> batteryExempt() => ServiceControl.isBatteryExempt;

  @override
  Future<void> released(String id) async {
    var gone = false;
    // Only a report sent from now on counts: the last one may be older than
    // the change.
    final sub = ServiceBridge.instance.links.listen((l) => gone = !l.containsKey(id));
    try {
      for (var i = 0; i < 40 && !gone; i++) {
        ServiceBridge.instance.queryLinks();
        await Future<void>.delayed(const Duration(milliseconds: 250));
        if (!await ServiceControl.isRunning) break;
      }
      // The service names a link no more a moment before it is closed.
      await Future<void>.delayed(const Duration(milliseconds: 500));
    } finally {
      await sub.cancel();
    }
  }

  @override
  void reconnectNow() => FlutterForegroundTask.sendDataToTask(ServiceMsg.reconnect);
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
