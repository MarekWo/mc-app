// Region (flood scope) keys and codes: a port of mc-webui app/domain/regions.py.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// 30 bytes and a NUL in the firmware's 31-byte field.
const maxRegionNameBytes = 30;

/// The firmware's RegionMap::is_name_char: '-', '$', '#', digits and every
/// byte from 'A' up.
bool isValidRegionName(String name) {
  final b = utf8.encode(name);
  if (b.isEmpty || b.length > maxRegionNameBytes) return false;
  return b.every((c) => c == 0x2d || c == 0x24 || c == 0x23 || (c >= 0x30 && c <= 0x39) || c >= 0x41);
}

/// The first 16 bytes of SHA-256('#' + name); a leading '#' is not doubled.
Uint8List regionKey(String name) {
  final s = name.startsWith('#') ? name : '#$name';
  return Uint8List.fromList(sha256.convert(utf8.encode(s)).bytes.sublist(0, 16));
}

/// The two code bytes a scoped packet carries, in wire order. 0x0000 and
/// 0xFFFF are reserved and moved by one (little endian).
Uint8List transportCode(List<int> key, int payloadType, List<int> payload) {
  final d = Hmac(sha256, key).convert([payloadType & 0x0F, ...payload]).bytes;
  if (d[0] == 0 && d[1] == 0) return Uint8List.fromList([1, 0]);
  if (d[0] == 0xFF && d[1] == 0xFF) return Uint8List.fromList([0xFE, 0xFF]);
  return Uint8List.fromList([d[0], d[1]]);
}
