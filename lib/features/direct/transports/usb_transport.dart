import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mc_protocol/mc_protocol.dart';
import 'package:usb_serial/usb_serial.dart';

import '../device_config.dart';

/// A radio on the USB port (Android).
class UsbTransport extends RadioTransport {
  UsbTransport({this.vendorId, this.productId, this.log});

  /// Null: any device.
  final int? vendorId, productId;
  final RadioLog? log;

  UsbPort? _port;

  /// What was opened last, to find the same kind of radio again.
  UsbAddress? opened;
  StreamSubscription<Uint8List>? _in;
  StreamSubscription<UsbEvent>? _events;
  Timer? _retry;
  int _failures = 0;
  bool _stopped = true, _opening = false;

  /// The user said no: only they, or a new plug-in, make Android ask again.
  bool _refused = false;
  final _decoder = SerialDecoder();

  @override
  TransportKind get kind => TransportKind.usb;
  @override
  bool get isUp => _port != null;

  @override
  Future<void> start() async {
    _stopped = false;
    _events = UsbSerial.usbEventStream?.listen((e) {
      if (e.event == UsbEvent.ACTION_USB_ATTACHED) {
        _failures = 0;
        _refused = false;
        _schedule(1); // the device needs a moment
      } else if (e.event == UsbEvent.ACTION_USB_DETACHED) {
        unawaited(_checkStillThere());
      }
    });
    unawaited(_open());
  }

  /// Something was unplugged, maybe not the radio.
  Future<void> _checkStillThere() async {
    final all = await UsbSerial.listDevices();
    if (!all.any(_matches)) _lost('unplugged', retry: false);
  }

  bool _matches(UsbDevice d) =>
      (vendorId == null || d.vid == vendorId) && (productId == null || d.pid == productId);

  Future<void> _open() async {
    if (_stopped || _opening || _port != null) return;
    _opening = true;
    _retry?.cancel();
    try {
      final device = (await UsbSerial.listDevices()).where(_matches).firstOrNull;
      if (device == null) {
        onEvent?.call(const TransportStuck(LinkTrouble.usbMissing));
        return; // the attach event starts the next try
      }
      // Asks for the USB permission when it is missing and waits for the
      // answer, which can take minutes.
      final port = await device.create();
      if (port == null || !await port.open()) throw StateError('open failed');
      await port.setPortParameters(115200, UsbPort.DATABITS_8, UsbPort.STOPBITS_1, UsbPort.PARITY_NONE);
      // DTR first, then both: neither step resets an ESP32 through the usual
      // two-transistor circuit, and the nRF52 sends only with DTR on.
      await port.setDTR(true);
      await port.setRTS(true);
      if (_stopped) {
        await port.close();
        return;
      }
      _decoder.reset();
      _port = port;
      opened = UsbAddress(vendorId: device.vid, productId: device.pid);
      _in = port.inputStream!.listen((b) {
        for (final f in _decoder.add(b)) {
          if (!identical(_port, port)) return;
          onEvent?.call(TransportFrame(f));
        }
      }, onError: (Object _) => _lost('stream error'), onDone: () => _lost('stream end'));
      _failures = 0;
      onEvent?.call(const TransportUp());
    } on PlatformException catch (e) {
      final refused = (e.message ?? '').contains('permission');
      log?.call('usb_open_failed', {'refused': refused});
      // A refusal must not become a question every few seconds.
      _refused = refused;
      _stuck(refused ? LinkTrouble.usbRefused : LinkTrouble.inUse);
      if (!refused) _schedule(backoffSeconds(++_failures));
    } catch (e) {
      log?.call('usb_open_failed', {'err': e.runtimeType});
      _stuck(LinkTrouble.inUse);
      _schedule(backoffSeconds(++_failures));
    } finally {
      _opening = false;
    }
  }

  void _stuck(LinkTrouble t) {
    if (!_stopped) onEvent?.call(TransportStuck(t));
  }

  void _schedule(int seconds) {
    if (_stopped) return;
    _retry?.cancel();
    _retry = Timer(Duration(seconds: seconds), _open);
  }

  void _lost(String why, {bool retry = true}) {
    final p = _port;
    if (p == null) return;
    _port = null;
    unawaited(_in?.cancel());
    _in = null;
    unawaited(p.close().then((_) {}, onError: (_) {}));
    onEvent?.call(TransportDown('usb $why'));
    retry ? _schedule(2) : _stuck(LinkTrouble.usbMissing);
  }

  @override
  Future<void> send(Uint8List frame) async {
    final p = _port;
    if (p == null) throw StateError('usb down');
    await p.write(encodeSerial(frame));
  }

  @override
  Future<void> reset(String why) async => _lost('reset: $why');

  @override
  void kick(String why, {bool byUser = false}) {
    if (_stopped || (_refused && !byUser)) return;
    _refused = false;
    unawaited(_open());
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    _retry?.cancel();
    await _events?.cancel();
    await _in?.cancel();
    final p = _port;
    _port = null;
    await p?.close();
  }
}
