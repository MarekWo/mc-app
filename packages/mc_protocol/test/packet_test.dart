// Vectors: mc-webui tests/test_pkt_payload_characterization.py (packets heard
// on air, on channels whose keys are public) and tests/test_regions.py.
import 'dart:convert';
import 'dart:typed_data';

import 'package:mc_protocol/mc_protocol.dart';
import 'package:test/test.dart';

const publicSecret = '8b3387e9c5cdea6ac9e5edbaa115cd72';

const frames = [
  ('public', 1795846165, 'MarWoj 💡: Dzień dobry się z Państwem.', '1583400400329edea32fa51112843284a97b42f8479595129a18bf0f9a30adc6ae51a2bb22148d9f04a6c1e1be9d87717dc3fc07136f5da37b5e2dcb7d3d', '8acecf4c438d4e2f'),
  ('public', 1795615212, 'MarWoj 💡: Trzeba zagęścić pokrycie', '15825e34e8f0082f11f6391d49ff25cee2894dbbbcbfad7a193f67e00abb650bbbf0f22f9151de8d049c808d0a831bc1186c61b10767e6e0740d6d', '6ef09a09c0e2b3c3'),
  ('public', 1794656437, 'MarWoj 💡📱 mobile: Czołem ', '1583202c80ee6ccf5e34e81140f5fd1d0518b92460684aff1670ebf5c1d633f1428a5fe641f7ce3199a83fa85dc8f90c001158eaa6e03bb5c483082a6b21', '26b6e058e0ad8314'),
  ('public', 1794722184, 'MarWoj 💡: Witajcie', '15815e34e8115608e99028ced1a8f2078b3ac6db5393a2caea7659a7665aa58cac8eb254ef153e92', '19c21edec77178dc'),
  ('#test', 1793791334, 'MarWoj Xiao: Testowanko - Kraków, południe ', '1542a32ff008d9e3deb1f94069c92c564a243ebe6cafcfcb4d31e4f5217115143270ff26a9b2c375ced903fc97aebf8e8faedf1668d6ece185c788f83edc510c037b32218268889b8b', '03bcc6c438ef0637'),
  ('#test', 1794146120, 'MarWoj 💡📱 mobile: fc45→1756 do mnie', '15829b6a915e34e8d9d43dabb6cb57e102132527fb9a9938f396fb2b915412052d18d50e0136e5250747b6633ee52d6b3affc58320286df1a4fe90', '794fe75a6f955874'),
  ('#polska', 1795500822, 'MarWoj 💡📱 mobile: Dzień dobry Polsko 🇵🇱', '1582d103df5e34e88db5a5c0a208e775a1d7a39a258401a97ab11270144302ae8cdf5fa9366ed2736969624df8b870e2f722b1ca8c8e4f4b6f357bca50fd8e4d1a3221c97ae7966b338ab5', '6bad91b432645fb9'),
  ('#test', 1793872450, 'MarWoj Xiao: Ni chu chu', '15449661329e40045e34d9250f9cc96896ba01a70b63952750077e5ae5e4a96f3c1fc821a606388b31568f7f4b', '10f95cb66b70b3c8'),
];

Uint8List secretOf(String channel) => channel == 'public' ? fromHex(publicSecret) : hashtagChannelKey(channel);

