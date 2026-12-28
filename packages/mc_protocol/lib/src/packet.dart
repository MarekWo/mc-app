// The mesh packet as it is on air (src/Packet.cpp), from the RX log or stored.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'hex.dart';
import 'regions.dart';

abstract final class RouteType {
  static const transportFlood = 0;
  static const flood = 1;
  static const direct = 2;
  static const transportDirect = 3;
}

abstract final class PayloadType {
  static const req = 0x00;
  static const response = 0x01;
  static const txtMsg = 0x02;
  static const ack = 0x03;
  static const advert = 0x04;
  static const grpTxt = 0x05;
  static const grpData = 0x06;
  static const anonReq = 0x07;
  static const path = 0x08;
  static const trace = 0x09;
  static const multipart = 0x0A;
  static const control = 0x0B;
  static const rawCustom = 0x0F;
}

const _maxPathBytes = 64;

/// The path_len byte: hop count in the low 6 bits, bytes per hop - 1 in the
/// top 2. In a queued message 0xFF means it came by a direct route.
class PathLen {
  const PathLen(this.hops, this.hashSize, {this.direct = false});

  factory PathLen.of(int raw) =>
      raw == 0xFF ? const PathLen(0, 1, direct: true) : PathLen(raw & 0x3F, (raw >> 6) + 1);

  final int hops, hashSize;
  final bool direct;
  int get byteLength => hops * hashSize;
  int get raw => direct ? 0xFF : ((hashSize - 1) << 6) | hops;
}

class MeshPacket {
  MeshPacket._(this.header, this.transportCodes, this.pathLen, this.path, this.payload);

  /// Null when the bytes are no packet (cut, or an encoding of the future).
  static MeshPacket? parse(Uint8List raw) {
    if (raw.length < 2) return null;
    final header = raw[0];
    final route = header & 0x03;
    final scoped = route == RouteType.transportFlood || route == RouteType.transportDirect;
    var i = 1;
    Uint8List? codes;
    if (scoped) {
      if (raw.length < 6) return null;
      codes = raw.sublist(1, 5);
      i = 5;
    }
    final len = raw[i++];
    if (len >> 6 == 3) return null; // reserved hash size
    final pathLen = PathLen.of(len);
    if (pathLen.byteLength > _maxPathBytes || i + pathLen.byteLength >= raw.length) return null;
    final path = raw.sublist(i, i + pathLen.byteLength);
    return MeshPacket._(header, codes, pathLen, path, raw.sublist(i + pathLen.byteLength));
  }

  /// A channel message as a fresh send puts it on air, for sending the very
  /// same packet again. With [scopeKey] it carries the region's code.
  factory MeshPacket.channelText(Uint8List payload, {List<int>? scopeKey, int hashSize = 1}) {
    final route = scopeKey == null ? RouteType.flood : RouteType.transportFlood;
    return MeshPacket._(
      (PayloadType.grpTxt << 2) | route,
      scopeKey == null
          ? null
          : Uint8List.fromList([...transportCode(scopeKey, PayloadType.grpTxt, payload), 0, 0]),
      PathLen(0, hashSize),
      Uint8List(0),
      payload,
    );
  }

  final int header;

  /// Four bytes, for a packet scoped to a region; null otherwise.
  final Uint8List? transportCodes;
  final PathLen pathLen;
  final Uint8List path;
  final Uint8List payload;

  int get routeType => header & 0x03;
  int get payloadType => (header >> 2) & 0x0F;
  bool get isFlood => routeType == RouteType.flood || routeType == RouteType.transportFlood;

  /// Whether it was sent into the region of [key]. The packet carries a code of
  /// two bytes, never the name.
  bool isScopedTo(List<int> key) {
    final codes = transportCodes;
    return codes != null && bytesEqual(codes.sublist(0, 2), transportCode(key, payloadType, payload));
  }

  /// The same for every copy of a packet, whatever its path.
  late final String hash = packetHash(payloadType, payload,
      tracePathLen: payloadType == PayloadType.trace ? pathLen.raw : null);

  Uint8List toBytes() =>
      Uint8List.fromList([header, ...?transportCodes, pathLen.raw, ...path, ...payload]);
}

/// What a signed advert says. The signature is not checked here (the radio
/// does, when it imports it).
class AdvertInfo {
  const AdvertInfo({required this.publicKey, required this.timestamp, required this.type, required this.name, this.lat = 0, this.lon = 0});

  /// Null when [raw] is no advert with a name.
  static AdvertInfo? parse(Uint8List raw) {
    final p = MeshPacket.parse(raw);
    if (p == null || p.payloadType != PayloadType.advert) return null;
    // key 32, time 4, signature 64, then flags and what they announce
    final d = p.payload;
    if (d.length < 102) return null;
    final b = ByteData.sublistView(d);
    final flags = d[100];
    var i = 101;
    var lat = 0.0, lon = 0.0;
    if (flags & 0x10 != 0) {
      if (d.length < i + 8) return null;
      lat = b.getInt32(i, Endian.little) / 1e6;
      lon = b.getInt32(i + 4, Endian.little) / 1e6;
      i += 8;
    }
    if (flags & 0x20 != 0) i += 2;
    if (flags & 0x40 != 0) i += 2;
    if (flags & 0x80 == 0 || i >= d.length) return null;
    return AdvertInfo(
      publicKey: toHex(d.sublist(0, 32)),
      timestamp: b.getUint32(32, Endian.little),
      type: flags & 0x0F,
      name: utf8.decode(d.sublist(i), allowMalformed: true),
      lat: lat,
      lon: lon,
    );
  }

  final String publicKey, name;
  final int timestamp, type;
  final double lat, lon;
}

/// 16 upper-case hex digits, as the packet analyzers show it. A trace also
/// hashes its path_len (two bytes in the firmware).
String packetHash(int payloadType, List<int> payload, {int? tracePathLen}) => toHex(sha256.convert([
      payloadType,
      if (tracePathLen != null) ...[tracePathLen & 0xFF, tracePathLen >> 8],
      ...payload,
    ]).bytes.sublist(0, 8)).toUpperCase();

/// Bytes on air of a channel text ("sender: message") of [textBytes], with
/// [pathBytes] of path and no region.
int channelPacketLength(int textBytes, {int pathBytes = 0}) =>
    2 + pathBytes + 3 + (5 + textBytes + 15) ~/ 16 * 16;
