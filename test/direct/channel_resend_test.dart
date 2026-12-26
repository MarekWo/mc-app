// Regions of channels, and the packet sent once more when no repeater was
// heard (stage D3).
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/engine/heard_packets.dart';
import 'package:mc_app/features/direct/engine/radio_engine.dart';
import 'package:mc_protocol/mc_protocol.dart'
    show Cmd, MeshPacket, PathLen, PayloadType, RadioContact, channelTextPayload, hashtagChannelKey, regionKey, transportCode;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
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

  Future<ChatMessage> send(String text) async {
    await phone.app.send(testChannel, text);
    return (await phone.messages(testChannel, (m) => m.isNotEmpty && m.last.text == text)).last;
  }

  Future<ChatMessage> inState(String state) async =>
      (await phone.messages(testChannel, (m) => m.isNotEmpty && m.last.echoState == state)).last;

  /// Runs what is due after [d], and what the checks ask the radio.
  Future<void> later(Duration d) async {
    phone.later(d);
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  const window = Duration(seconds: 16), delay = Duration(seconds: 11);

  group('nobody repeats it', () {
    test('sent once more by itself, then not heard; never a third time', () async {
      await connect();
      final m = await send('hello');
      expect((m.echoState, m.canResend, m.autoResent), ('waiting', true, false));
      expect(phone.wake.until, isNotNull);
      await later(window);
      expect(radio.rawSent, isEmpty);
      await later(delay);
      expect((await inState('resent')).autoResent, isTrue);
      // The very same packet.
      expect(MeshPacket.parse(radio.rawSent.single)!.hash, m.packetHash);
      await later(window);
      expect((await inState('failed')).autoResent, isTrue);
      await later(const Duration(minutes: 5));
      expect(radio.rawSent, hasLength(1));
      expect(phone.wake.until, isNull);
    });

    test('switched off: only said', () async {
      await connect();
      expect(await phone.app.setChannelResend(enabled: false), const ChannelResendSettings(enabled: false, delay: 10));
      await send('hello');
      await later(window);
      expect((await inState('failed')).autoResent, isFalse);
      expect(radio.rawSent, isEmpty);
    });

    test('a repeater heard after the resend, or after "not heard"', () async {
      await connect();
      await send('hello');
      await later(window);
      await later(delay);
      await inState('resent');
      radio.echoOwn(path: [0xA1]);
      expect((await inState('heard')).echoes, 1);

      await phone.app.setChannelResend(enabled: false);
      await send('hello 2');
      await later(window);
      await inState('failed');
      radio.echoOwn(path: [0xA1]);
      await inState('heard');
    });

    test('the phone slept: what the radio heard meanwhile counts, an old packet is not sent', () async {
      await connect();
      await send('hello');
      // The echo is on its way when the overdue check runs.
      const slept = Duration(minutes: 6);
      phone.ahead += slept;
      phone.serviceAhead += slept;
      radio.echoOwn(path: [0xA1]);
      phone.service!.heartbeat();
      await inState('heard');

      await send('hello 2');
      await later(const Duration(minutes: 6));
      await later(delay);
      await inState('failed');
      expect(radio.rawSent, isEmpty);
    });

    test('an old firmware refuses the resend', () async {
      radio.unsupported.addAll([Cmd.sendRawPacket, Cmd.getDefaultFloodScope]);
      await connect();
      final m = await send('hello');
      expect(await phone.app.resend(m.id), 'refused_by_radio');
      await later(window);
      await later(delay);
      expect((await inState('failed')).autoResent, isFalse);
    });
  });

  group('cannot be told', () {
    test('the link was lost: nothing is sent by itself, a late echo counts', () async {
      await connect();
      final m = await send('hello');
      radio.dropLink();
      await inState('unknown');
      expect((await phone.app.messageDetails(m.id)).noCopies, NoCopies.missed);
      await phone.live();
      await later(window);
      await later(delay);
      expect(radio.rawSent, isEmpty);
      radio.echoOwn(path: [0xA1]);
      await inState('heard');
    });

    test('a link that is dead without a sign', () async {
      phone.startService(commandTimeout: const Duration(milliseconds: 100));
      await phone.openApp();
      await phone.live();
      await send('hello');
      radio.ignore = (_) => true;
      await later(window);
      await inState('unknown');
    });

    test('the service was stopped', () async {
      await connect();
      await send('hello');
      await phone.stopService();
      phone.startService();
      await inState('unknown');
    });

    test('a packet too long to be reported is not listened for, nor sent again', () async {
      await connect();
      final m = await send('y' * 150);
      expect((m.echoState, m.canResend), ('unknown', false));
      expect((await phone.app.messageDetails(m.id)).noCopies, NoCopies.tooLong);
    });
  });

  test('a copy whose end was lost on the way to the phone', () {
    final own = channelTextPayload(hashtagChannelKey('#test'), 1, 'Marek: hello, a longer text');
    MeshPacket cut(List<int> payload, int n) =>
        MeshPacket.parse(MeshPacket.channelText(Uint8List.fromList(payload.sublist(0, n))).toBytes())!;
    expect(HeardPackets.isCutCopy(cut(own, 30), own), isTrue);
    expect(HeardPackets.isCutCopy(cut(own, 18), own), isFalse);
    expect(HeardPackets.isCutCopy(cut(channelTextPayload(hashtagChannelKey('#test'), 2, 'Marek: hello, a longer text'), 30), own), isFalse);
  });

  test('a repeater heard at once: no check goes on', () async {
    await connect();
    await send('hello');
    radio.echoOwn(path: [0xA1]);
    await inState('heard');
    expect(phone.wake.until, isNull);
    await later(window);
    await later(delay);
    expect(radio.rawSent, isEmpty);
  });

  test('sent again by hand: the automatic one is dropped', () async {
    await connect();
    final m = await send('hello');
    expect(await phone.app.resend(m.id), isNull);
    await inState('resent');
    await later(window);
    expect((await inState('failed')).autoResent, isFalse);
    expect(radio.rawSent, hasLength(1));
    radio.echoOwn(path: [0xA1]);
    await inState('heard');
    expect(await phone.app.resend(m.id), isNull);
    expect((await inState('heard')).echoes, 1);
    radio.receiveChannel(0, 'Ola: hello');
    final other = (await phone.messages(testChannel, (m) => m.length == 2)).last;
    expect((other.canResend, await phone.app.resend(other.id)), (false, 'not_resendable'));
    radio.reachable = false;
    radio.dropLink();
    await until(() => phone.service!.engine.link == EngineLink.connecting);
    expect(await phone.app.resend(m.id), 'radio_offline');
  });

  group('regions', () {
    final pl = regionKey('pl'), de = regionKey('de');

    test('set with the send and taken back; the packet and the message say so', () async {
      await connect();
      await phone.app.addRegion('pl');
      await phone.app.setChannelRegion(testChannel, 'pl');
      expect((await phone.app.channelRegion(testChannel), (await phone.app.channelInfo(testChannel)).region), ('pl', 'pl'));
      final m = await send('hello');
      expect(m.region, 'pl');
      expect(radio.sent.last.scope, pl);
      await phone.app.send('d:$alice', 'hello');
      await until(() => radio.sent.length == 2);
      expect(radio.sent.last.scope, isNull);
      expect(radio.scope, isNull);
      expect(await phone.app.resend(m.id), isNull);
      expect(MeshPacket.parse(radio.rawSent.single)!.isScopedTo(pl), isTrue);
      radio.echoOwn(path: [0xA1]);
      await inState('heard');
      await phone.app.setChannelRegion(testChannel, null);
      expect((await send('hello 2')).region, isNull);
      expect(radio.sent.last.scope, isNull);
    });

    test('messages sent at the same moment do not take each other\'s region', () async {
      radio.addContact(RadioContact(publicKey: bob, name: 'Bob', type: 1, lastMod: 101, outPathLen: const PathLen(0, 1)));
      radio.answers = false;
      await connect();
      await phone.app.addRegion('pl');
      await phone.app.setChannelRegion(testChannel, 'pl');
      await phone.app.send('d:$alice', 'hello');
      await until(() => radio.sent.length == 1);
      // The retry of the direct message falls due while the region is set.
      radio.ignore = (f) {
        if (f[0] == Cmd.setFloodScope && f.length > 2) {
          radio.ignore = null;
          phone.later(const Duration(seconds: 40));
        }
        return false;
      };
      for (var i = 0; i < 5; i++) {
        await phone.app.send(testChannel, 'hello $i');
      }
      await until(() => radio.sent.where((s) => s.slot != null).length == 5 && radio.sent.any((s) => s.attempt == 1));
      for (final s in radio.sent) {
        expect(s.scope, s.slot == null ? isNull : pl);
      }
    });

    test('a region that is not taken: the message is not sent', () async {
      await connect();
      await phone.app.addRegion('pl');
      await phone.app.setChannelRegion(testChannel, 'pl');
      radio.unsupported.add(Cmd.setFloodScope);
      await phone.app.send(testChannel, 'hello');
      expect((await phone.outgoing(testChannel, OutgoingState.failed)).error, 'scope_timeout');
      expect(radio.sent, isEmpty);
    });

    test('taking it back failed: the next send does it first', () async {
      phone.startService(commandTimeout: const Duration(milliseconds: 100));
      await phone.openApp();
      await phone.live();
      await phone.app.addRegion('pl');
      await phone.app.setChannelRegion(testChannel, 'pl');
      radio.ignore = (f) {
        if (f[0] != Cmd.setFloodScope || f.length > 2) return false;
        radio.ignore = null;
        return true;
      };
      await send('hello');
      await until(() => radio.ignore == null);
      expect(radio.scope, pl);
      await phone.app.send('d:$alice', 'hello');
      await until(() => radio.sent.length == 2);
      expect((radio.sent.last.scope, radio.scope), (null, null));
    });

    test('the radio\'s default: read, shown, changed, and used in the packet', () async {
      radio.defaultScope = ('pl', pl);
      await connect();
      expect([for (final r in await phone.app.regions()) (r.name, r.isDefault)], [('pl', true)]);
      final m = await send('hello');
      expect(m.region, 'pl');
      expect(await phone.app.resend(m.id), isNull);
      expect(MeshPacket.parse(radio.rawSent.single)!.isScopedTo(pl), isTrue);

      final r = await phone.app.addRegion('de');
      expect(await phone.app.setDefaultRegion(r.id), isNull);
      expect(radio.defaultScope!.$1, 'de');
      expect(radio.defaultScope!.$2, de);
      expect([for (final r in await phone.app.regions()) (r.name, r.isDefault)], [('pl', false), ('de', true)]);
      expect((await send('hello 2')).region, 'de');
      await phone.app.setDefaultRegion(null);
      expect(radio.defaultScope, isNull);
      expect((await phone.app.regions()).any((r) => r.isDefault), isFalse);

      radio.unsupported.add(Cmd.setDefaultFloodScope);
      await expectLater(phone.app.setDefaultRegion(r.id), throwsA(isA<ActionFailed>()));
      expect((await phone.app.regions()).any((r) => r.isDefault), isFalse);
    });

    test('the default changes during sends: every packet is kept as it went out', () async {
      await connect();
      final r = await phone.app.addRegion('pl');
      final set = phone.app.setDefaultRegion(r.id);
      for (var i = 0; i < 6; i++) {
        await phone.app.send(testChannel, 'hello $i');
      }
      await set;
      final l = await phone.messages(testChannel, (m) => m.length == 6);
      for (final m in l) {
        final sent = radio.sent.firstWhere((s) => s.text == m.text);
        expect(m.region, sent.scope == null ? isNull : 'pl');
      }
    });

    test('the default could not be read back: it is before the next send', () async {
      phone.startService(commandTimeout: const Duration(milliseconds: 100));
      await phone.openApp();
      await phone.live();
      final r = await phone.app.addRegion('pl');
      radio.ignore = (f) => f[0] == Cmd.getDefaultFloodScope;
      await expectLater(phone.app.setDefaultRegion(r.id), throwsA(isA<ActionFailed>()));
      radio.ignore = null;
      expect((await send('hello')).region, 'pl');
      expect(radio.sent.last.scope, pl);
    });

    test('an answer lost while joining: the region stays', () async {
      phone.startService(commandTimeout: const Duration(milliseconds: 100));
      await phone.openApp();
      await phone.live();
      await phone.app.addRegion('pl');
      radio.ignore = (f) {
        if (f[0] != Cmd.getChannel || !radio.channels.containsKey(1)) return false;
        radio.ignore = null;
        radio.dropLink();
        return true;
      };
      await expectLater(phone.app.addChannel(const ChannelInvite(name: '#other'), region: 'pl'), throwsA(isA<ActionFailed>()));
      final conv = 'c:${const ChannelInvite(name: '#other').channelId}';
      await until(() => radio.connected);
      await phone.live();
      expect((await phone.app.channelInfo(conv)).slot, 1);
      expect(await phone.app.channelRegion(conv), 'pl');
      // The link that is shared says it too.
      final s = await phone.app.channelShare(conv);
      expect((s.region, ChannelInvite.parseLink(s.uri)?.regionScope), ('pl', 'pl'));
      // One that is on the radio keeps its own.
      await expectLater(phone.app.addChannel(const ChannelInvite(name: '#other')), throwsA(isA<ActionFailed>()));
      expect(await phone.app.channelRegion(conv), 'pl');
    });

    test('a default whose key is not made of its name is used, not listed', () async {
      radio.defaultScope = ('mine', de);
      await connect();
      expect(await phone.app.regions(), isEmpty);
      expect((await phone.app.radioDetails())!.unlistedScope, 'mine');
      final m = await send('hello');
      expect(m.region, isNull);
      expect(await phone.app.resend(m.id), isNull);
      expect(MeshPacket.parse(radio.rawSent.single)!.isScopedTo(de), isTrue);
    });

    test('of a received message: named, also when the region is added later', () async {
      await connect();
      final payload = channelTextPayload(hashtagChannelKey('#test'), 5000, 'Ola: hello');
      radio.hearPacket(PayloadType.grpTxt, payload, path: [1], scope: [...transportCode(pl, PayloadType.grpTxt, payload), 0, 0]);
      radio.receiveChannel(0, 'Ola: hello', senderTs: 5000, pathLen: 0xFF);
      final m = (await phone.messages(testChannel, (m) => m.isNotEmpty && m.last.echoes == 1)).last;
      expect(m.region, isNull);
      await phone.app.addRegion('pl');
      await phone.messages(testChannel, (m) => m.last.region == 'pl');
    });

    test('names are checked; a channel is joined with its region', () async {
      await connect();
      Matcher fails(String code) => throwsA(isA<ActionFailed>().having((e) => e.code, 'code', code));
      await expectLater(phone.app.addRegion('my region'), fails('invalid_input'));
      expect((await phone.app.addRegion(' pl ')).name, 'pl');
      await expectLater(phone.app.addRegion('pl'), fails('region_exists'));
      await expectLater(phone.app.setChannelRegion(testChannel, 'de'), fails('not_known'));
      final id = await phone.app.addChannel(const ChannelInvite(name: '#other'), region: 'pl');
      expect(await phone.app.channelRegion(id), 'pl');
    });
  });
}
