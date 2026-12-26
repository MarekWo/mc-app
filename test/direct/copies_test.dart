// The copies of a message the radio heard (stage D3): matched to channel and
// direct messages, whichever comes first, and shown with their routes.
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/engine/heard_packets.dart';
import 'package:mc_app/features/direct/engine/radio_engine.dart';
import 'package:mc_protocol/mc_protocol.dart'
    show Cmd, DirectMessage, MeshPacket, PathLen, PayloadType, Push, channelTextPayload, hashtagChannelKey, packetHash;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

/// An address where another radio may answer later.
class _Swap extends SimTransport {
  _Swap(this._at) : super(_at());
  final SimRadio Function() _at;
  @override
  SimRadio get radio => _at();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('with the simulated radio', () {
    late SimRadio radio;
    late Phone phone;
    late LogLines log;

    setUp(() {
      radio = newRadio();
      phone = Phone(radio);
      Log.sink = log = LogLines();
    });
    tearDown(() async {
      await phone.dispose();
      Log.sink = null;
      log.check();
    });

    Future<void> connect() async {
      phone.startService();
      await phone.openApp();
      await phone.live();
    }

    Future<ChatMessage> withCopies(String conv, int n) async =>
        (await phone.messages(conv, (m) => m.isNotEmpty && m.last.echoes == n)).last;

    /// One more copy of a channel text, by another way.
    void again(String text, int ts, List<int> path, {int hashSize = 1, double snr = 1}) => radio.hearPacket(
        PayloadType.grpTxt, channelTextPayload(hashtagChannelKey('#test'), ts, text),
        path: path, hashSize: hashSize, snr: snr);

    test('a channel message: the copy that came before it and those after', () async {
      await connect();
      radio.receiveChannel(0, 'Ola: hello', senderTs: 5000, pathLen: 0x42, snr: 7.5);
      await withCopies(testChannel, 1);
      again('Ola: hello', 5000, [1, 2, 3], hashSize: 3, snr: -4.25);
      again('Ola: hello', 5001, [9]); // another packet
      final m = await withCopies(testChannel, 2);
      final d = await phone.app.messageDetails(m.id);
      expect([for (final e in d.echoes) (e.path, e.hashSize, e.hops, e.snr, e.rssi)],
          [('a0a1a2a3', 2, 2, 7.5, -90), ('010203', 3, 1, -4.25, -90)]);
      expect((d.noCopies, d.senderTs, d.message.echoes), (null, 5000, 2));
      expect(await phone.app.echoes(m.id), hasLength(2));
      // The packet is kept as first heard.
      final raw = MeshPacket.parse((await phone.backend.db.message(int.parse(m.id.substring(3))))!.rawPacket!)!;
      expect((raw.hash, raw.pathLen.hops), (m.packetHash, 2));
    });

    test('copies go on after a restart of the service', () async {
      await connect();
      radio.receiveChannel(0, 'Ola: hello', senderTs: 5000);
      await withCopies(testChannel, 1);
      await phone.stopService();
      phone.startService();
      await until(() => phone.service!.engine.link == EngineLink.live);
      again('Ola: hello', 5000, [7]);
      await withCopies(testChannel, 2);
    });

    test('a packet heard right before the link is lost waits for its message', () async {
      await connect();
      radio.ignore = (f) => f[0] == Cmd.syncNextMessage;
      radio.receiveChannel(0, 'Ola: hello', senderTs: 5000);
      await until(() => radio.commands.last == Cmd.syncNextMessage);
      radio.dropLink();
      radio.ignore = null;
      await withCopies(testChannel, 1);
    });

    test('an own message: the repeaters that repeated it, also before the answer', () async {
      await connect();
      radio.lose = (f) {
        // The echo overtakes the radio's OK.
        if (f[0] == 0 && radio.sent.isNotEmpty) {
          radio.lose = null;
          radio.echoOwn(path: [0xA1]);
        }
        return false;
      };
      await phone.app.send(testChannel, 'hello all');
      await withCopies(testChannel, 1);
      radio.echoOwn(path: [0xB2, 0xA1], snr: 2);
      final m = await withCopies(testChannel, 2);
      expect((m.own, m.snr), (true, null));
      expect([for (final e in await phone.app.echoes(m.id)) e.path], ['a1', 'b2a1']);
    });

    test('a direct message: told by its sender, way and SNR', () async {
      await connect();
      final mine = [0xab, 0xa1, 1, 2, 3], other = [0xab, 0xb2, 9, 9, 9];
      radio.hearPacket(PayloadType.txtMsg, other, path: [0xA0], snr: 5);
      radio.receiveDirect(alice, 'hello', pathLen: 0x01, packet: mine);
      await withCopies('d:$alice', 1);
      radio.hearPacket(PayloadType.txtMsg, mine, path: [5, 6], snr: -3, rssi: -110);
      final m = await withCopies('d:$alice', 2);
      expect((m.rssi, m.packetHash), (-90, packetHash(PayloadType.txtMsg, mine)));
      expect([for (final e in await phone.app.echoes(m.id)) (e.path, e.rssi)], [('a0', -90), ('0506', -110)]);

      // Not reported: nothing is claimed.
      radio.receiveDirect(alice, 'hello again', pathLen: 0x01);
      final l = await phone.messages('d:$alice', (m) => m.length == 2);
      expect((l.last.echoes, l.last.rssi, l.last.packetHash), (null, null, null));
    });

    test('a direct message by a direct route: the size of a hash is not known, and not claimed', () async {
      await connect();
      radio.receiveDirect(alice, 'near'); // 0xFF
      radio.receiveDirect(alice, 'far', pathLen: 0x81); // one hop of 3 bytes
      final l = await phone.messages('d:$alice', (m) => m.length == 2);
      expect([for (final m in l) (m.text, m.hops, m.hashSize)], [('near', 0, null), ('far', 1, 3)]);
    });

    test('a write that fails once: the direct message keeps its own packet', () async {
      await connect();
      final db = phone.backend.db;
      await db.customStatement("CREATE TRIGGER broken BEFORE INSERT ON messages BEGIN SELECT RAISE(ABORT, 'x'); END");
      radio.receiveDirect(alice, 'hello', pathLen: 0x01, packet: [0xab, 0xa1, 1]);
      await until(() => log.lines.any((l) => l.contains('write_failed')));
      await db.customStatement('DROP TRIGGER broken');
      final m = await withCopies('d:$alice', 1);
      expect(m.packetHash, packetHash(PayloadType.txtMsg, [0xab, 0xa1, 1]));
    });

    test('a direct message that waited in the radio does not take the packet of a new one', () async {
      radio.receiveDirect(alice, 'hello old', pathLen: 0x01);
      radio.ignore = (f) {
        if (f[0] == Cmd.getChannel) {
          radio.ignore = null;
          radio.receiveDirect(alice, 'hello new', pathLen: 0x01, packet: [0xab, 0xa1, 1]);
        }
        return false;
      };
      await connect();
      final l = await phone.messages('d:$alice', (m) => m.length == 2);
      await Future<void>.delayed(copiesDelay * 1.5);
      expect([for (final m in l) (await phone.app.echoes(m.id)).length], [0, 0]);
    });

    test('what another radio at the address heard is not taken', () async {
      var at = SimRadio(publicKey: 'cd' * 32)..addChannel(0, '#test');
      final wrong = at;
      wrong.ignore = (f) {
        if (f[0] == Cmd.appStart) wrong.receiveChannel(0, 'Ola: hello', senderTs: 5000);
        return false;
      };
      phone.startService(transport: () => _Swap(() => at));
      await phone.openApp();
      await until(() => phone.service!.engine.link == EngineLink.wrongRadio);
      radio.receiveChannel(0, 'Ola: hello', senderTs: 5000);
      at = radio;
      phone.service!.engine.kick('test');
      await phone.live();
      final m = (await phone.messages(testChannel, (m) => m.length == 1)).single;
      await Future<void>.delayed(copiesDelay * 1.5);
      expect(await phone.app.echoes(m.id), isEmpty);
    });

    test('no copies: says why', () async {
      radio.receiveChannel(0, 'Ola: hello'); // the phone is away
      await connect();
      var m = (await phone.messages(testChannel, (m) => m.length == 1)).last;
      expect((m.echoes, (await phone.app.messageDetails(m.id)).noCopies), (0, NoCopies.missed));

      radio.receiveChannel(0, 'Ola: ${'x' * 155}');
      m = (await phone.messages(testChannel, (m) => m.length == 2)).last;
      expect((await phone.app.messageDetails(m.id)).noCopies, NoCopies.tooLong);

      await phone.app.send(testChannel, 'hello');
      m = (await phone.messages(testChannel, (m) => m.length == 3)).last;
      expect((await phone.app.messageDetails(m.id)).noCopies, isNull);
      await phone.app.send(testChannel, 'y' * 150);
      m = (await phone.messages(testChannel, (m) => m.length == 4)).last;
      expect((await phone.app.messageDetails(m.id)).noCopies, NoCopies.tooLong);
    });

    test('bytes that are no packet, and packets of others, change nothing', () async {
      await connect();
      radio.push([Push.logRx, 0, 0, 0xFF]);
      radio.push([Push.logRx, 0, 0, 0x15, 0xFF, 1, 2]);
      radio.hearPacket(PayloadType.txtMsg, [0x11, 0xa1, 1, 2], snr: 5);
      radio.hearPacket(PayloadType.advert, List.filled(100, 1));
      radio.receiveChannel(0, 'Ola: hello');
      await withCopies(testChannel, 1);
      expect(log.lines.join(), isNot(contains('frame_failed')));
    });
  });

