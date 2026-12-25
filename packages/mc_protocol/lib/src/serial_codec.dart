// Framing on USB and TCP: a marker, the length (little endian, 2 bytes) and
// the frame. BLE sends the frame alone, one per write or notification.
import 'dart:typed_data';

import 'codes.dart';

const appToRadio = 0x3C; // '<'
const radioToApp = 0x3E; // '>'

Uint8List encodeSerial(Uint8List frame, {int marker = appToRadio}) {
  if (frame.isEmpty || frame.length > maxFrameSize) throw ArgumentError('frame length ${frame.length}');
  return Uint8List.fromList([marker, frame.length & 0xFF, frame.length >> 8, ...frame]);
}

/// Cuts a byte stream into frames, whatever pieces it comes in. Text the
/// radio prints on the same port is skipped.
class SerialDecoder {
  SerialDecoder({this.marker = radioToApp});

  final int marker;
  final _buf = <int>[];

  /// Bytes outside any frame.
  int skipped = 0;

  void reset() => _buf.clear();

  List<Uint8List> add(List<int> data) {
    _buf.addAll(data);
    final out = <Uint8List>[];
    var i = 0;
    while (true) {
      while (i < _buf.length && _buf[i] != marker) {
        i++;
        skipped++;
      }
      if (_buf.length - i < 3) break;
      final len = _buf[i + 1] | (_buf[i + 2] << 8);
      if (len == 0 || len > maxFrameSize) {
        i++; // not a header: look for the next marker
        skipped++;
        continue;
      }
      if (_buf.length - i < 3 + len) break;
      out.add(Uint8List.fromList(_buf.sublist(i + 3, i + 3 + len)));
      i += 3 + len;
    }
    _buf.removeRange(0, i);
    return out;
  }
}
