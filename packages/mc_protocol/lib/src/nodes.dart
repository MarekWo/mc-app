// What repeaters and rooms answer to a request (firmware 1.19, simple_repeater
// and simple_room_server), in the names of mc-webui's API.
import 'dart:convert';
import 'dart:typed_data';

import 'commands.dart';
import 'hex.dart';

/// Who runs a node. [data]: lines, padded with zeros. With [withVersion] the
/// first line is the firmware version.
({String? version, String name, String owner}) decodeOwner(List<int> data, {required bool withVersion}) {
  final end = data.indexOf(0);
  final lines = utf8.decode(end < 0 ? data : data.sublist(0, end), allowMalformed: true).split('\n');
  final at = withVersion ? 1 : 0;
  return (
    version: withVersion ? lines.first.trim() : null,
    name: lines.length > at ? lines[at].trim() : '',
    owner: lines.skip(at + 1).join('\n').trim(),
  );
}

/// The regions a repeater floods for, `*` for packets without one. [data]: names
/// with commas, padded with zeros. Those that do not fit are left out in silence.
List<String> decodeRegionNames(List<int> data) {
  final end = data.indexOf(0);
  return [
    for (final n in utf8.decode(end < 0 ? data : data.sublist(0, end), allowMalformed: true).split(','))
      if (n.trim().isNotEmpty) n.trim(),
  ];
}

/// A node a repeater hears directly: the start of its key.
typedef Neighbour = ({String prefix, int? secsAgo, double snr});

/// One page of a repeater's neighbours, and how many there are in all. Null: too
/// short to be one.
({int total, List<Neighbour> page})? decodeNeighbours(Uint8List data, {int keyBytes = Commands.neighbourKeyBytes}) {
  if (data.length < 4) return null;
  final b = ByteData.sublistView(data), size = keyBytes + 5;
  final page = <Neighbour>[];
  // Zeros follow: the encryption fills up.
  for (var i = 0, at = 4; i < b.getUint16(2, Endian.little) && at + size <= data.length; i++, at += size) {
    final ago = b.getUint32(at + keyBytes, Endian.little);
    page.add((
      prefix: toHex(data.sublist(at, at + keyBytes)),
      // Its clock was set back since: less than nothing.
      secsAgo: ago > 0x7FFFFFFF ? null : ago,
      snr: b.getInt8(at + keyBytes + 4) / 4,
    ));
  }
  return (total: b.getUint16(0, Endian.little), page: page);
}

/// The counters of a repeater, or of a [room]. Null: too short to be any.
Map<String, num?>? decodeNodeStatus(Uint8List data, {bool room = false}) {
  if (data.length < 48) return null;
  final b = ByteData.sublistView(data);
  int u16(int at) => b.getUint16(at, Endian.little);
  int i16(int at) => b.getInt16(at, Endian.little);
  int? u32(int at) => data.length >= at + 4 ? b.getUint32(at, Endian.little) : null;
  // Older firmware ends sooner, and the encryption fills up with zeros: a repeater
  // that never received anything is not one that answers.
  final rxAir = u32(48) == 0 ? null : u32(48);
  return {
    'battery_mv': u16(0),
    'tx_queue_len': u16(2),
    'noise_floor': i16(4),
    'last_rssi': i16(6),
    'packets_recv': u32(8),
    'packets_sent': u32(12),
    'tx_air_secs': u32(16),
    'uptime_secs': u32(20),
    'sent_flood': u32(24),
    'sent_direct': u32(28),
    'recv_flood': u32(32),
    'recv_direct': u32(36),
    'error_flags': u16(40),
    'last_snr': i16(42) / 4,
    'direct_dups': u16(44),
    'flood_dups': u16(46),
    // From here on the two differ.
    if (room && data.length >= 52) ...{'posts': u16(48), 'post_pushes': u16(50)},
    if (!room) ...{'rx_air_secs': rxAir, 'recv_errors': rxAir == null ? null : u32(52)},
  };
}
