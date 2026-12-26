// Packets the radio reported as heard (RX log), kept until the message they
// carry is stored. A report comes before its message, and more copies come
// after it. Pure: the engine owns one.
import 'package:mc_protocol/mc_protocol.dart';

/// One copy of a packet, as heard.
class HeardPacket {
  const HeardPacket(this.packet, {required this.at, required this.snr, required this.rssi});

  final MeshPacket packet;

  /// Unix seconds.
  final int at;
  final double snr;
  final int rssi;
}

/// A channel message is found by the hash of its packet, which follows from
/// the channel's key. That of a direct message does not: only the radio has
/// the secret. Its first copy is told by what both sides carry, as mc-webui
/// does it (app/domain/dm_frames.py); the hash then finds the others.
class HeardPackets {
  HeardPackets(String ownKey) : _own = fromHex(ownKey.substring(0, 2)).single;

  /// The first byte of our key: the address of a direct message.
  final int _own;

  /// A message still in the radio's queue may be asked for much later, when
  /// the link was lost right after its packet.
  static const keepFor = 600;

  /// A direct message follows its packet within this time.
  static const matchWithin = 30;
  static const max = 400;

  final _heard = <HeardPacket>[];

  /// Packets that already belong to a direct message, by hash.
  final _taken = <String, int>{};

  /// False: of no use, not kept.
  bool add(HeardPacket h) {
    _heard.removeWhere((o) => h.at - o.at > keepFor);
    _taken.removeWhere((_, at) => h.at - at > keepFor);
    final p = h.packet;
    final wanted = switch (p.payloadType) {
      PayloadType.grpTxt => true,
      PayloadType.txtMsg => p.payload.length >= 2 && p.payload[0] == _own,
      _ => false,
    };
    if (!wanted) return false;
    _heard.add(h);
    if (_heard.length > max) _heard.removeAt(0);
    return true;
  }

  /// The link is down: a direct message read after this may be an older one
  /// that no report belongs to.
  void linkLost() =>
      _heard.removeWhere((h) => h.packet.payloadType == PayloadType.txtMsg && !_taken.containsKey(h.packet.hash));

  /// The packet a direct message just read came in: from the same sender, by
  /// the same way and with the same SNR. The oldest such one, as the radio
  /// hands messages out in the order they came.
  HeardPacket? takeDirect(DirectMessage m, int now) {
    final from = fromHex(m.senderPrefix).first;
    for (final h in _heard) {
      final p = h.packet;
      if (p.payloadType != PayloadType.txtMsg || p.payload[1] != from || h.snr != m.snr) continue;
      if (now - h.at > matchWithin || _taken.containsKey(p.hash)) continue;
      final sameWay = m.pathLen.direct ? !p.isFlood && p.pathLen.hops == 0 : p.isFlood && p.pathLen.raw == m.pathLen.raw;
      if (!sameWay) continue;
      _taken[p.hash] = now;
      return h;
    }
    return null;
  }

  /// The copies of one packet, in the order heard.
  List<HeardPacket> copiesOf(String hash) => [for (final h in _heard) if (h.packet.hash == hash) h];

  /// Whether [f], whose end was lost between the radio and the phone, is a copy
  /// of the packet with [payload].
  static bool isCutCopy(MeshPacket f, List<int> payload) =>
      f.payload.length >= 19 && // the channel, the check bytes and one block
      f.payload.length <= payload.length &&
      bytesEqual(f.payload, payload.sublist(0, f.payload.length));

  /// Stored with their message.
  void remove(Iterable<HeardPacket> stored) => stored.forEach(_heard.remove);
}
