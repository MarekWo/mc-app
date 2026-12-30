// The phone's own radio through the app's MeshBackend: its console, Wi-Fi, key,
// the way back to an empty radio, and the packets it hears.
import 'dart:async' show unawaited;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/cli_rules.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/transports/shown_name.dart';
import 'package:mc_app/features/direct/engine/radio_engine.dart' show EngineLink, packetLease;
import 'package:mc_protocol/mc_protocol.dart' show Cmd, PayloadType, Resp, regionKey, transportCode;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

Matcher failsWith(String code, {bool? maybeDone}) => throwsA(isA<ActionFailed>()
    .having((e) => e.code, 'code', code)
    .having((e) => maybeDone ?? e.maybeDone, 'maybeDone', maybeDone ?? anything));

/// Over Bluetooth the radio shows [name] while it is not connected.
class _Shown extends SimTransport implements ShowsName {
  _Shown(super.radio, {required this.name}) : super(mtu: 176);
  final String name;

  @override
  Future<bool> watchName(String why, bool Function(String name) proves,
      {required Duration limit, Duration settle = Duration.zero}) async {
    if (proves(name)) return true;
    await reset(why);
    return false;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late LogLines log;
  const secret = 'tajne-haslo';

  setUp(() {
    radio = newRadio();
    phone = Phone(radio);
    Log.sink = log = LogLines();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
    expect(log.lines.join('\n'), isNot(contains(secret)));
    expect(log.lines.join('\n'), isNot(contains('5e' * 32)));
  });

  Future<void> begin({Duration? commandTimeout}) async {
    phone.startService(commandTimeout: commandTimeout);
    await phone.openApp();
    await phone.live();
  }

  Future<RepeaterCliReply> run(String line, {String? name}) async =>
      (await phone.app.radioCli(line, confirmName: name)).result;

  group('console', () {
    test('a line goes as typed, and its answer comes back', () async {
      radio.cli = (l) => l == 'get  odd' ? '> yes' : null;
      await begin();
      expect((await phone.app.radioDetails())!.hasConsole, isTrue);
      expect((await run('ver')).reply, startsWith('v1.19.0'));
      expect((await run('  get  odd ')).reply, '> yes');
      expect((await run('nonsense')).reply, 'Unknown command');
      expect(radio.cliLines, ['ver', 'get  odd', 'nonsense']);
    });

    test('a changed name is known at once', () async {
      await begin();
      await run('set name Inny');
      expect((await phone.app.radioDetails())!.name, 'Inny');
      expect((await phone.app.sendLimits())!.channelMax, 160 - 4 - 2);
    });

    test('a name whose answer was lost is asked for', () async {
      await begin(commandTimeout: const Duration(milliseconds: 100));
      radio.lose = (f) => f[0] == Resp.cliReply;
      await expectLater(run('set name Inny'), failsWith('radio_timeout', maybeDone: true));
      expect((await phone.app.radioDetails())!.name, 'Inny');
    });

    test('older firmware has none, and is not asked', () async {
      radio.protocol = 13;
      await begin();
      expect((await phone.app.radioDetails())!.hasConsole, isFalse);
      await expectLater(run('ver'), failsWith('not_supported'));
      expect(radio.commands, isNot(contains(Cmd.runCli)));
    });

    test('reboot: the queue is read first, no answer is no failure', () async {
      await begin();
      radio.lose = (f) => f[0] == 0x83; // the push that a message waits
      radio.receiveDirect(alice, 'before');
      final r = await run('reboot');
      expect((r.silent, r.reply, radio.reboots), (true, '', 1));
      expect(texts(await phone.messages('d:$alice', (m) => m.isNotEmpty)), ['before']);
      await phone.live();
    });

    test('what the phone may lose its radio by wants the name', () async {
      await begin();
      await expectLater(run('poweroff'), failsWith('invalid_input'));
      await expectLater(run('set wifi.enabled 0', name: 'x'), failsWith('invalid_input'));
      await expectLater(run('v'), failsWith('invalid_input'));
      expect(radio.cliLines, isEmpty);
      expect((await run('poweroff', name: ' marek ')).silent, isTrue);
      expect(radio.poweredOff, isTrue);
    });

    test('no answer: it may have been done', () async {
      await begin(commandTimeout: const Duration(milliseconds: 100));
      radio.lose = (f) => f[0] == Resp.cliReply;
      await expectLater(run('get radio'), failsWith('radio_timeout', maybeDone: true));
    });

    test('secrets are masked where the window is kept', () {
      expect(cliMasked('set wifi.pwd $secret'), 'set wifi.pwd ••••');
      expect(cliMasked('set pin 123456'), 'set pin ••••');
      expect(cliReplyMasked('set pin 123456', '> pin is now 123456'), '> pin is now ••••');
      expect(cliReplyMasked('get wifi.pwd', '> $secret'), '> ••••');
    });
  });

  group('Wi-Fi', () {
    test('a build without it says so', () async {
      await begin();
      expect(await phone.app.radioWifi(), isNull);
    });

    test('read without the password, and written', () async {
      radio.wifi = ('', '', false);
      await begin();
      final before = (await phone.app.radioWifi())!;
      expect((before.ssid, before.enabled, before.connected, before.ip), ('', false, false, null));
      await phone.app.setRadioWifi(ssid: 'Dom ąę', password: secret, enabled: true);
      expect(radio.wifi, ('Dom ąę', secret, true));
      final after = (await phone.app.radioWifi())!;
      expect((after.ssid, after.enabled), ('Dom ąę', true));
      // What is not given stays; a network without a password.
      await phone.app.setRadioWifi(enabled: false);
      expect(radio.wifi, ('Dom ąę', secret, false));
      await phone.app.setRadioWifi(password: '');
      expect(radio.wifi, ('Dom ąę', '', false));
      expect(radio.cliLines, isNot(contains('get wifi.pwd')));
    });

    test('what the radio would cut off is refused before anything goes out', () async {
      radio.wifi = ('a', 'b', true);
      await begin();
      await expectLater(phone.app.setRadioWifi(ssid: 'ą' * 17), failsWith('invalid_input'));
      await expectLater(phone.app.setRadioWifi(ssid: 'ok', password: 'short'), failsWith('invalid_input'));
      await expectLater(phone.app.setRadioWifi(ssid: 'ok', password: 'x' * 64), failsWith('invalid_input'));
      expect(radio.wifi, ('a', 'b', true));
    });
  });

  group('the key', () {
    final other = '5e' * 32 + 'ee' * 32;

    test('is given out', () async {
      await begin();
      expect(await phone.app.exportIdentity(), '5e' * 32 + radioKey);
    });

    test('a build that keeps it to itself', () async {
      radio.keyEnabled = false;
      await begin();
      await expectLater(phone.app.exportIdentity(), failsWith('key_disabled'));
      await expectLater(phone.app.importIdentity(other), failsWith('key_disabled'));
      // The radio is still ours.
      await phone.app.sendAdvert(flood: false);
      expect(radio.adverts, [false]);
    });

    test('another one: another radio, which this one lets go of', () async {
      await begin();
      radio.lose = (f) => f[0] == 0x83;
      radio.receiveDirect(alice, 'old');
      radio.lose = null;
      expect(await phone.app.importIdentity(other.toUpperCase()), 'ee' * 32);
      expect(radio.publicKey, 'ee' * 32);
      expect(phone.service!.engine.link, EngineLink.wrongRadio);
      expect(radio.connected, isFalse);
      // What waited was still for the old key.
      expect(texts(await phone.messages('d:$alice', (m) => m.isNotEmpty)), ['old']);
      await expectLater(phone.app.sendAdvert(flood: false), throwsA(isA<ActionFailed>()));
    });

    test('the same one changes nothing', () async {
      await begin();
      expect(await phone.app.importIdentity('5e' * 32 + radioKey), radioKey);
      expect(phone.service!.engine.link, EngineLink.live);
      await phone.app.sendAdvert(flood: false);
      expect(radio.adverts, [false]);
    });

    test('what came while it was refused is fetched, and what waited is sent', () async {
      await begin();
      radio.ignore = (f) {
        // Between the last look into the queue and the refusal.
        if (f[0] == Cmd.importPrivateKey) {
          radio.receiveDirect(alice, 'meanwhile');
          unawaited(phone.app.send('d:$alice', 'mine'));
        }
        return false;
      };
      await expectLater(phone.app.importIdentity('5e' * 32 + '00' * 32), failsWith('invalid_key'));
      await phone.messages('d:$alice', (m) => texts(m).toSet().containsAll({'meanwhile', 'mine'}));
    });

    test('a direct message being retried goes on after a refusal', () async {
      radio.answers = false;
      await begin();
      await phone.app.send('d:$alice', 'mine');
      await phone.messages('d:$alice', (m) => m.isNotEmpty);
      // The next try falls due while the import is under way.
      radio.ignore = (f) {
        if (f[0] == Cmd.importPrivateKey) {
          phone.later(const Duration(minutes: 1));
        }
        return false;
      };
      await expectLater(phone.app.importIdentity('5e' * 32 + '00' * 32), failsWith('invalid_key'));
      radio.ignore = null;
      final before = radio.sent.length;
      await until(() {
        phone.service!.heartbeat();
        return radio.sent.length > before;
      });
    });

    test('nothing is sent under the new key for the old one', () async {
      await begin();
      await phone.app.addRegion('pl');
      await phone.app.setChannelRegion(testChannel, 'pl');
      Future<String>? import;
      radio.ignore = (f) {
        // The import comes while a message is between its region and its text.
        if (f[0] == Cmd.setFloodScope && f.length > 2) import ??= phone.app.importIdentity(other);
        return false;
      };
      await phone.app.send(testChannel, 'one');
      await until(() => import != null);
      await phone.app.send(testChannel, 'two');
      expect(await import, 'ee' * 32);
      final at = radio.commands.indexOf(Cmd.importPrivateKey);
      expect(radio.commands.sublist(at), isNot(contains(Cmd.sendChannelTxtMsg)));
      expect(radio.sent.map((s) => s.text), isNot(contains('two')));
    });

    test('messages that cannot be read stop it', () async {
      await begin(commandTimeout: const Duration(milliseconds: 50));
      radio.ignore = (f) => f[0] == Cmd.syncNextMessage;
      await expectLater(phone.app.importIdentity(other), failsWith('radio_timeout'));
      expect(radio.publicKey, radioKey);
    });

    test('one the radio refuses, and one that is none', () async {
      await begin();
      await expectLater(phone.app.importIdentity('5e' * 32 + '00' * 32), failsWith('invalid_key'));
      radio.commands.clear();
      await expectLater(phone.app.importIdentity('5e' * 63), failsWith('invalid_key'));
      expect(radio.commands, isNot(contains(Cmd.importPrivateKey)));
      await phone.app.sendAdvert(flood: false);
    });

    test('a lost answer: the radio is asked which one it is now', () async {
      await begin();
      var once = true;
      var asked = false;
      radio.ignore = (f) {
        if (f[0] == Cmd.importPrivateKey) asked = true;
        return false;
      };
      radio.lose = (f) {
        if (!asked || !once || f[0] != Resp.ok) return false;
        once = false;
        return true;
      };
      expect(await phone.app.importIdentity(other), 'ee' * 32);
      expect(phone.service!.engine.link, EngineLink.wrongRadio);
    }, timeout: const Timeout(Duration(seconds: 20)));
  });

  group('factory reset', () {
    test('wants the name; the lost link is the good answer', () async {
      await begin();
      await expectLater(phone.app.factoryReset('x'), failsWith('invalid_input'));
      expect(radio.factoryResets, 0);
      // It comes back with a new key: another radio.
      expect(await phone.app.factoryReset('Marek'), isTrue);
      expect(radio.factoryResets, 1);
      expect(phone.service!.engine.link, EngineLink.wrongRadio);
      // The history stays.
      expect((await phone.app.radioDetails())!.name, 'Marek');
    });
  });

  group('factory reset, seen by what comes back', () {
    const quick = Duration(milliseconds: 100);

    test('over Wi-Fi: no answer, and the link stays', () async {
      radio.resetKeepsLink = true;
      await begin(commandTimeout: quick);
      expect(await phone.app.factoryReset('Marek'), isTrue);
    });

    test('over Bluetooth: its new name is proof, though it cannot be read (B3)', () async {
      phone.startService(commandTimeout: quick, transport: () => _Shown(radio, name: 'MeshCore-5B5A3DDC'));
      await phone.openApp();
      await phone.live();
      radio.ignore = (f) {
        if (f[0] == Cmd.factoryReset) radio.reachable = false;
        return false;
      };
      expect(await phone.app.factoryReset('Marek'), isTrue);
      expect(phone.service!.engine.link, EngineLink.wrongRadio);
    });

    test('over Bluetooth: under its old name the key decides', () async {
      phone.startService(commandTimeout: quick, transport: () => _Shown(radio, name: 'MeshCore-Marek'));
      await phone.openApp();
      await phone.live();
      expect(await phone.app.factoryReset('Marek'), isTrue);
      expect(radio.factoryResets, 1);
    });

    test('a link lost before the radio got it is no proof', () async {
      await begin();
      radio.ignore = (f) {
        if (f[0] != Cmd.factoryReset) return false;
        radio.dropLink();
        return true;
      };
      await expectLater(phone.app.factoryReset('Marek'), failsWith('not_wiped'));
      await phone.serviceLive();
      await phone.app.sendAdvert(flood: false);
    });

    test('one that does not come back is not said to be wiped', () async {
      await begin(commandTimeout: quick);
      radio.ignore = (f) {
        if (f[0] == Cmd.factoryReset) radio.reachable = false;
        return false;
      };
      expect(await phone.app.factoryReset('Marek'), isFalse);
    });
  });

  group('packets', () {
    Future<void> watched(bool on) => until(() => phone.service!.engine.packetsWatched == on);

    Future<List<HeardPacketInfo>> watch() async {
      final got = <HeardPacketInfo>[];
      final sub = phone.app.watchPackets().listen(got.add);
      addTearDown(sub.cancel);
      await watched(true);
      return got;
    }

    test('nothing is passed on until someone watches, nor afterwards', () async {
      await begin();
      radio.receiveChannel(0, 'Ala: before');
      await phone.messages(testChannel, (m) => m.isNotEmpty);
      final got = <HeardPacketInfo>[];
      final sub = phone.app.watchPackets().listen(got.add);
      await watched(true);
      expect(got, isEmpty);
      radio.receiveChannel(0, 'Ala: hej', pathLen: 0x42, snr: -2.5);
      await until(() => got.isNotEmpty);
      final p = got.single;
      expect((p.type, p.flood, p.hops, p.path.join(','), p.snr, p.rssi), (PayloadType.grpTxt, true, 2, 'a0a1,a2a3', -2.5, -90));
      expect((p.channel, p.text, p.scoped, p.region, p.cut), ('#test', 'Ala: hej', false, null, false));
      await sub.cancel();
      await watched(false);
      radio.receiveChannel(0, 'Ala: after');
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(got, hasLength(1));
    });

    test('regions by name, adverts by theirs, what cannot be read as it is', () async {
      await begin();
      await phone.app.addRegion('pl');
      final got = await watch();
      final payload = [1, 2, 3, 4, 5, 6];
      radio.hearPacket(PayloadType.req, payload, scope: [...transportCode(regionKey('pl'), PayloadType.req, payload), 0, 0]);
      radio.hearPacket(PayloadType.req, payload, scope: [9, 9, 0, 0], direct: false);
      radio.hearPacket(PayloadType.advert, advertOf(bob, 'Bob').sublist(2));
      radio.push([0x88, 20, 0xA6, 0xC1, 0xFF, 1]);
      await until(() => got.length == 4);
      expect([for (final p in got) (p.scoped, p.region)], [(true, 'pl'), (true, null), (false, null), (false, null)]);
      expect((got[2].text, got[2].channel), ('Bob', null));
      expect((got[3].type, got[3].size), (null, 3));
    });

    test('a service started anew is asked again', () async {
      await begin();
      final got = await watch();
      await phone.stopService();
      phone.startService();
      await watched(true);
      await phone.serviceLive();
      radio.receiveChannel(0, 'Ala: again');
      await until(() => got.isNotEmpty);
    });

    test('a UI that is gone costs nothing after the lease', () async {
      await begin();
      final got = await watch();
      phone.serviceAhead = packetLease + const Duration(seconds: 1);
      radio.receiveChannel(0, 'Ala: late');
      await phone.messages(testChannel, (m) => m.isNotEmpty);
      expect(got, isEmpty);
    });
  });
}
