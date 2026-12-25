import 'dart:typed_data';

String toHex(List<int> bytes) {
  final b = StringBuffer();
  for (final v in bytes) {
    b.write(v.toRadixString(16).padLeft(2, '0'));
  }
  return b.toString();
}

/// Throws [FormatException] for anything that is not whole hex bytes.
Uint8List fromHex(String hex) {
  if (hex.length.isOdd) throw const FormatException('odd hex length');
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    final v = int.tryParse(hex.substring(2 * i, 2 * i + 2), radix: 16);
    // tryParse takes a sign: '+f' is no byte.
    if (v == null || v < 0 || hex[2 * i] == '+' || hex[2 * i] == '-') {
      throw const FormatException('not hex');
    }
    out[i] = v;
  }
  return out;
}

bool bytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
