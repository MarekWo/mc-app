import 'dart:async';
import 'dart:typed_data';

import 'package:mc_protocol/mc_protocol.dart';
import 'package:universal_ble/universal_ble.dart';

import 'shown_name.dart';

/// The Nordic UART service every MeshCore BLE build offers.
const meshcoreBleService = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
const _toRadio = '6e400002-b5a3-f393-e0a9-e50e24dcca9e';
const _fromRadio = '6e400003-b5a3-f393-e0a9-e50e24dcca9e';

const _noPairing = {
  UniversalBleErrorCode.insufficientAuthentication,
  UniversalBleErrorCode.insufficientEncryption,
  UniversalBleErrorCode.insufficientAuthorization,
  UniversalBleErrorCode.authenticationFailure,
  UniversalBleErrorCode.notPaired,
};

/// A radio over Bluetooth.
///
/// The connection is made with autoConnect: Android itself brings a lost link
/// back, with no scan and no timer of ours, which would not run while the
/// phone sleeps (measured in D0).
class BleTransport extends RadioTransport implements ShowsName {
  BleTransport({required this.deviceId, this.log, this.connectTimeout = const Duration(seconds: 60)});

  final String deviceId;
  final RadioLog? log;

  /// After it the radio counts as not found; the attempt goes on.
  final Duration connectTimeout;

  final _subs = <StreamSubscription<dynamic>>[];
  Timer? _retry;
  int _failures = 0;

  /// Grows with every change of the link: a setup that finishes late sees
  /// that it is not the current one.
  int _gen = 0;

  /// The radio lets us read, so it is paired; unlike [_up] true until the link
  /// is really gone.
  bool _linked = false;
  bool _stopped = true, _up = false, _connected = false, _connecting = false;
  bool _writeWithResponse = true;
  AvailabilityState? _adapter;

  /// The pairing failed. Every further try would ask for the PIN, so only the
  /// user starts the next one.
  bool _halted = false;

  /// The user asked for a try even though another app has the radio.
  bool _anyway = false;
  int _seenInUse = 0, _notAllowed = 0;
  bool _allowed = true;
  LinkTrouble? _trouble;

  /// A disconnect is under way: a try now would be torn down with it.
  bool _closing = false, _tryAfterClose = false;

  /// Waiting for a name ([watchName]): no link meanwhile, as a connected radio
  /// shows none, and one that forgot the pairing would have Android ask for the PIN.
  Completer<bool>? _watch;

  /// Says "not found" when a lost link stays away.
  Timer? _away;

  /// Not paired when the link was asked for; done when Android reports the end
  /// of the pairing. The link works before that, but Android still reads what
  /// the radio offers; closing the link then makes it throw the pairing away
  /// (seen on Android 16, D2).
  Completer<void>? _pairing;
  StreamSubscription<bool>? _pairingSub;
  static const settleTime = Duration(seconds: 7);

