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

  test('the key and the console of the radio: read, and never printed', () {
    final key = RadioFrame.parse(f([14, ...List.filled(64, 0x5e)])) as PrivateKey;
    expect((key.bytes.length, '$key'), (64, 'PrivateKey(<redacted>)'));
    final said = RadioFrame.parse(f([29, ...utf8.encode('> tajne')])) as CliReply;
    expect((said.text, said.cut, '$said'), ('> tajne', false, 'CliReply(<redacted>)'));
    expect((RadioFrame.parse(f([15])) as ErrReply).code, ErrCode.disabled);
    expect(RadioFrame.parse(f([14, 1, 2])), isA<UnknownFrame>());
    expect(Commands.cliLine('ver').bytes, [66, ...ascii.encode('ver')]);
    expect(Commands.factoryReset().bytes, [51, ...ascii.encode('reset')]);
    expect(Commands.importKey(List.filled(64, 1)).bytes, [24, ...List.filled(64, 1)]);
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

  group('questions to the mesh', () {
    test('a trace and its answer, hops of one and of two bytes', () {
      expect(Commands.trace(0x04030201, [0xA1, 0xB2]).bytes, [36, 1, 2, 3, 4, 0, 0, 0, 0, 0, 0xA1, 0xB2]);
      expect(Commands.trace(1, [0xA1, 0xB2], hashSize: 2).bytes[9], 1);
      final one = RadioFrame.parse(f([0x89, 0, 2, 0, 1, 2, 3, 4, 0, 0, 0, 0, 0xA1, 0xB2, 30, 0xF6, 18])) as TraceData;
      expect((one.tag, one.snr), (0x04030201, 4.5));
      expect(one.hops, [(hash: 'a1', snr: 7.5), (hash: 'b2', snr: -2.5)]);
      final two = RadioFrame.parse(f([0x89, 0, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0xA1, 0xB2, 30, 18])) as TraceData;
      expect((two.hops.single, two.snr), ((hash: 'a1b2', snr: 7.5), 4.5));
      expect(RadioFrame.parse(f([0x89, 0, 2, 0, 1, 2, 3, 4, 0, 0, 0, 0, 0xA1, 0xB2, 30, 0xF6])), isA<UnknownFrame>());
      expect([Commands.traceFits(63, 1), Commands.traceFits(64, 1), Commands.traceFits(18, 8), Commands.traceFits(19, 8)],
          [true, false, true, false]);
    });

    test('discovery: the start of a key or all of it; other control data is not known', () {
      expect(Commands.discover(0x04030201, types: 4).bytes, [55, 0x81, 4, 1, 2, 3, 4]);
      final key = List.generate(32, (i) => i);
      for (final n in [8, 32]) {
        final d = RadioFrame.parse(f([0x8E, 20, 0xA6, 0, 0x92, 0xFC, 1, 2, 3, 4, ...key.take(n)])) as DiscoverReply;
        expect((d.tag, d.type, d.key.length, d.snr, d.rssi, d.snrThere), (0x04030201, 2, n * 2, 5.0, -90, -1.0));
      }
      expect(RadioFrame.parse(f([0x8E, 20, 0xA6, 0, 0x81, 4, 1, 2, 3, 4])), isA<UnknownFrame>());
    });

    test('a question to a contact and its answer', () {
      expect(Commands.askTelemetry('ab' * 32, [9, 8, 7, 6]).bytes, [50, ...List.filled(32, 0xAB), 3, 0, 0, 0, 0, 9, 8, 7, 6]);
      final a = RadioFrame.parse(f([0x8C, 0, 1, 2, 3, 4, 5, 6])) as BinaryReply;
      expect(a.tag, 0x04030201);
      expect(a.data, [5, 6]);
    });
  });

  group('repeaters', () {
    test('questions, with and without a login', () {
      expect(Commands.askPlain('ab' * 32, ReqType.status, [9, 8, 7, 6]).bytes, [50, ...List.filled(32, 0xAB), 1, 0, 0, 0, 0, 9, 8, 7, 6]);
      // The way back: the same hops from the other end.
      expect(Commands.askAnonymous('ab' * 32, AnonType.clock, const PathLen(2, 2), 'a1a2b1b2').bytes,
          [57, ...List.filled(32, 0xAB), 3, 0x42, 0xB1, 0xB2, 0xA1, 0xA2]);
      expect(Commands.askAnonymous('ab' * 32, AnonType.owner, const PathLen(0, 1), '').bytes.sublist(33), [2, 0]);
    });

    test('the owner, with and without the version, padded with zeros', () {
      final o = decodeOwner([...'v1.19.0\nHill\nMarek\nKrk'.codeUnits, 0, 0], withVersion: true);
      expect((o.version, o.name, o.owner), ('v1.19.0', 'Hill', 'Marek\nKrk'));
      final a = decodeOwner('Hill\n'.codeUnits, withVersion: false);
      expect((a.version, a.name, a.owner), (null, 'Hill', ''));
      expect(decodeOwner(const [0], withVersion: true).name, '');
    });

    test('the status of a repeater, of a room and of old firmware', () {
      final d = ByteData(60);
      d.setUint16(0, 4100, Endian.little);
      d.setInt16(4, -112, Endian.little);
      d.setInt16(6, -90, Endian.little);
      d.setUint32(20, 86400, Endian.little);
      d.setInt16(42, -10, Endian.little);
      d.setUint32(48, 0x00030002, Endian.little);
      d.setUint32(52, 7, Endian.little);
      final s = decodeNodeStatus(d.buffer.asUint8List())!;
      expect([for (final k in ['battery_mv', 'noise_floor', 'last_rssi', 'uptime_secs', 'last_snr', 'rx_air_secs', 'recv_errors']) s[k]],
          [4100, -112, -90, 86400, -2.5, 0x00030002, 7]);
      final r = decodeNodeStatus(d.buffer.asUint8List(), room: true)!;
      expect((r['posts'], r['post_pushes'], r.containsKey('rx_air_secs')), (2, 3, false));
      expect(decodeNodeStatus(d.buffer.asUint8List(0, 48))!['rx_air_secs'], isNull);
      expect(decodeNodeStatus(d.buffer.asUint8List(0, 40)), isNull);
      final old = decodeNodeStatus(Uint8List(60))!;
      expect((old['rx_air_secs'], old['recv_errors']), (null, null));
    });

    test('neighbours: the question, a page, one that is cut', () {
      expect(Commands.askNeighbours('ab' * 32, 0x0102, [9, 8, 7, 6]).bytes.sublist(33), [6, 0, 255, 2, 1, 0, 4, 9, 8, 7, 6]);
      final data = Uint8List.fromList([
        30, 0, 2, 0, //
        1, 2, 3, 4, 60, 0, 0, 0, 0xF6, // -2.5 dB
        5, 6, 7, 8, 0xFF, 0xFF, 0xFF, 0xFF, 40, // its clock was set back
        0, 0, 0,
      ]);
      final p = decodeNeighbours(data)!;
      expect(p.total, 30);
      expect(p.page, [(prefix: '01020304', secsAgo: 60, snr: -2.5), (prefix: '05060708', secsAgo: null, snr: 10.0)]);
      expect(decodeNeighbours(Uint8List.sublistView(data, 0, 20))!.page, hasLength(1));
      expect(decodeNeighbours(Uint8List(3)), isNull);
      expect(decodeNeighbours(Uint8List(12))!.page, isEmpty);
    });

    test('the names of regions: with zeros after them, and none', () {
      expect(decodeRegionNames([...'*,pl,kra'.codeUnits, 0, 0]), ['*', 'pl', 'kra']);
      expect(decodeRegionNames(utf8.encode('pl,małopolska')), ['pl', 'małopolska']);
      expect([decodeRegionNames(const []), decodeRegionNames(const [0, 0, 0])], [isEmpty, isEmpty]);
    });

    test('a line for the console', () {
      expect(Commands.consoleLine('ab' * 32, 'ver').bytes, [2, 1, 0, 0, 0, 0, 0, ...List.filled(6, 0xAB), ...'ver'.codeUnits]);
    });

    test('the role on a repeater: old firmware tells only admin or not', () {
      expect([for (final l in [1, 0]) LoginReply('', ok: true, legacy: l).repeaterRole], ['admin', 'guest']);
      expect(const LoginReply('', ok: true, legacy: 0, acl: 1).repeaterRole, 'read_only');
    });
  });

  group('login', () {
    test('the password is cut as the firmware does it', () {
      expect(Commands.login('ab' * 32, 'pw').bytes, [26, ...List.filled(32, 0xAB), 0x70, 0x77]);
      expect(Commands.login('ab' * 32, 'x' * 20).bytes, hasLength(33 + 15));
      expect(Commands.login('ab' * 32, '').bytes, hasLength(33));
      expect(Commands.logout('ab' * 32).bytes, [29, ...List.filled(32, 0xAB)]);
    });

    test('the answer of new and of old firmware, and a refusal', () {
      final n = RadioFrame.parse(f([0x85, 1, 1, 2, 3, 4, 5, 6, 1, 2, 3, 4, 2, 1])) as LoginReply;
      expect((n.ok, n.keyPrefix, n.legacy, n.serverTs, n.acl), (true, '010203040506', 1, 0x04030201, 2));
      final old = RadioFrame.parse(f([0x85, 2, 1, 2, 3, 4, 5, 6])) as LoginReply;
      expect((old.ok, old.legacy, old.serverTs, old.acl), (true, 2, null, null));
      expect((RadioFrame.parse(f([0x86, 0, 1, 2, 3, 4, 5, 6])) as LoginReply).ok, isFalse);
      expect(RadioFrame.parse(f([0x85, 0, 1])), isA<UnknownFrame>());
    });

    // Vectors of mc-webui, tests/test_room_rules.py.
    test('the role', () {
      String role(int legacy, int? acl) => LoginReply('', ok: true, legacy: legacy, acl: acl).roomRole;
      for (final (acl, r) in [
        (3, 'admin'), (2, 'read_write'), (1, 'read_only'), (0, 'guest'), (0x83, 'admin'), (0x40, 'guest'), (0xFE, 'read_write'),
      ]) {
        expect(role(1, acl), r);
      }
      expect([for (final l in [1, 2, 0]) role(l, null)], ['admin', 'guest', 'read_write']);
      expect([for (final r in ['admin', 'read_write', 'read_only', 'guest', null, 'bogus']) NodeRole.canPost(r)],
          [true, true, true, false, false, false]);
    });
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
