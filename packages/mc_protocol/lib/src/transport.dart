import 'dart:typed_data';

typedef RadioLog = void Function(String event, [Map<String, Object?> facts]);

enum TransportKind { ble, usb, tcp }

/// Why there is no link, as far as the phone can tell. The transport goes on
/// trying unless the case says otherwise.
enum LinkTrouble {
  bluetoothOff,

  /// The app may not use Bluetooth.
  noPermission,

  /// Nobody answers over Bluetooth: out of range, switched off, or linked to
  /// another phone (a linked radio is invisible to others).
  notFound,

  /// Something else uses the radio: another app of this phone, or a client
  /// that keeps taking the Wi-Fi link over.
  inUse,

  /// No pairing: a wrong PIN, a refusal, or a pairing one side has forgotten.
  /// Only a kick by the user tries again, as each try would ask for the PIN.
  pairing,

  /// No radio on the USB port.
  usbMissing,

  /// The user did not allow the USB device.
  usbRefused,

  /// Nothing answers at the network address.
  unreachable,
}

sealed class TransportEvent {
  const TransportEvent();
}

/// The link is ready for commands.
class TransportUp extends TransportEvent {
  const TransportUp();
}

class TransportDown extends TransportEvent {
  const TransportDown(this.reason);
  final String reason;
}

/// Why the link does not come up. Over with the next [TransportUp].
class TransportStuck extends TransportEvent {
  const TransportStuck(this.trouble);
  final LinkTrouble trouble;
}

class TransportFrame extends TransportEvent {
  const TransportFrame(this.bytes, {this.cut = false});
  final Uint8List bytes;

  /// The end is missing and could not be read back (ESP32 over BLE).
  final bool cut;
}

/// One way to one radio. From [start] to [stop] it keeps trying to have a
/// link, and reports each change in order through [onEvent].
abstract class RadioTransport {
  void Function(TransportEvent event)? onEvent;

  TransportKind get kind;
  bool get isUp;

  Future<void> start();
  Future<void> stop();

  /// Hands one frame to the link. It may fail or hang with the link: the
  /// caller has its own timeout.
  Future<void> send(Uint8List frame);

  /// No answers although the link claims to be up: drop it and start over.
  Future<void> reset(String why);

  /// Something changed (network back, cable plugged in): try now. [byUser]:
  /// also where only the user may decide to go on (see [LinkTrouble]).
  void kick(String why, {bool byUser = false}) {}
}

/// Seconds to wait before the n-th try in a row (from 1).
int backoffSeconds(int n) => const [1, 2, 5, 10, 30, 60][(n - 1).clamp(0, 5)];