  /// Ends a search that [_seen] waits for.
  Completer<bool>? _search;
  static const searchTime = Duration(seconds: 30);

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
    _stopped = _halted = false;
    // Started again while [stop] is still closing: it goes on from there.
    _tryAfterClose = _closing;
    _subs
      ..add(UniversalBle.connectionChangeStream(deviceId).listen(_onConnection))
      ..add(UniversalBle.characteristicValueStream(deviceId, _fromRadio).listen((v) {
        if (!_stopped) _guard.add(v);
      }))
      ..add(UniversalBle.availabilityStream.listen(_onAdapter));
    // Kept until the link is closed, see [_pairing].
    unawaited(_pairingSub?.cancel());
    _pairingSub = UniversalBle.pairingStateStream(deviceId).listen((paired) {
      _pairingEnded();
      if (!paired && !_stopped) unawaited(_pairingFailed());
    });
    unawaited(_connect());
  }

  Future<void> _connect() async {
    if (_stopped || _halted || _closing || _connecting || _connected || _watch != null) return;
    _connecting = true;
    _retry?.cancel();
    try {
      if (await _blocked()) return;
      if (_stopped || _halted) return;
      if (!await _seen()) {
        // Bluetooth went off meanwhile: that is said, and [_onAdapter] goes on.
        if (_stopped || _halted || _connected || _adapter == AvailabilityState.poweredOff) return;
        _stuck(_allowed ? LinkTrouble.notFound : LinkTrouble.noPermission);
        // Tried all the same: up to Android 11 a search finds nothing without
        // the location, and many radios are reached by the address alone.
      }
      if (_stopped || _halted || _connected) return;
      // After this timeout the attempt goes on inside Android.
      await UniversalBle.connect(deviceId, autoConnect: true, timeout: connectTimeout);
    } on TimeoutException {
      log?.call('ble_waiting');
      if (_connected || _stopped) return;
      _stuck(LinkTrouble.notFound);
      if (_pairing != null) {
        // Unpaired: Android may be waiting for the wrong kind of address, see
        // [_seen]. So this attempt ends, and the next one searches again.
        await _disconnect();
        _tryAfterClose = false;
        _schedule();
      }
    } catch (e) {
      if (_stopped || _connected) return;
      log?.call('ble_connect_failed', {'err': e.runtimeType});
      if (!_allowed) _stuck(LinkTrouble.noPermission);
      _schedule();
    } finally {
      _connecting = false;
    }
  }

  void _stuck(LinkTrouble t) {
    _trouble = t;
    if (!_stopped) onEvent?.call(TransportStuck(t));
  }

  /// Whether a try makes no sense now; says why. The check itself failing
  /// blocks nothing.
  Future<bool> _blocked() async {
    try {
      // Only a hint: up to Android 11 it also asks for the location, which a
      // connection does not need.
      _allowed = await UniversalBle.hasPermissions();
      if (await UniversalBle.getBluetoothAvailabilityState() == AvailabilityState.poweredOff) {
        // [_onAdapter] goes on; it may be told of nothing but the "on".
        _adapter = AvailabilityState.poweredOff;
        _stuck(LinkTrouble.bluetoothOff);
        return true;
      }
      // A second app on the same phone would share the link, and each would
      // take messages away from the other. Our own link of a moment ago is
      // listed too, for a few seconds.
      final id = UniversalBle.canonicalDeviceId(deviceId);
      if (!_anyway && (await UniversalBle.getSystemDevices()).any((d) => UniversalBle.canonicalDeviceId(d.deviceId) == id)) {
        if (++_seenInUse >= 3) _stuck(LinkTrouble.inUse);
        _schedule();
        return true;
      }
    } catch (e) {
      log?.call('ble_check_failed', {'err': e.runtimeType});
    }
    _seenInUse = 0;
    return false;
  }

  /// Whether Android can find the radio by its address alone.
  ///
  /// It needs the kind of the address too, and takes an unknown one for
  /// "public"; the address of an nRF52 is "random", so a link would never come.
  /// A pairing keeps the kind; without one, seeing the radio once tells it.
  Future<bool> _seen() async {
    StreamSubscription<BleDevice>? sub;
    try {
      if (await UniversalBle.isPaired(deviceId) ?? true) return true;
      _pairing = Completer<void>();
      final search = _search = Completer<bool>();
      if (_stopped) return false;
      final id = UniversalBle.canonicalDeviceId(deviceId);
      sub = UniversalBle.scanStream.listen((d) {
        if (UniversalBle.canonicalDeviceId(d.deviceId) == id && !search.isCompleted) search.complete(true);
      });
      await UniversalBle.startScan(scanFilter: ScanFilter(withServices: [meshcoreBleService]));
      return await search.future.timeout(searchTime, onTimeout: () => false);
    } catch (e) {
      log?.call('ble_search_failed', {'err': e.runtimeType});
      return true; // no worse than not having looked
    } finally {
      _search = null;
      if (sub != null) {
        unawaited(sub.cancel());
        try {
          await UniversalBle.stopScan();
        } catch (_) {
          // it may not have started
        }
      }
    }
  }

  void _pairingEnded() {
    if (_pairing case final p? when !p.isCompleted) p.complete();
  }

  void _endSearch() {
    if (_search case final s? when !s.isCompleted) s.complete(false);
  }

  Future<void> _pairingFailed() async {
    _halted = true;
    _retry?.cancel();
    log?.call('ble_pairing_failed');
    _setDown('pairing');
    // Android would connect again by itself, and ask again.
    await _disconnect();
    if (_halted) _stuck(LinkTrouble.pairing);
    _afterClose();
  }

  /// One at a time: a second one would end the link made after the first.
  Future<void>? _disconnecting;
  Future<void> _disconnect() => _disconnecting ??= _doDisconnect().whenComplete(() => _disconnecting = null);

  Future<void> _doDisconnect() async {
    _closing = true;
    _away?.cancel();
    if (_pairing case final p? when _linked) {
      await p.future.timeout(settleTime, onTimeout: () => log?.call('ble_pairing_open'));
    }
    _pairing = null;
    _linked = false;
    try {
      await UniversalBle.disconnect(deviceId, timeout: const Duration(seconds: 5));
    } catch (_) {
      // it may be gone already
    }
    _closing = _connected = false;
  }

  /// The user asked for a try while the old link was being closed.
  bool _afterClose() {
    if (!_tryAfterClose) return false;
    _tryAfterClose = false;
    unawaited(_connect());
    return true;
  }

  @override
  void kick(String why, {bool byUser = false}) {
    if (_stopped || _connected || !byUser) return;
    _halted = false;
    if (_trouble == LinkTrouble.inUse) _anyway = true;
    _failures = 0;
    _tryAfterClose = _closing;
    unawaited(_connect());
  }

  void _schedule() {
    if (_stopped || _halted) return;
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
    if (_stopped || _halted || _closing || _watch != null) return;
    if (!c.isConnected) {
      _linked = false;
      _setDown('ble ${c.errorCode?.name ?? 'closed'}');
      // Android goes on by itself (autoConnect); this only tells the user.
      _away?.cancel();
      _away = Timer(connectTimeout, () {
        if (!_connected && !_halted && _adapter != AvailabilityState.poweredOff) _stuck(LinkTrouble.notFound);
      });
      return;
    }
    if (_connected) return;
    _away?.cancel();
    _endSearch();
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
      _linked = true;
      if (gen != _gen || _stopped) return;
      _failures = _notAllowed = 0;
      _anyway = false;
      _trouble = null;
      _up = true;
      log?.call('ble_ready', {'mtu': mtu});
      onEvent?.call(const TransportUp());
    } catch (e) {
      log?.call('ble_setup_failed', {'err': e.runtimeType});
      // Paired as far as the phone knows, but the radio does not think so
      // (it was set up anew): the pairing must be removed by hand.
      if (e is UniversalBleException && _noPairing.contains(e.code) && ++_notAllowed >= 3) _stuck(LinkTrouble.pairing);
      if (gen == _gen && !_stopped) await _startOver('setup');
    }
  }

  void _onAdapter(AvailabilityState s) {
    final before = _adapter;
    if (s == before) return;
    _adapter = s;
    if (_stopped || before == null) return;
    _away?.cancel();
    if (s == AvailabilityState.poweredOff) {
      _endSearch();
      _setDown('bluetooth off');
      _stuck(LinkTrouble.bluetoothOff);
    } else if (s == AvailabilityState.poweredOn && !_connected) {
      if (_halted) return _stuck(LinkTrouble.pairing);
      // The old GATT client died with the adapter (D0).
      unawaited(_startOver('bluetooth on'));
    }
  }

  Future<void> _startOver(String why) async {
    _setDown(why);
    await _disconnect();
    if (!_afterClose()) _schedule();
  }

  @override
  Future<void> send(Uint8List frame) => UniversalBle.write(deviceId, meshcoreBleService, _toRadio, frame,
      withoutResponse: !_writeWithResponse, timeout: const Duration(seconds: 30));

  @override
  Future<bool> watchName(String why, bool Function(String name) proves,
      {required Duration limit, Duration settle = const Duration(seconds: 5)}) async {
    if (_stopped || _watch != null) return false;
    final watch = _watch = Completer<bool>();
    void end(bool proven) {
      if (!watch.isCompleted) watch.complete(proven);
    }

    _retry?.cancel();
    _setDown('watch: $why');
    StreamSubscription<BleDevice>? sub;
    Timer? settled;
    final late_ = Timer(limit, () => end(false));
    var proven = false;
    try {
      await _disconnect();
      if (!watch.isCompleted) {
        final id = UniversalBle.canonicalDeviceId(deviceId);
        sub = UniversalBle.scanStream.listen((d) {
          if (UniversalBle.canonicalDeviceId(d.deviceId) != id) return;
          if (proves(d.name ?? '')) return end(true);
          settled ??= Timer(settle, () => end(false));
        });
        await UniversalBle.startScan(scanFilter: ScanFilter(withServices: [meshcoreBleService]));
      }
      proven = await watch.future;
    } catch (e) {
      log?.call('ble_watch_failed', {'err': e.runtimeType});
    } finally {
      late_.cancel();
      settled?.cancel();
      if (sub != null) {
        unawaited(sub.cancel());
        try {
          await UniversalBle.stopScan();
        } catch (_) {
          // it may not have started
        }
      }
      _watch = null;
    }
    log?.call('ble_name_watched', {'proven': proven});
    if (!proven) unawaited(_connect());
    return proven;
  }

  @override
  Future<void> reset(String why) => _startOver('reset: $why');

  @override
  Future<void> stop() async {
    _stopped = _closing = true;
    _tryAfterClose = false;
    _gen++;
    _retry?.cancel();
    _away?.cancel();
    _endSearch();
    if (_watch case final w? when !w.isCompleted) w.complete(false);
    _guard.flush();
    _up = _connected = false;
    for (final s in _subs) {
      unawaited(s.cancel()); // nothing comes from now on
    }
    _subs.clear();
    final pairings = _pairingSub;
    await _disconnect();
    if (identical(pairings, _pairingSub)) {
      _pairingSub = null;
      unawaited(pairings?.cancel());
    }
    _afterClose();
  }
}