  group('direct messages and their packets', () {
    final from = 'a1' * 6;
    HeardPacket heard(int at, {int id = 1, int route = 1, int len = 0, double snr = 5, int src = 0xa1}) => HeardPacket(
        MeshPacket.parse(Uint8List.fromList(
            [(PayloadType.txtMsg << 2) | route, len, ...List.filled(PathLen.of(len).byteLength, 7), 0xab, src, id, 0]))!,
        at: at, snr: snr, rssi: -80);
    DirectMessage dm({int len = 0, double? snr = 5}) =>
        DirectMessage(senderPrefix: from, snr: snr, pathLen: PathLen.of(len), txtType: 0, senderTs: 1, text: 'x');
    late HeardPackets air;
    setUp(() => air = HeardPackets('ab' * 32));

    test('the oldest one that fits, each only once', () {
      final a = heard(100, id: 1), b = heard(101, id: 2);
      air..add(a)..add(b)..add(heard(102, id: 3, src: 0xb2));
      expect(air.takeDirect(dm(), 103), same(a));
      expect(air.takeDirect(dm(), 103), same(b));
      expect(air.takeDirect(dm(), 103), isNull);
      // A later copy of a message already matched is no candidate either.
      air.add(heard(104, id: 2));
      expect(air.takeDirect(dm(), 104), isNull);
    });

    test('another way, SNR or time does not fit', () {
      air.add(heard(100, len: 0x41));
      expect(air.takeDirect(dm(len: 0x01), 100), isNull);
      expect(air.takeDirect(dm(len: 0x41, snr: 5.25), 100), isNull);
      expect(air.takeDirect(dm(len: 0x41, snr: null), 100), isNull);
      expect(air.takeDirect(dm(len: 0xFF), 100), isNull);
      expect(air.takeDirect(dm(len: 0x41), 131), isNull);
      expect(air.takeDirect(dm(len: 0x41), 130), isNotNull);
      air.add(heard(200, id: 5, route: 2));
      expect(air.takeDirect(dm(), 200), isNull);
      expect(air.takeDirect(dm(len: 0xFF), 200), isNotNull);
    });

    test('after a lost link nothing is guessed; what is old goes', () {
      air..add(heard(100))..linkLost();
      expect(air.takeDirect(dm(), 100), isNull);
      final h = heard(200);
      air.add(h);
      // Already told: its copies are still to be stored.
      expect(air.takeDirect(dm(), 200), same(h));
      air.linkLost();
      expect(air.copiesOf(h.packet.hash), hasLength(1));
      air.add(heard(200 + HeardPackets.keepFor + 1, id: 9));
      expect(air.copiesOf(h.packet.hash), isEmpty);
      for (var i = 0; i < HeardPackets.max + 50; i++) {
        air.add(heard(900));
      }
      expect(air.copiesOf(h.packet.hash).length, lessThanOrEqualTo(HeardPackets.max));
    });
  });
}
