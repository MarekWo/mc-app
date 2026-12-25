// Cayenne LPP, the format of telemetry (the firmware's LPPDataHelpers.h).
import 'dart:typed_data';

/// One value of a telemetry answer.
class LppItem {
  const LppItem(this.channel, this.type, this.value);
  final int channel;

  /// The name mc-webui uses: temperature, voltage, gps, ...
  final String type;

  /// A number, a list (axes, colours), or latitude, longitude and altitude.
  final Object value;
}

/// type: name, bytes per number, numbers, divisor, signed.
const _types = <int, (String, int, int, int, bool)>{
  0: ('digital input', 1, 1, 1, false),
  1: ('digital output', 1, 1, 1, false),
  2: ('analog input', 2, 1, 100, true),
  3: ('analog output', 2, 1, 100, true),
  100: ('generic sensor', 4, 1, 1, false),
  101: ('illuminance', 2, 1, 1, false),
  102: ('presence', 1, 1, 1, false),
  103: ('temperature', 2, 1, 10, true),
  104: ('humidity', 1, 1, 2, false),
  113: ('accelerometer', 2, 3, 1000, true),
  115: ('barometer', 2, 1, 10, false),
  116: ('voltage', 2, 1, 100, false),
  // Signed, as the firmware reads it: a battery is charged or drained.
  117: ('current', 2, 1, 1000, true),
  118: ('frequency', 4, 1, 1, false),
  120: ('percentage', 1, 1, 1, false),
  121: ('altitude', 2, 1, 1, true),
  122: ('load', 3, 1, 1000, true),
  125: ('concentration', 2, 1, 1, false),
  128: ('power', 2, 1, 1, false),
  130: ('distance', 4, 1, 1000, false),
  131: ('energy', 4, 1, 1000, false),
  132: ('direction', 2, 1, 1, false),
  133: ('time', 4, 1, 1, false),
  134: ('gyrometer', 2, 3, 100, true),
  135: ('colour', 1, 3, 1, false),
  142: ('switch', 1, 1, 1, false),
};

const _gps = 136;

/// Reads up to the end, channel 0 (padding) or the first type not known, whose
/// length nobody can tell. Never throws.
List<LppItem> decodeLpp(Uint8List b) {
  final out = <LppItem>[];
  var at = 0;
  num read(int size, int divisor, bool signed) {
    var v = 0;
    for (var i = 0; i < size; i++) {
      v = v << 8 | b[at++];
    }
    if (signed && v >> (size * 8 - 1) != 0) v -= 1 << (size * 8);
    return divisor == 1 ? v : v / divisor;
  }

  while (at + 2 < b.length && b[at] != 0) {
    final channel = b[at], type = b[at + 1];
    at += 2;
    if (type == _gps) {
      if (at + 9 > b.length) break;
      out.add(LppItem(channel, 'gps', {
        'latitude': read(3, 10000, true),
        'longitude': read(3, 10000, true),
        'altitude': read(3, 100, true),
      }));
      continue;
    }
    final t = _types[type];
    if (t == null) break;
    final (name, size, count, divisor, signed) = t;
    if (at + size * count > b.length) break;
    final values = [for (var i = 0; i < count; i++) read(size, divisor, signed)];
    out.add(LppItem(channel, name, count == 1 ? values.first : values));
  }
  return out;
}
