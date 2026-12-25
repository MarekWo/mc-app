import 'dart:async';
import 'dart:typed_data';

import 'codes.dart';
import 'hex.dart';

/// Repairs notifications cut by a small BLE MTU.
///
/// The ESP32 firmware agrees on an MTU of 176, which carries 173 bytes, but
/// makes frames of up to 176. The characteristic still holds the whole value
/// until the next frame replaces it (measured in D0: 34 of 35 were read back).
/// So a notification that fills the MTU is read again and used only if its
/// beginning is the same. Frames that come meanwhile wait, to keep the order.
class CutFrameGuard {
  CutFrameGuard({required this.readBack, required this.deliver, this.timeout = const Duration(seconds: 3)});

  /// Reads the characteristic the notifications come from.
  final Future<Uint8List> Function() readBack;
  final void Function(Uint8List frame, {required bool cut}) deliver;
  final Duration timeout;

  /// Bytes one notification carries (MTU - 3).
  int limit = 20;

  final _waiting = <Uint8List>[];
  bool _busy = false;
  int _gen = 0;

  /// The link was lost: nothing can be read back any more, so what waited is
  /// delivered as it is (a message in it has left the radio's queue).
  void flush() {
    _gen++;
    _busy = false;
    final rest = List.of(_waiting);
    _waiting.clear();
    for (final f in rest) {
      deliver(f, cut: _mayBeCut(f));
    }
  }

  bool _mayBeCut(Uint8List f) => f.length == limit && limit < maxFrameSize;

  void add(Uint8List frame) {
    _waiting.add(frame);
    if (!_busy) unawaited(_run());
  }

  Future<void> _run() async {
    _busy = true;
    final gen = _gen;
    while (_waiting.isNotEmpty) {
      final f = _waiting.first;
      Uint8List? whole;
      if (_mayBeCut(f)) {
        try {
          final r = await readBack().timeout(timeout);
          if (r.length >= f.length && bytesEqual(r.sublist(0, f.length), f)) whole = r;
        } catch (_) {
          // no read-back: the frame stays marked as cut
        }
        if (gen != _gen) return; // flushed meanwhile
      }
      _waiting.removeAt(0);
      deliver(whole ?? f, cut: _mayBeCut(f) && whole == null);
    }
    _busy = false;
  }
}