void main() {
  for (final (channel, ts, text, raw, hash) in frames) {
    group('$channel $hash', () {
      final p = MeshPacket.parse(fromHex(raw))!;

      test('is a flooded channel text with this hash', () {
        expect(p.payloadType, PayloadType.grpTxt);
        expect(p.isFlood, isTrue);
        expect(p.hash, hash.toUpperCase());
        expect(toHex(p.toBytes()), raw);
      });

      test('opens to the recorded text', () {
        final t = openChannelText(secretOf(channel), p.payload)!;
        expect((t.timestamp, t.txtType, t.attempt, t.text), (ts, 0, 0, text));
      });

      test('the payload is rebuilt exactly', () {
        expect(toHex(channelTextPayload(secretOf(channel), ts, text)), toHex(p.payload));
        // One second off is another packet.
        expect(toHex(channelTextPayload(secretOf(channel), ts + 1, text)), isNot(toHex(p.payload)));
      });

      test('a resend snapshot keeps the hash, scoped or not', () {
        for (final key in [null, regionKey('pl')]) {
          for (final size in [1, 2, 3]) {
            final again = MeshPacket.parse(MeshPacket.channelText(p.payload, scopeKey: key, hashSize: size).toBytes())!;
            expect(again.hash, p.hash);
            expect(again.transportCodes?.length, key == null ? null : 4);
            expect(again.pathLen.hashSize, size);
          }
        }
      });
    });
  }

  test('a payload of another channel or a damaged one does not open', () {
    final p = MeshPacket.parse(fromHex(frames[3].$4))!;
    expect(openChannelText(hashtagChannelKey('#test'), p.payload), isNull);
    final bad = Uint8List.fromList(p.payload)..last ^= 1;
    expect(openChannelText(fromHex(publicSecret), bad), isNull);
  });

  test('payloads round trip over every block boundary', () {
    final key = hashtagChannelKey('#mcwebui');
    for (var n = 0; n < 40; n++) {
      final text = 'x' * n;
      final p = channelTextPayload(key, 1700000000, text, txtType: 2, attempt: 3);
      expect((p.length - 3) % 16, 0);
      final t = openChannelText(key, p)!;
      expect((t.text, t.txtType, t.attempt), (text, 2, 3));
    }
  });

  test('packets that are cut or of the future are refused', () {
    for (final h in ['', '15', '1500', '15c0aabb', '1405', '158340']) {
      expect(MeshPacket.parse(fromHex(h)), isNull, reason: h);
    }
  });

  test('path_len', () {
    expect((PathLen.of(0x42).hops, PathLen.of(0x42).hashSize), (2, 2));
    expect((PathLen.of(0xFF).hops, PathLen.of(0xFF).direct), (0, true));
    for (final raw in [0, 1, 0x42, 0x83, 0xFF]) {
      expect(PathLen.of(raw).raw, raw);
    }
  });

  group('regions', () {
    test('keys', () {
      expect(toHex(regionKey('pl')), '89e07394d9523e8996cae464c7770516');
      expect(toHex(regionKey('#pl')), toHex(regionKey('pl')));
      expect(toHex(regionKey('pl-ma')), '71a012b2fcfee9b6a29a28729236f1b8');
      expect(toHex(regionKey('krakow')), '1482a54016edec3b8d13a879b7af62a3');
    });
    test('names', () {
      for (final n in ['pl', 'pl-ma', 'pl#test', r'$EU', '999', 'my_region', 'Kraków', 'a' * 30]) {
        expect(isValidRegionName(n), isTrue, reason: n);
      }
      for (final n in ['', ' pl', 'my region', 'a.b', 'a,b', 'a/b', 'a:b', 'a+b', 'a@b', 'a(b', 'a' * 31]) {
        expect(isValidRegionName(n), isFalse, reason: n);
      }
    });
    test('the code is two bytes, never a reserved value', () {
      for (var i = 0; i < 2000; i++) {
        final c = transportCode(regionKey('pl'), 5, utf8.encode('$i'));
        expect(c.length, 2);
        expect(toHex(c), isNot(anyOf('0000', 'ffff')));
      }
    });
  });

  test('a packet and the region it was sent into', () {
    final payload = channelTextPayload(hashtagChannelKey('#test'), 1, 'Ola: hello');
    final p = MeshPacket.parse(MeshPacket.channelText(payload, scopeKey: regionKey('pl'), hashSize: 2).toBytes())!;
    expect((p.isScopedTo(regionKey('pl')), p.isScopedTo(regionKey('de'))), (true, false));
    expect((p.pathLen.hops, p.pathLen.hashSize), (0, 2));
    expect(p.transportCodes!.sublist(2), [0, 0]);
    final plain = MeshPacket.channelText(payload);
    expect((plain.isScopedTo(regionKey('pl')), plain.hash), (false, p.hash));
  });

  test('channel ids', () {
    expect(channelIdOf(secret: hashtagChannelKey('#test')), matches(r'^k[0-9a-f]{16}$'));
    expect(channelIdOf(name: ' Public '), channelIdOf(name: 'public'));
    expect(channelIdOf(name: 'public'), startsWith('n'));
    expect(channelIdOf(), isNull);
  });

  test('hex refuses what is not hex', () {
    for (final h in ['a', 'zz', '+f', '-1']) {
      expect(() => fromHex(h), throwsFormatException);
    }
  });

  test('the length of a channel packet, against one that was built', () {
    for (final n in [1, 11, 12, 27, 28, 139, 140, 155, 156, 160]) {
      final p = MeshPacket.channelText(channelTextPayload(hashtagChannelKey('#test'), 1, 'x' * n));
      expect(channelPacketLength(n), p.toBytes().length, reason: '$n');
      expect(channelPacketLength(n, pathBytes: 6), p.toBytes().length + 6);
    }
    expect(channelPacketLength(155), lessThanOrEqualTo(maxLoggedPacket));
    expect(channelPacketLength(156), greaterThan(maxLoggedPacket));
  });
}
