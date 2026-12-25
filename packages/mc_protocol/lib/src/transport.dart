import 'dart:typed_data';

typedef RadioLog = void Function(String event, [Map<String, Object?> facts]);

enum TransportKind { ble, usb, tcp }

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

  /// Something changed (network back, cable plugged in): try now.
  void kick(String why) {}
}

/// Seconds to wait before the n-th try in a row (from 1).
int backoffSeconds(int n) => const [1, 2, 5, 10, 30, 60][(n - 1).clamp(0, 5)];
