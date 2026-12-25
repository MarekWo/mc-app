import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'hex.dart';

/// The stable id of a channel, as mc-webui makes it (app/domain/ids.py): 'k'
/// and 16 hex of SHA-256 over the key, else 'n' and the same over the name.
/// It does not reveal the key.
String? channelIdOf({List<int>? secret, String? name}) {
  if (secret != null && secret.isNotEmpty) {
    return 'k${toHex(sha256.convert(secret).bytes).substring(0, 16)}';
  }
  if (name != null && name.isNotEmpty) {
    return 'n${toHex(sha256.convert(utf8.encode(name.trim().toLowerCase())).bytes).substring(0, 16)}';
  }
  return null;
}
