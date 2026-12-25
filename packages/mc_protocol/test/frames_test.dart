import 'dart:convert';
import 'dart:typed_data';

import 'package:mc_protocol/mc_protocol.dart';
import 'package:test/test.dart';

Uint8List f(List<int> b) => Uint8List.fromList(b);

void main() {
  group('serial framing', () {
    test('any split of the stream gives the same frames; noise is skipped', () {
      final stream = [
        ...ascii.encode('boot ok\n'),
        ...encodeSerial(f([1, 2, 3]), marker: radioToApp),
        radioToApp, 0xFF, 0xFF, // a marker with an impossible length
        ...encodeSerial(f([radioToApp, 9]), marker: radioToApp),
      ];
      for (var step = 1; step <= stream.length; step++) {
        final d = SerialDecoder();
        final out = <List<int>>[];
        for (var i = 0; i < stream.length; i += step) {
          out.addAll(d.add(stream.sublist(i, (i + step).clamp(0, stream.length))));
        }
        expect(out, [[1, 2, 3], [radioToApp, 9]], reason: 'step $step');
      }
    });
    test('too long a frame is refused', () {
      expect(() => encodeSerial(Uint8List(177)), throwsArgumentError);
      expect(encodeSerial(Uint8List(176)).length, 179);
    });
  });

  group('messages', () {
    final ts = [0x10, 0x20, 0x30, 0x40];
    const tsValue = 0x40302010;
    final key6 = [1, 2, 3, 4, 5, 6];

    test('channel, both formats', () {
      final v3 = RadioFrame.parse(f([17, 0xF6, 0, 0, 2, 0x43, 0, ...ts, ...utf8.encode('Ala: hej: ty')])) as ChannelMessage;
      expect((v3.slot, v3.snr, v3.pathLen.hops, v3.pathLen.hashSize, v3.senderTs), (2, -2.5, 3, 2, tsValue));
      expect(v3.senderAndText, ('Ala', 'hej: ty'));
      final v2 = RadioFrame.parse(f([8, 2, 0x43, 0, ...ts, ...utf8.encode('Ala: hej')])) as ChannelMessage;
      expect((v2.slot, v2.snr, v2.pathLen.hops, v2.senderTs, v2.text), (2, null, 3, tsValue, 'Ala: hej'));
    });

    test('direct, both formats, and a room post', () {
      final v3 = RadioFrame.parse(f([16, 20, 0, 0, ...key6, 0xFF, 0, ...ts, ...utf8.encode('cześć')])) as DirectMessage;
      expect((v3.senderPrefix, v3.snr, v3.pathLen.direct, v3.text), ('010203040506', 5.0, true, 'cześć'));
      final v2 = RadioFrame.parse(f([7, ...key6, 1, 0, ...ts, ...utf8.encode('x')])) as DirectMessage;
      expect((v2.senderPrefix, v2.snr, v2.pathLen.hops, v2.text), ('010203040506', null, 1, 'x'));
      final post = RadioFrame.parse(f([16, 20, 0, 0, ...key6, 0, 2, ...ts, 0xAA, 0xBB, 0xCC, 0xDD, ...utf8.encode('post')])) as DirectMessage;
      expect((post.author, post.text, post.txtType), ('aabbccdd', 'post', 2));
    });

    test('half a character at the end of a cut text goes', () {
      final whole = utf8.encode('ab💡');
      for (var n = 1; n <= 3; n++) {
        final m = RadioFrame.parse(f([16, 0, 0, 0, ...key6, 0, 0, ...ts, ...whole.sublist(0, 2 + n)]), cut: true) as DirectMessage;
        expect((m.text, m.cut), ('ab', true));
      }
      final m = RadioFrame.parse(f([16, 0, 0, 0, ...key6, 0, 0, ...ts, ...whole]), cut: true) as DirectMessage;
      expect(m.text, 'ab💡');
    });
  });

  test('every code with every length: never throws', () {
    for (var code = 0; code < 256; code++) {
      for (var len = 0; len <= 176; len += 7) {
        RadioFrame.parse(f([code, ...List.filled(len, 0xFF)]));
      }
    }
    expect(RadioFrame.parse(Uint8List(0)), isA<UnknownFrame>());
    expect((RadioFrame.parse(f([0x9E, 1, 2])) as UnknownFrame).length, 3);
    expect(RadioFrame.parse(f([5, 1])), isA<UnknownFrame>());
  });

  test('telemetry: signs, sizes, padding, a type nobody knows', () {
    List<Object> read(List<int> b) => [for (final v in decodeLpp(f(b))) v.value];
    expect(read([1, 103, 0xFF, 0x9C, 2, 104, 101, 3, 121, 0xFF, 0xF6]), [-10.0, 50.5, -10]);
    expect(read([1, 136, 0x07, 0xA5, 0x30, 0xFC, 0xF9, 0xF0, 0, 0x52, 0x08]), [
      {'latitude': 50.104, 'longitude': -19.8160, 'altitude': 210.0},
    ]);
    expect(read([1, 113, 0, 1, 0xFF, 0xFF, 3, 0xE8]), [[0.001, -0.001, 1.0]]);
    expect(read([1, 116, 1, 0x9A, 0, 0, 0, 0]), [4.1]);
    expect(read([1, 116, 1, 0x9A, 1, 99, 5, 5, 1, 116, 1, 0x9A]), [4.1]);
    expect(read([1, 116, 1]), isEmpty);
    expect(read([]), isEmpty);
  });

  test('sent and acknowledged carry the same code', () {
    final s = RadioFrame.parse(f([6, 1, 1, 2, 3, 0xF4, 0x10, 0x27, 0, 0])) as SentReply;
    final a = RadioFrame.parse(f([0x82, 1, 2, 3, 0xF4, 5, 0, 0, 0])) as SendConfirmed;
    expect((s.flood, s.timeoutMs), (true, 10000));
    expect(s.ack, a.ack);
  });

  test('commands', () {
    expect(Commands.deviceQuery().bytes, [22, 3]);
    expect(Commands.appStart('mc').bytes, [1, 0, 0, 0, 0, 0, 0, 0, 0x6d, 0x63]);
    expect(Commands.getContacts(0), [4]);
    expect(Commands.getContacts(258), [4, 2, 1, 0, 0]);
    expect(Commands.sendChannel(3, 1, 'a').bytes, [3, 0, 3, 1, 0, 0, 0, 0x61]);
    expect(Commands.sendDirect('0102030405060708' * 4, 1, 'a', attempt: 2).bytes, [2, 0, 2, 1, 0, 0, 0, 1, 2, 3, 4, 5, 6, 0x61]);
  });
}
