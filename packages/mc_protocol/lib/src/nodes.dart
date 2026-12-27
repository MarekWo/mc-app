// What repeaters and rooms answer to a request (firmware 1.19, simple_repeater
// and simple_room_server), in the names of mc-webui's API.
import 'dart:convert';
import 'dart:typed_data';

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
