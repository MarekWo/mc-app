import 'dart:async';
import 'dart:typed_data';

import 'package:mc_protocol/mc_protocol.dart';
import 'package:universal_ble/universal_ble.dart';

/// The Nordic UART service every MeshCore BLE build offers.
const meshcoreBleService = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
const _toRadio = '6e400002-b5a3-f393-e0a9-e50e24dcca9e';
const _fromRadio = '6e400003-b5a3-f393-e0a9-e50e24dcca9e';

/// A radio over Bluetooth.
///
/// The connection is made with autoConnect: Android itself brings a lost link
/// back, with no scan and no timer of ours, which would not run while the
/// phone sleeps (measured in D0).
class BleTransport extends RadioTransport {
  BleTransport({required this.deviceId, this.log});

  final String deviceId;
  final RadioLog? log;

  final _subs = <StreamSubscription<dynamic>>[];
  Timer? _retry;
  int _failures = 0;

  /// Grows with every change of the link: a setup that finishes late sees
  /// that it is not the current one.
  int _gen = 0;
  bool _stopped = true, _up = false, _connected = false, _connecting = false;
  bool _writeWithResponse = true;
  AvailabilityState? _adapter;

  late final _guard = CutFrameGuard(
    readBack: () => UniversalBle.read(deviceId, meshcoreBleService, _fromRadio),
    deliver: (f, {required cut}) {
      if (cut) log?.call('ble_cut_frame', {'len': f.length});
      onEvent?.call(TransportFrame(f, cut: cut));
    },
  );

  @override
  TransportKind get kind => TransportKind.ble;
  @override
  bool get isUp => _up;

  @override
  Future<void> start() async {
    _stopped = false;
    _subs
      ..add(UniversalBle.connectionChangeStream(deviceId).listen(_onConnection))
      ..add(UniversalBle.characteristicValueStream(deviceId, _fromRadio).listen((v) {
        if (!_stopped) _guard.add(v);
      }))
      ..add(UniversalBle.availabilityStream.listen(_onAdapter));
    unawaited(_connect());
  }

  Future<void> _connect() async {
    if (_stopped || _connecting || _connected) return;
    _connecting = true;
    _retry?.cancel();
    try {
      // After this timeout the attempt goes on inside Android.
      await UniversalBle.connect(deviceId, autoConnect: true, timeout: const Duration(seconds: 60));
    } on TimeoutException {
      log?.call('ble_waiting');
    } catch (e) {
      if (_stopped || _connected) return;
      log?.call('ble_connect_failed', {'err': e.runtimeType});
      _schedule();
    } finally {
      _connecting = false;
    }
  }

  void _schedule() {
    if (_stopped) return;
    _retry?.cancel();
    _retry = Timer(Duration(seconds: backoffSeconds(++_failures)), _connect);
  }

  void _setDown(String why) {
    _gen++;
    _connected = false;
    if (!_up) return;
    _up = false;
    _guard.flush();
    onEvent?.call(TransportDown(why));
  }

  void _onConnection(BleConnectionChange c) {
    if (_stopped) return;
    if (!c.isConnected) return _setDown('ble ${c.errorCode?.name ?? 'closed'}');
    if (_connected) return;
    _connected = true;
    unawaited(_setUp(++_gen));
  }

  Future<void> _setUp(int gen) async {
    try {
      // Up to 9 s at a weak signal (D0): no short timeouts here.
      final mtu = await UniversalBle.requestMtu(deviceId, 247, timeout: const Duration(seconds: 20));
      final services = await UniversalBle.discoverServices(deviceId, timeout: const Duration(seconds: 20));
      final uart = services.firstWhere((s) => s.uuid == meshcoreBleService);
      _writeWithResponse = uart.characteristics
          .firstWhere((c) => c.uuid == _toRadio)
          .properties
          .contains(CharacteristicProperty.write);
      _guard.limit = mtu - 3;
      // The first time Android asks for the radio's PIN here.
      await UniversalBle.subscribeNotifications(deviceId, meshcoreBleService, _fromRadio,
          timeout: const Duration(seconds: 45));
      if (gen != _gen || _stopped) return;
      _failures = 0;
      _up = true;
      log?.call('ble_ready', {'mtu': mtu});
      onEvent?.call(const TransportUp());
    } catch (e) {
      log?.call('ble_setup_failed', {'err': e.runtimeType});
      if (gen == _gen && !_stopped) await _startOver('setup');
    }
  }

  void _onAdapter(AvailabilityState s) {
    final before = _adapter;
    if (s == before) return;
    _adapter = s;
    if (_stopped || before == null) return;
    if (s == AvailabilityState.poweredOff) {
      _setDown('bluetooth off');
    } else if (s == AvailabilityState.poweredOn && !_connected) {
      // The old GATT client died with the adapter (D0).
      unawaited(_startOver('bluetooth on'));
    }
  }

  Future<void> _startOver(String why) async {
    _setDown(why);
    try {
      await UniversalBle.disconnect(deviceId, timeout: const Duration(seconds: 5));
    } catch (_) {
      // it may be gone already
    }
    _connected = false;
    _schedule();
  }

  @override
  Future<void> send(Uint8List frame) => UniversalBle.write(deviceId, meshcoreBleService, _toRadio, frame,
      withoutResponse: !_writeWithResponse, timeout: const Duration(seconds: 30));

  @override
  Future<void> reset(String why) => _startOver('reset: $why');

  @override
  Future<void> stop() async {
    _stopped = true;
    _gen++;
    _retry?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    _guard.flush();
    _up = false;
    _connected = false;
    try {
      await UniversalBle.disconnect(deviceId, timeout: const Duration(seconds: 5));
    } catch (_) {
      // it may be gone already
    }
  }
}
