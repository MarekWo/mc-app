// Channel encryption and acknowledgement codes: a port of
// compute_pkt_payload (mc-webui app/domain/packets.py) and the firmware's
// Utils.cpp / BaseChatMesh.cpp.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart' show AESEngine, KeyParameter;

import 'hex.dart';

Uint8List _aes(List<int> secret, Uint8List data, {required bool encrypt}) {
  final engine = AESEngine()..init(encrypt, KeyParameter(Uint8List.fromList(secret.sublist(0, 16))));
  final out = Uint8List(data.length);
  for (var i = 0; i < data.length; i += 16) {
    engine.processBlock(data, i, out, i);
  }
  return out;
}

/// The key of a hashtag channel: the first 16 bytes of SHA-256(name), '#'
/// included.
Uint8List hashtagChannelKey(String name) =>
    Uint8List.fromList(sha256.convert(utf8.encode(name)).bytes.sublist(0, 16));

/// The first byte of every packet of a channel.
int channelHash(List<int> secret) => sha256.convert(secret).bytes.first;

/// The payload of a channel text packet:
/// channel hash (1), MAC (2), AES-128-ECB(timestamp, flags, text).
///
/// [text] is what is on air: "sender: message". The rest of the last block
/// is zero; a text that fills it exactly has no terminator.
Uint8List channelTextPayload(List<int> secret, int timestamp, String text,
    {int txtType = 0, int attempt = 0}) {
  final body = utf8.encode(text);
  final plain = Uint8List(((5 + body.length + 15) ~/ 16) * 16);
  ByteData.sublistView(plain)
    ..setUint32(0, timestamp, Endian.little)
    ..setUint8(4, ((txtType & 0x3F) << 2) | (attempt & 3));
  plain.setAll(5, body);
  final cipher = _aes(secret, plain, encrypt: true);
  return Uint8List.fromList([
    sha256.convert(secret).bytes.first,
    ...Hmac(sha256, secret).convert(cipher).bytes.take(2),
    ...cipher,
  ]);
}

class ChannelText {
  const ChannelText(this.timestamp, this.txtType, this.attempt, this.text);
  final int timestamp, txtType, attempt;
  final String text;
}

/// Opens a channel text payload; null when it is not of this channel.
ChannelText? openChannelText(List<int> secret, Uint8List payload) {
  if (payload.length < 3 + 16 || (payload.length - 3) % 16 != 0) return null;
  if (payload[0] != sha256.convert(secret).bytes.first) return null;
  final cipher = payload.sublist(3);
  if (!bytesEqual(Hmac(sha256, secret).convert(cipher).bytes.sublist(0, 2), payload.sublist(1, 3))) return null;
  final plain = _aes(secret, cipher, encrypt: false);
  final end = plain.indexOf(0, 5);
  return ChannelText(
    ByteData.sublistView(plain).getUint32(0, Endian.little),
    plain[4] >> 2,
    plain[4] & 3,
    utf8.decode(plain.sublist(5, end < 0 ? plain.length : end), allowMalformed: true),
  );
}

/// The code the receiver of a direct message answers with (little endian):
/// the start of SHA-256(timestamp, attempt, text, the sender's public key).
int expectedAck(List<int> senderKey, int timestamp, int attempt, String text) {
  final head = ByteData(5)
    ..setUint32(0, timestamp, Endian.little)
    ..setUint8(4, attempt & 3);
  final d = sha256.convert([...head.buffer.asUint8List(), ...utf8.encode(text), ...senderKey]).bytes;
  return d[0] | d[1] << 8 | d[2] << 16 | d[3] << 24;
}
