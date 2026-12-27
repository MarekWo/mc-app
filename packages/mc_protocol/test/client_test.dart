import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:mc_protocol/mc_protocol.dart';
import 'package:mc_protocol/tcp.dart';
import 'package:mc_protocol/testing.dart';
import 'package:test/test.dart';

final alice = RadioContact(publicKey: 'a1' * 32, name: 'Alice', type: 1, lastMod: 100);

/// The value or the error of [f], kept for a look later (fake time).
void keep(Future<Object?> f, void Function(Object?) to) => f.then<void>(to, onError: (Object e) => to(e));

class Rig {
  Rig({SimRadio? radio, int? mtu, bool readBackWorks = true}) : radio = radio ?? SimRadio() {
    transport = SimTransport(this.radio, mtu: mtu, readBackWorks: readBackWorks);
    client = RadioClient(transport,
        onFrame: pushed.add, onUp: () => ups++, onDown: downs.add, log: (e, [f = const {}]) => logs.add('$e $f'));
  }
  final SimRadio radio;
  late final SimTransport transport;
  late final RadioClient client;
  final pushed = <RadioFrame>[];
  final downs = <String>[];
  final logs = <String>[];
  int ups = 0;
}

void main() {
  test('session start; the PIN never leaves the frame', () async {
    final r = Rig();
    await r.client.start();
    final s = await r.client.run(Commands.appStart('mc-app'));
    expect((s.publicKey, s.name, s.freqKhz, s.sf), ('ab' * 32, 'Sim', 869618, 8));
    expect(s.lat, closeTo(50.1, 1e-6));
    final d = await r.client.run(Commands.deviceQuery());
    expect((d.protocol, d.model, d.version, d.maxChannels, d.maxContacts), (14, 'Simulated', 'v1.19.0', 8, 350));
    expect(r.radio.appVersion, 3);
    expect('$d ${r.logs}', isNot(contains('${SimRadio.blePin}')));
    await r.client.stop();
  });

  test('messages queued before DEVICE_QUERY come in the old format, later ones in the new', () async {
    final r = Rig();
    r.radio.addChannel(0, '#test');
    r.radio.receiveChannel(0, 'A: old');
    await r.client.start();
    await r.client.run(Commands.deviceQuery());
    r.radio.receiveChannel(0, 'A: new');
    final a = await r.client.run(Commands.syncNext()) as ChannelMessage;
    final b = await r.client.run(Commands.syncNext()) as ChannelMessage;
    expect((a.text, a.snr, b.text, b.snr), ('A: old', null, 'A: new', 5.0));
    expect(await r.client.run(Commands.syncNext()), isA<NoMoreMessages>());
    await r.client.stop();
  });

  test('a full queue drops the oldest channel message, and a new one only when there is none', () {
    final radio = SimRadio(queueSize: 3)..addChannel(0, '#t');
    radio.receiveDirect(alice.publicKey, 'dm1');
    radio.receiveChannel(0, 'A: c1');
    radio.receiveChannel(0, 'A: c2');
    radio.receiveDirect(alice.publicKey, 'dm2');
    radio.receiveDirect(alice.publicKey, 'dm3');
    radio.receiveDirect(alice.publicKey, 'dm4');
    expect([for (final q in radio.queue) (RadioFrame.parse(q) as TextMessage).text], ['dm1', 'dm2', 'dm3']);
  });

  test('one command at a time, in order', () async {
    final r = Rig();
    await r.client.start();
    final all = await Future.wait([
      r.client.run(Commands.getTime()),
      r.client.run(Commands.battery()),
      r.client.run(Commands.getTime()),
      r.client.run(Commands.coreStats()),
    ]);
    expect(all.map((f) => f.runtimeType), [DeviceTime, BatteryInfo, DeviceTime, CoreStats]);
    await r.client.stop();
  });

  test('a refusal is an error with its code and nothing was done', () async {
    final r = Rig();
    await r.client.start();
    await expectLater(r.client.run(Commands.sendDirect('ff' * 32, 1, 'x')),
        throwsA(isA<RadioRefused>().having((e) => e.code, 'code', ErrCode.notFound).having((e) => e.maybeDone, 'maybeDone', false)));
    await r.client.stop();
  });

  test('a late OK is not taken for the next command\'s', () {
    fakeAsync((t) {
      final r = Rig();
      r.radio.addChannel(0, '#t');
      r.client.start();
      Uint8List? late;
      r.radio.lose = (f) {
        if (f[0] != Resp.ok || late != null) return false;
        late = f;
        return true;
      };
      Object? first;
      Object? second;
      keep(r.client.run(Commands.sendChannel(0, 1, 'one')), (v) => first = v);
      t.elapse(const Duration(milliseconds: 4999));
      keep(r.client.run(Commands.sendChannel(99, 2, 'refused')), (v) => second = v);
      // The barrier goes out; the lost OK shows up before its answer.
      r.radio.ignore = (f) => f[0] == Cmd.getDeviceTime;
      t.elapse(const Duration(milliseconds: 10));
      expect(first, isA<CommandTimeout>());
      r.radio.push(late!);
      t.elapse(const Duration(milliseconds: 10));
      expect(second, isNull);
      r.radio.ignore = null;
      t.elapse(const Duration(seconds: 6));
      expect(second, isA<RadioRefused>());
      r.client.stop();
    });
  });

  test('a message that comes after its command gave up is still delivered', () {
    fakeAsync((t) {
      final r = Rig();
      r.radio.addChannel(0, '#t');
      r.client.start();
      t.flushTimers();
      Uint8List? held;
      r.radio.lose = (f) {
        if (f[0] != Resp.channelMsg) return false;
        held = f;
        return true;
      };
      r.radio.receiveChannel(0, 'A: late');
      Object? result;
      keep(r.client.run(Commands.syncNext()), (v) => result = v);
      t.elapse(const Duration(seconds: 6));
      expect(result, isA<CommandTimeout>());
      r.radio.lose = null;
      r.radio.push(held!);
      t.elapse(const Duration(milliseconds: 10));
      expect(r.pushed.whereType<ChannelMessage>().single.text, 'A: late');
      r.client.stop();
    });
  });

  test('a radio that stops answering gets its link reset', () {
    fakeAsync((t) {
      final r = Rig();
      r.client.start();
      r.radio.ignore = (_) => true;
      r.client.run(Commands.getTime()).ignore();
      t.elapse(const Duration(seconds: 25));
      expect(r.transport.resets, 1);
      expect(r.ups, 2);
      r.radio.ignore = null;
      Object? ok;
      r.client.run(Commands.getTime()).then((v) => ok = v);
      t.elapse(const Duration(seconds: 1));
      expect(ok, isA<DeviceTime>());
      r.client.stop();
    });
  });

  test('a lost link ends what runs and what waits, and says which may have been done', () async {
    final r = Rig();
    r.radio.ignore = (_) => true;
    r.radio.addChannel(0, '#t');
    await r.client.start();
    final a = r.client.run(Commands.sendChannel(0, 1, 'x'));
    final b = r.client.run(Commands.sendChannel(0, 2, 'y'));
    final ea = expectLater(a, throwsA(isA<LinkDown>().having((e) => e.maybeDone, 'maybeDone', true)));
    final eb = expectLater(b, throwsA(isA<LinkDown>().having((e) => e.maybeDone, 'maybeDone', false)));
    r.radio.dropLink();
    await ea;
    await eb;
    await expectLater(r.client.run(Commands.getTime()), throwsA(isA<LinkDown>()));
    await r.client.stop();
  });

  test('unknown frames are noted and change nothing', () async {
    final r = Rig();
    await r.client.start();
    final t = r.client.run(Commands.getTime());
    r.radio.push([0x9E, 1, 2, 3]);
    r.radio.push([99]);
    expect(await t, isA<DeviceTime>());
    await r.client.run(Commands.battery());
    expect(r.logs.where((l) => l.startsWith('unknown_frame')), hasLength(2));
    await r.client.stop();
  });

  group('contacts', () {
    SimRadio many() {
      final radio = SimRadio()..addChannel(0, '#t');
      for (var i = 0; i < 50; i++) {
        radio.addContact(RadioContact(
            publicKey: i.toRadixString(16).padLeft(64, '0'), name: 'N$i', type: 2, lastMod: 100 + i, outPathLen: const PathLen(2, 2), path: 'a1b2c3d4'));
      }
      return radio;
    }

    test('listed while other commands go on; get_contact waits', () async {
      final r = Rig(radio: many());
      await r.client.start();
      final got = <RadioContact>[];
      var listed = false;
      final list = r.client.listContacts(0, got.add).then((l) {
        listed = true;
        return l;
      });
      await r.client.run(Commands.sendChannel(0, 1, 'meanwhile'));
      expect(listed, isFalse);
      final one = await r.client.run(Commands.getContact(got.isEmpty ? '0'.padLeft(64, '0') : got.first.publicKey));
      expect(listed, isTrue);
      expect(one.contact.name, 'N0');
      final l = await list;
      expect((l.total, l.received, l.lastMod, got.length), (50, 50, 149, 50));
      expect((got[3].path, got[3].outPathLen!.hops), ('a1b2c3d4', 2));
      final changed = <String>[];
      final l2 = await r.client.listContacts(147, (c) => changed.add(c.name));
      expect((l2.total, l2.received), (50, 2));
      expect(changed, ['N48', 'N49']);
      await r.client.stop();
    });

    test('a lost contact frame shows in the count, a lost end ends by silence', () {
      fakeAsync((t) {
        final r = Rig(radio: many());
        r.client.start();
        var n = 0;
        r.radio.lose = (f) => f[0] == Resp.contact && ++n == 7;
        ContactListing? l;
        r.client.listContacts(0, (_) {}).then((v) => l = v);
        t.elapse(const Duration(seconds: 1));
        expect((l!.total, l!.received), (50, 49));
        r.radio.lose = (f) => f[0] == Resp.endOfContacts;
        Object? e;
        keep(r.client.listContacts(0, (_) {}), (x) => e = x);
        t.elapse(const Duration(seconds: 12));
        expect(e, isA<CommandTimeout>());
        r.client.stop();
      });
    });
  });

  group('cut BLE frames', () {
    final text = 'x' * 158 + 'ś'; // a DM frame of 176 bytes

    Future<DirectMessage> receive({required bool readBack}) async {
      final r = Rig(mtu: 176, readBackWorks: readBack);
      await r.client.start();
      await r.client.run(Commands.deviceQuery());
      r.radio.receiveDirect(alice.publicKey, text);
      final m = await r.client.run(Commands.syncNext()) as DirectMessage;
      await r.client.stop();
      return m;
    }

    test('read back whole', () async {
      final m = await receive(readBack: true);
      expect((m.text, m.cut), (text, false));
    });
    test('marked when it cannot be', () async {
      final m = await receive(readBack: false);
      expect((m.text, m.cut), ('x' * 157, true));
    });
    test('another frame in the characteristic is not mixed in; the order stays', () async {
      final out = <(int, bool)>[];
      final read = Completer<Uint8List>();
      final g = CutFrameGuard(readBack: () => read.future, deliver: (f, {required cut}) => out.add((f.length, cut)))..limit = 173;
      g.add(Uint8List(173)..[0] = 1);
      g.add(Uint8List(5));
      expect(out, isEmpty);
      read.complete(Uint8List(176)..[0] = 2);
      await Future<void>.delayed(Duration.zero);
      expect(out, [(173, true), (5, false)]);
    });
    test('a lost link delivers what waited', () {
      final out = <(int, bool)>[];
      final g = CutFrameGuard(readBack: () => Completer<Uint8List>().future, deliver: (f, {required cut}) => out.add((f.length, cut)))..limit = 173;
      g.add(Uint8List(173));
      g.add(Uint8List(5));
      g.flush();
      expect(out, [(173, true), (5, false)]);
    });
  });

  test('one client: a new one takes the radio', () async {
    final a = Rig();
    await a.client.start();
    final b = Rig(radio: a.radio);
    await b.client.start();
    expect(a.downs, ['replaced']);
    expect((a.client.isUp, b.client.isUp), (false, true));
    await b.client.stop();
    await a.client.stop();
  });

  test('a direct message is acknowledged with the code the radio announced', () async {
    final r = Rig();
    r.radio.addContact(alice);
    await r.client.start();
    final s = await r.client.run(Commands.sendDirect(alice.publicKey, 1700000000, 'hej'));
    expect(s.ack, expectedAck(fromHex(r.radio.publicKey), 1700000000, 0, 'hej'));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(r.pushed.whereType<SendConfirmed>().single.ack, s.ack);
    await r.client.stop();
  });

  test('TCP: frames both ways, reconnects by itself, stops', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final peers = <Socket>[];
    server.listen((s) {
      peers.add(s);
      s.listen((d) {
        // GET_DEVICE_TIME as '<' 1 0 5
        if (d.length == 4 && d[3] == 5) s.add(encodeSerial(Uint8List.fromList([9, 1, 0, 0, 0]), marker: radioToApp));
      }, onError: (_) {});
      s.done.ignore();
    });
    var ups = 0;
    final up = StreamController<void>.broadcast();
    final c = RadioClient(TcpTransport(host: '127.0.0.1', port: server.port), onFrame: (_) {}, onUp: () {
      ups++;
      up.add(null);
    });
    final first = up.stream.first;
    await c.start();
    await first;
    expect((await c.run(Commands.getTime())).seconds, 1);
    final again = up.stream.first;
    peers.first.destroy();
    await again.timeout(const Duration(seconds: 5));
    expect(ups, 2);
    expect((await c.run(Commands.getTime())).seconds, 1);
    await c.stop();
    expect(c.isUp, isFalse);
    await server.close();
  });

  test('TCP: a link that others keep taking over is given up more and more, and said so', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final at = <Duration>[];
    final sw = Stopwatch()..start();
    server.listen((s) {
      at.add(sw.elapsed);
      s.done.ignore();
      s.destroy();
    });
    final stuck = Completer<LinkTrouble>();
    final c = RadioClient(TcpTransport(host: '127.0.0.1', port: server.port), onFrame: (_) {}, onStuck: (t) {
      if (!stuck.isCompleted) stuck.complete(t);
    });
    await c.start();
    expect(await stuck.future.timeout(const Duration(seconds: 10)), LinkTrouble.inUse);
    expect(at, hasLength(3));
    expect(at[2] - at[1], greaterThan(const Duration(milliseconds: 1800)));
    await c.stop();
    await server.close();
  });

  test('TCP: nobody at the address is said', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    await server.close();
    final stuck = Completer<LinkTrouble>();
    final c = RadioClient(TcpTransport(host: '127.0.0.1', port: port), onFrame: (_) {}, onStuck: (t) {
      if (!stuck.isCompleted) stuck.complete(t);
    });
    await c.start();
    expect(await stuck.future.timeout(const Duration(seconds: 12)), LinkTrouble.unreachable);
    await c.stop();
  });

  group('signing', () {
    final text = List.generate(250, (i) => i);

    test('in parts, with nothing of the others in between', () async {
      final r = Rig()..radio.addContact(alice);
      r.radio.contactEvery = const Duration(milliseconds: 30);
      Uint8List? got;
      r.radio.signer = (d) {
        got = d;
        return List.filled(64, 7);
      };
      await r.client.start();
      // get_contact waits for the listing, which ends somewhere in the unit.
      final all = [
        r.client.listContacts(0, (_) {}),
        r.client.run(Commands.getContact(alice.publicKey)),
        r.client.sign(text),
        r.client.run(Commands.getTime()),
        r.client.sign([1]),
      ];
      expect(await all[2], List.filled(64, 7));
      expect(got, text);
      await Future.wait(all);
      expect(got, [1]);
      final c = r.radio.commands, at = c.indexOf(Cmd.signStart);
      expect(c.sublist(at, at + 5), [Cmd.signStart, Cmd.signData, Cmd.signData, Cmd.signData, Cmd.signFinish]);
      expect(c.where((x) => x == Cmd.signStart), hasLength(2));
      await r.client.stop();
    });

    test('a refusal ends the unit; the others go on', () async {
      final r = Rig();
      await r.client.start();
      await expectLater(r.client.run(Commands.sign([1])[1]),
          throwsA(isA<RadioRefused>().having((e) => e.code, 'code', ErrCode.badState)));
      r.radio.commands.clear();
      r.radio.unsupported.add(Cmd.signStart);
      final signed = expectLater(r.client.sign(text), throwsA(isA<RadioRefused>()));
      final time = r.client.run(Commands.getTime());
      await signed;
      await time;
      expect(r.radio.commands, [Cmd.signStart, Cmd.getDeviceTime]);
      r.radio.unsupported.clear();
      await expectLater(r.client.sign(List.filled(maxSignData + 1, 0)),
          throwsA(isA<RadioRefused>().having((e) => e.code, 'code', ErrCode.tableFull)));
      expect(await r.client.sign(text), hasLength(64));
      await r.client.stop();
    });

    test('a lost answer or a lost link ends the unit, and the next one works', () {
      fakeAsync((async) {
        final r = Rig();
        r.client.start();
        async.flushTimers();
        Object? got;
        r.radio.lose = (f) => f[0] == Resp.ok;
        keep(r.client.sign(text), (v) => got = v);
        async.elapse(const Duration(seconds: 6));
        expect(got, isA<CommandTimeout>().having((e) => e.command, 'command', 'sign_data'));
        expect(r.radio.commands, isNot(contains(Cmd.signFinish)));

        r.radio.lose = null;
        r.radio.ignore = (f) => f[0] == Cmd.signFinish;
        keep(r.client.sign(text), (v) => got = v);
        async.elapse(const Duration(seconds: 1));
        r.radio.reboot();
        async.elapse(const Duration(seconds: 1));
        expect(got, isA<LinkDown>());
        r.radio.ignore = null;
        keep(r.client.sign(text), (v) => got = v);
        async.elapse(const Duration(seconds: 20));
        expect(got, hasLength(64));
        r.client.stop();
        async.flushTimers();
      });
    });

    test('without a link nothing is sent', () async {
      await expectLater(Rig().client.sign(text), throwsA(isA<LinkDown>()));
    });
  });

  group('contacts and channels', () {
    late Rig r;
    setUp(() async {
      r = Rig();
      await r.client.start();
    });
    tearDown(() => r.client.stop());

    test('a contact is stored whole: name cut between characters, flags, path, position', () async {
      const c = RadioContact(
          publicKey: '', name: '', type: 1); // shows that copyWith keeps the rest
      expect(c.copyWith(flags: 3).type, 1);
      final x = RadioContact(
          publicKey: 'c3' * 32, name: 'Zażółć gęślą jaźń ąąą', type: 2, flags: 5,
          outPathLen: const PathLen(2, 2), path: 'a1a2b1b2', lastAdvert: 77, lat: 50.5, lon: -19.25);
      await r.client.run(Commands.putContact(x));
      final back = (await r.client.run(Commands.getContact(x.publicKey))).contact;
      expect(utf8.encode(back.name).length, lessThanOrEqualTo(31));
      expect(x.name, startsWith(back.name));
      expect((back.type, back.flags, back.path, back.outPathLen!.hops, back.outPathLen!.hashSize, back.lastAdvert),
          (2, 5, 'a1a2b1b2', 2, 2, 77));
      expect((back.lat, back.lon), (50.5, -19.25));
      await r.client.run(Commands.resetPath(x.publicKey));
      expect((await r.client.run(Commands.getContact(x.publicKey))).contact.outPathLen, isNull);
      await r.client.run(Commands.shareContact(x.publicKey));
      expect(r.radio.shared, [x.publicKey]);
      await r.client.run(Commands.removeContact(x.publicKey));
      await expectLater(r.client.run(Commands.removeContact(x.publicKey)),
          throwsA(isA<RadioRefused>().having((e) => e.code, 'code', ErrCode.notFound)));
    });

    test('a direct neighbour has a path of no hops, not "none"', () async {
      await r.client.run(Commands.putContact(alice.copyWith(outPathLen: const PathLen(0, 1), path: '')));
      final c = (await r.client.run(Commands.getContact(alice.publicKey))).contact;
      expect(c.outPathLen?.hops, 0);
    });

    test('a channel is written, read back and removed', () async {
      final key = List.generate(16, (i) => i + 1);
      await r.client.run(Commands.setChannel(3, 'Ekipa', key));
      final c = await r.client.run(Commands.getChannel(3));
      expect(c.name, 'Ekipa');
      expect(c.secret, key);
      await r.client.run(Commands.setChannel(3, '', Uint8List(16)));
      expect((await r.client.run(Commands.getChannel(3))).isEmpty, isTrue);
    });

    test('every setting of the radio is written and told back', () async {
      Future<SelfInfo> self() => r.client.run(Commands.appStart('x'));
      Future<DeviceInfo> device() => r.client.run(Commands.deviceQuery());
      await r.client.run(Commands.setName('Zażółć gęślą jaźń ąąą'));
      await r.client.run(Commands.setPosition(-33.868820, 151.209290));
      await r.client.run(Commands.setTxPower(-3));
      await r.client.run(Commands.setOther(manualAdd: 1, telemetry: 0x24, advertLocation: 1, multiAcks: 1));
      final s = await self();
      expect(utf8.encode(s.name).length, lessThanOrEqualTo(31));
      expect('Zażółć gęślą jaźń ąąą', startsWith(s.name));
      expect((s.lat, s.lon), (-33.868820, 151.209290));
      expect((s.txPower, s.maxTxPower, s.manualAdd, s.telemetry, s.advertLocation, s.multiAcks), (-3, 22, 1, 0x24, 1, 1));
      // The first parameter alone leaves the others.
      await r.client.run(Commands.setManualAdd(0));
      expect(((await self()).manualAdd, (await self()).telemetry), (0, 0x24));

      await r.client.run(Commands.setPathHashSize(3));
      await r.client.run(Commands.setPin(0));
      final d = await device();
      expect((d.pathHashSize, d.clientRepeat, d.hasOwnPin), (3, false, false));
      await expectLater(r.client.run(Commands.setPin(99)), throwsA(isA<RadioRefused>()));
      await expectLater(r.client.run(Commands.setTxPower(30)), throwsA(isA<RadioRefused>()));
    });

    test('radio parameters: client repeat goes off when it is not said', () async {
      r.radio.clientRepeat = true;
      await r.client.run(Commands.setRadioParams(freqKhz: 869495, bwHz: 62500, sf: 7, cr: 5, repeat: true));
      expect((r.radio.freqKhz, r.radio.sf, r.radio.cr, r.radio.clientRepeat), (869495, 7, 5, true));
      await expectLater(
          r.client.run(Commands.setRadioParams(freqKhz: 869618, bwHz: 62500, sf: 7, cr: 5, repeat: true)),
          throwsA(isA<RadioRefused>()));
      await r.client.run(Commands.setRadioParams(freqKhz: 869618, bwHz: 250000, sf: 7, cr: 5));
      expect((r.radio.bwHz, r.radio.clientRepeat), (250000, false));
    });

    test('the clock goes forward only', () async {
      final now = r.radio.clock();
      await r.client.run(Commands.setTime(now + 1000));
      expect((await r.client.run(Commands.getTime())).seconds, inInclusiveRange(now + 1000, now + 1003));
      await expectLater(r.client.run(Commands.setTime(now)), throwsA(isA<RadioRefused>()));
    });

    test('statistics, own telemetry, adverts, reboot', () async {
      final c = await r.client.run(Commands.coreStats());
      expect((c.batteryMv, c.errors, c.queue), (0x1010, 0, 0));
      final s = await r.client.run(Commands.radioStats());
      expect((s.noiseFloor, s.lastRssi, s.lastSnr, s.txAirS, s.rxAirS), (-110, -90, 5.5, 60, 300));
      final p = await r.client.run(Commands.packetStats());
      expect((p.received, p.sent, p.sentFlood, p.sentDirect, p.receivedFlood, p.receivedDirect, p.receiveErrors),
          (10, 20, 30, 40, 50, 60, 70));
      final b = await r.client.run(Commands.battery());
      expect((b.usedKb, b.totalKb), (1, 100));
      final t = await r.client.run(Commands.ownTelemetry());
      expect(t.keyPrefix, 'ab' * 6);
      expect([for (final v in decodeLpp(t.lpp)) (v.channel, v.type, v.value)], [(1, 'voltage', 4.1), (1, 'temperature', 21.5)]);
      await r.client.run(Commands.sendAdvert(flood: false));
      await r.client.run(Commands.sendAdvert(flood: true));
      expect(r.radio.adverts, [false, true]);
      await expectLater(r.client.run(Commands.reboot()),
          throwsA(isA<LinkDown>().having((e) => e.maybeDone, 'maybeDone', isTrue)));
      expect(r.radio.reboots, 1);
    });

    test('regions, and a packet sent as it is', () async {
      final key = regionKey('pl');
      await r.client.run(Commands.setFloodScope(key));
      expect(r.radio.scope, key);
      await r.client.run(Commands.clearFloodScope());
      expect(r.radio.scope, isNull);
      expect((await r.client.run(Commands.getDefaultScope())).name, isNull);
      await r.client.run(Commands.setDefaultScope('a' * 30, key));
      final d = await r.client.run(Commands.getDefaultScope());
      expect(d.name, 'a' * 30);
      expect(d.key, key);
      expect('$d', isNot(contains('aaa')));
      await r.client.run(Commands.setDefaultScope(null));
      expect(r.radio.defaultScope, isNull);
      final p = MeshPacket.channelText(channelTextPayload(hashtagChannelKey('#test'), 1, 'x'), scopeKey: key).toBytes();
      await r.client.run(Commands.sendRaw(p));
      expect(r.radio.rawSent.single, p);
    });

    test('the rules for new nodes, and a signed advert taken in', () async {
      await r.client.run(Commands.setManualAdd(1));
      await r.client.run(Commands.setAutoAdd(AutoAddBit.repeater, 2));
      final a = await r.client.run(Commands.getAutoAdd());
      expect((a.config, a.maxHops), (AutoAddBit.repeater, 2));
      expect((await r.client.run(Commands.appStart('x'))).manualAdd, 1);
      final advert = advertOf('d4' * 32, 'Przekaźnik', type: 2, lat: 50, lon: 20);
      expect(AdvertInfo.parse(advert)?.name, 'Przekaźnik');
      await r.client.run(Commands.importContact(advert));
      await pumpEventQueue();
      expect((r.pushed.last as AdvertPush).publicKey, 'd4' * 32);
      expect(r.radio.contacts['d4' * 32]?.lat, 50);
      // Another type waits; so does one from too far.
      await r.client.run(Commands.importContact(advertOf('e5' * 32, 'Ola')));
      await pumpEventQueue();
      r.radio.hear(RadioContact(publicKey: 'f6' * 32, name: 'Far', type: 2), hops: 2);
      await pumpEventQueue();
      expect(r.pushed.whereType<NewAdvertPush>().map((p) => p.contact.name), ['Ola', 'Far']);
      expect(AdvertInfo.parse(Uint8List.fromList(List.filled(40, 0x11))), isNull);
    });
  });
}
