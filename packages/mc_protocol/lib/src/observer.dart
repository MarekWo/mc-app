// What an observer publishes, and how it logs in: a port of mc-webui
// app/observer.py and app/observer_auth.py, with their quirks, so an analyzer
// sees no difference. Vectors: tool/observer_vectors.py.
import 'dart:convert';
import 'dart:typed_data';

import 'frames.dart';
import 'hex.dart';
import 'packet.dart';

const _noName = 'MeshCore Device';
const _noHash = '0000000000000000';

/// [kind]: `packets` or `status`. Without a location code (IATA) the topic
/// names no radio.
String observerTopic(String kind, {required String iata, required String publicKey}) =>
    iata.isEmpty ? 'meshcore/$kind' : 'meshcore/${iata.toUpperCase()}/${publicKey.toUpperCase()}/$kind';

/// The JSON of one heard packet; every value is a string. Takes any bytes: a
/// packet nobody can read goes out with route "U" and type "0". Not for a
/// frame that was cut (see [RxLog.cut]): its hash would be wrong.
Map<String, String> observerPacket(RxLog heard,
    {required String name, required String publicKey, required DateTime now}) {
  final raw = heard.raw;
  final at = now.toUtc();
  final head = _Head.of(raw);
  // Only version 0 is understood; the hash is made for any.
  final known = head != null && raw[0] >> 6 == 0;
  final route = known ? const ['F', 'F', 'D', 'T'][raw[0] & 0x03] : 'U';
  final type = raw.isEmpty ? 0 : (raw[0] >> 2) & 0x0F;
  return {
    'origin': _origin(name),
    'origin_id': publicKey.toUpperCase(),
    'timestamp': _isoTime(at),
    'type': 'PACKET',
    'direction': 'rx',
    'time': '${_two(at.hour)}:${_two(at.minute)}:${_two(at.second)}',
    'date': '${_two(at.day)}/${_two(at.month)}/${at.year}',
    'len': '${raw.length}',
    'packet_type': known ? '$type' : '0',
    'route': route,
    // The whole packet, not its payload: meshcore_py calls that the length.
    'payload_len': known ? '${raw.length}' : '0',
    'raw': toHex(raw).toUpperCase(),
    'SNR': '${heard.snr}',
    'RSSI': '${heard.rssi}',
    'hash': head == null
        ? _noHash
        : packetHash(type, raw.sublist(head.payloadAt),
            tracePathLen: type == PayloadType.trace ? head.pathLenByte : null),
    if (route == 'D')
      'path': [
        for (var i = head!.pathAt; i < head.payloadAt; i += head.hashSize) toHex(raw.sublist(i, i + head.hashSize)),
      ].join(','),
  };
}

/// Retained. [status]: `online` or `offline`. [client]: name/version of the
/// app.
Map<String, String> observerStatus(String status,
        {required SelfInfo radio, required DeviceInfo? device, required String client, required DateTime now}) =>
    {
      ..._shortStatus(status, radio.name, radio.publicKey, now),
      'model': device == null || device.protocol < 3 ? 'unknown' : device.model,
      'firmware_version': switch (device) {
        null => 'unknown',
        DeviceInfo(:final protocol) when protocol < 3 => 'v$protocol',
        DeviceInfo(:final version, :final build) =>
          'v${version.startsWith('v') ? version.substring(1) : version} (Build: $build)',
      },
      'radio': '${radio.freqKhz / 1000},${radio.bwHz / 1000},${radio.sf},${radio.cr}',
      'client_version': client,
    };

/// What the broker says, retained, when the connection is lost.
Map<String, String> observerLastWill({required String name, required String publicKey, required DateTime now}) =>
    _shortStatus('offline', name, publicKey, now);

Map<String, String> _shortStatus(String status, String name, String publicKey, DateTime now) => {
      'status': status,
      'timestamp': _isoTime(now.toUtc()),
      'origin': _origin(name),
      'origin_id': publicKey.toUpperCase(),
    };

// ---- logging in with a token the radio signs

const observerTokenLife = Duration(hours: 24);

String observerUsername(String publicKey) => 'v1_${publicKey.toUpperCase()}';

/// The text the radio signs. [issuedAt]: unix seconds. [audience]: the
/// broker's address.
String observerSigningInput(String publicKey, String audience, int issuedAt) {
  String part(Map<String, Object> json) => base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final header = part({'alg': 'Ed25519', 'typ': 'JWT'});
  final payload = part({
    'publicKey': publicKey.toUpperCase(),
    'iat': issuedAt,
    'exp': issuedAt + observerTokenLife.inSeconds,
    'aud': audience,
  });
  return '$header.$payload';
}

/// The signature is hex, not base64 as in a usual JWT. It is not checked here:
/// the broker refuses a wrong one.
String observerToken(String signingInput, Uint8List signature) {
  if (signature.length != 64) throw ArgumentError('signature length ${signature.length}');
  return '$signingInput.${toHex(signature)}';
}

// ---- parts

String _origin(String name) => name.isEmpty ? _noName : name;

String _two(int n) => n.toString().padLeft(2, '0');

/// Python's isoformat(): six digits of a second, or none when they are zero.
String _isoTime(DateTime utc) {
  final us = utc.millisecond * 1000 + utc.microsecond;
  return '${utc.year.toString().padLeft(4, '0')}-${_two(utc.month)}-${_two(utc.day)}'
      'T${_two(utc.hour)}:${_two(utc.minute)}:${_two(utc.second)}'
      '${us == 0 ? '' : '.${us.toString().padLeft(6, '0')}'}+00:00';
}

/// Where path and payload are. More forgiving than [MeshPacket.parse]: it
/// takes an empty payload, and a path_len that makes no sense as a plain
/// number of bytes, as older firmware had it.
class _Head {
  const _Head(this.pathLenByte, this.pathAt, this.payloadAt, this.hashSize);

  static _Head? of(Uint8List raw) {
    if (raw.isEmpty) return null;
    final route = raw[0] & 0x03;
    final at = route == RouteType.transportFlood || route == RouteType.transportDirect ? 5 : 1;
    if (raw.length <= at) return null;
    final byte = raw[at];
    var size = (byte >> 6) + 1;
    var length = (byte & 0x3F) * size;
    if (size == 4 || length > 64) {
      size = 1;
      length = byte;
    }
    final payloadAt = at + 1 + length;
    return payloadAt > raw.length ? null : _Head(byte, at + 1, payloadAt, size);
  }

  final int pathLenByte, pathAt, payloadAt, hashSize;
}
