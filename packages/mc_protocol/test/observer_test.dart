// Vectors: made by the functions of mc-webui itself, tool/observer_vectors.py.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mc_protocol/mc_protocol.dart';
import 'package:mc_protocol/testing.dart';
import 'package:test/test.dart';

void main() {
  final v = jsonDecode(File('test/fixtures/observer_vectors.json').readAsStringSync()) as Map<String, dynamic>;
  final name = v['name'] as String, key = v['public_key'] as String;
  final times = [for (final us in v['now_us'] as List) DateTime.fromMicrosecondsSinceEpoch(us as int)];

  /// Also the order of the keys.
  void same(Map<String, String> got, Object? want) => expect(jsonEncode(got), jsonEncode(want));

  group('packets', () {
    for (final p in (v['packets'] as List).cast<Map<String, dynamic>>()) {
      test(p['what'], () => same(
          observerPacket(RxLog(p['snr'] as double, p['rssi'] as int, fromHex(p['raw'] as String)),
              name: name, publicKey: key, now: times[p['at'] as int]),
          p['json']));
    }

    test('any bytes give a packet', () {
      for (var first = 0; first < 256; first++) {
        for (final len in [0, 1, 2, 5, 6, 7, 40, maxLoggedPacket]) {
          final raw = Uint8List.fromList(List.generate(len, (i) => i == 0 ? first : first * 7 + i * 31));
          final p = observerPacket(RxLog(1, -1, raw), name: '', publicKey: key, now: times[0]);
          expect((p['len'], p['origin'], p['hash']!.length), ('$len', 'MeshCore Device', 16));
        }
      }
    });
  });

  test('topics, status and last will', () async {
    for (final s in (v['status'] as List).cast<Map<String, dynamic>>()) {
      final radio = SimRadio(publicKey: key, name: name)
        ..freqKhz = s['freq_khz'] as int
        ..bwHz = s['bw_hz'] as int
        ..sf = s['sf'] as int
        ..cr = s['cr'] as int;
      final client = RadioClient(SimTransport(radio), onFrame: (_) {});
      await client.start();
      final self = await client.run(Commands.appStart('test'));
      final device = s['has_device'] as bool ? await client.run(Commands.deviceQuery()) : null;
      await client.stop();
      final iata = s['iata'] as String;
      expect(observerTopic('packets', iata: iata, publicKey: key), s['packets_topic']);
      expect(observerTopic('status', iata: iata, publicKey: key), s['status_topic']);
      same(observerStatus('online', radio: self, device: device, client: 'mc-app/1.0', now: times[0]), s['online']);
      same(observerLastWill(name: name, publicKey: key, now: times[0]), s['last_will']);
    }
  });

  test('the token, signed by the radio', () async {
    expect(observerUsername(key), v['username']);
    for (final t in (v['tokens'] as List).cast<Map<String, dynamic>>()) {
      final input = observerSigningInput(key, t['audience'] as String, t['iat'] as int);
      expect(input, t['signing_input']);
      expect(t['exp'], (t['iat'] as int) + observerTokenLife.inSeconds);
      // Signs only what the server's key signed.
      final radio = SimRadio(publicKey: key)
        ..signer = (d) => utf8.decode(d) == t['signing_input'] ? fromHex(t['signature'] as String) : List.filled(64, 0);
      final client = RadioClient(SimTransport(radio), onFrame: (_) {});
      await client.start();
      expect(observerToken(input, await client.sign(utf8.encode(input))), t['token']);
      await client.stop();
    }
    for (final n in [0, 63, 65]) {
      expect(() => observerToken('a.b', Uint8List(n)), throwsArgumentError);
    }
  });
}
