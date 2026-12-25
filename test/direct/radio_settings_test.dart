// The radio's own settings, clock, counters and the muting of a contact,
// through the app's MeshBackend.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/notifications/alert_poster.dart' show alertPlaces;
import 'package:mc_protocol/mc_protocol.dart' show Cmd, ErrCode, RadioContact, Resp;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

Matcher failsWith(String code) => throwsA(isA<ActionFailed>().having((e) => e.code, 'code', code));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late LogLines log;

  setUp(() async {
    radio = newRadio();
    phone = Phone(radio);
    Log.sink = log = LogLines();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
  });

  Future<void> begin({Duration? commandTimeout}) async {
    phone.startService(commandTimeout: commandTimeout);
    await phone.openApp();
    await phone.live();
  }

  int now() => DateTime.now().millisecondsSinceEpoch ~/ 1000;
  Map<String, String?> errors(ConfigureOutcome o) => {for (final e in o.fields.entries) e.key: e.value.error};

  group('settings', () {
    test('what the radio says of itself, also without a link', () async {
      radio
        ..telemetryModes = 0x21
        ..advertLocation = 1
        ..txPower = -3;
      await begin();
      Future<void> check({required bool connected}) async {
        final d = (await phone.app.radioDetails())!;
        expect((d.name, d.connected, d.params, d.txPower, d.maxTxPower),
            ('Marek', connected, const RadioParams(freq: 869.618, bw: 62.5, sf: 8, cr: 8), -3, 22));
        expect((d.telemetryBase, d.telemetryLocation, d.telemetryEnvironment),
            (TelemetryMode.contacts, TelemetryMode.nobody, TelemetryMode.everyone));
        expect((d.advertLocation, d.hashSize, d.ownPin, d.manualAdd), (AdvertLocation.share, 1, true, false));
      }

      await check(connected: true);
      await phone.stopService();
      phone.backend.engineGone();
      await check(connected: false);
    });

    test('all at once: written, read back, shown', () async {
      radio
        ..manualAdd = 1
        ..multiAcks = 1
        ..clientRepeat = false;
      await begin();
      const params = RadioParams(freq: 869.525, bw: 250, sf: 11, cr: 5);
      final out = await phone.app.configureRadio(
          name: 'Nowa nazwa', lat: -33.86882, lon: 151.20929, advertLocation: AdvertLocation.share, txPower: 10,
          params: params, hashSize: 2, telemetryBase: TelemetryMode.everyone, telemetryEnvironment: TelemetryMode.contacts);
      expect(out.allApplied, isTrue, reason: '${errors(out)}');
      expect(out.fields.keys, unorderedEquals(['name', 'lat', 'lon', 'advert_location', 'tx_power', 'radio', 'hash_size', 'telemetry']));
      expect(out.name, 'Nowa nazwa');
      expect((radio.name, radio.lat, radio.lon, radio.txPower, radio.hashMode), ('Nowa nazwa', -33868820, 151209290, 10, 1));
      expect((radio.freqKhz, radio.bwHz, radio.sf, radio.cr), (869525, 250000, 11, 5));
      // The same command sets these: they stay as they were.
      expect((radio.telemetryModes, radio.manualAdd, radio.multiAcks), (0x12, 1, 1));
      final d = (await phone.app.radioDetails())!;
      expect((d.name, d.params, d.hashSize, d.telemetryBase), ('Nowa nazwa', params, 2, TelemetryMode.everyone));
      // The name counts in the length of a channel message.
      expect((await phone.app.sendLimits())!.channelMax, 160 - 10 - 2);
      expect((await phone.app.ownRadio())!.lat, closeTo(-33.86882, 1e-6));
      // The parameters go last: with wrong ones the rest is done already.
      expect(radio.commands.lastIndexOf(Cmd.setRadioParams), greaterThan(radio.commands.lastIndexOf(Cmd.setTxPower)));
    });

    test('manual approval and telemetry share a byte command and keep each other', () async {
      await begin();
      await phone.app.setAutoAddPolicy(manual: true);
      await phone.app.configureRadio(telemetryLocation: TelemetryMode.everyone);
      expect((radio.manualAdd, radio.telemetryModes), (1, 0x08));
      await phone.app.setAutoAddPolicy(manual: false);
      expect((radio.manualAdd, radio.telemetryModes), (0, 0x08));
    });

    test('one that is refused does not stop the others', () async {
      await begin();
      final out = await phone.app.configureRadio(txPower: 30, hashSize: 3, name: 'X');
      expect(errors(out), {'name': null, 'tx_power': 'radio_rejected', 'hash_size': null});
      expect((radio.txPower, radio.hashMode, radio.name), (22, 2, 'X'));
    });

    test('a name too long: said, with what the radio kept', () async {
      await begin();
      final out = await phone.app.configureRadio(name: 'a' * 40);
      expect(errors(out), {'name': 'not_stored'});
      expect(out.name, 'a' * 31);
    });

    test('a lost answer: the radio is asked what it has', () async {
      await begin(commandTimeout: const Duration(milliseconds: 300));
      var tx = false;
      radio.ignore = (f) {
        tx = f[0] == Cmd.setTxPower;
        return false;
      };
      radio.lose = (f) => tx && f[0] == Resp.ok;
      expect(errors(await phone.app.configureRadio(txPower: 5)), {'tx_power': null});
      radio.lose = null;
      radio.ignore = (f) => f[0] == Cmd.setTxPower;
      expect(errors(await phone.app.configureRadio(txPower: 7)), {'tx_power': 'radio_timeout'});
      expect(radio.txPower, 5);
    });

    test('a rename while contacts are read: the next message goes under the new name', () async {
      for (var i = 0; i < 20; i++) {
        radio.addContact(RadioContact(publicKey: (0x20 + i).toRadixString(16) * 32, name: 'N$i', type: 1, lastMod: 200 + i));
      }
      radio.contactEvery = const Duration(milliseconds: 40);
      phone.startService();
      await phone.openApp();
      await until(() => radio.commands.contains(Cmd.getContacts));
      final renamed = phone.app.configureRadio(name: 'Nowa');
      await until(() => radio.name == 'Nowa');
      await phone.app.send(testChannel, 'hello');
      final m = (await phone.messages(testChannel, (m) => m.isNotEmpty)).single;
      expect(m.sender, 'Nowa');
      expect(phone.service!.engine.link.name, 'syncing');
      expect((await renamed).allApplied, isTrue);
    });

    test('taken, but the radio cannot be asked: the app shows what it took', () async {
      await begin(commandTimeout: const Duration(milliseconds: 200));
      var set = false;
      radio.ignore = (f) {
        if (f[0] == Cmd.setTxPower) set = true;
        return set && f[0] == Cmd.appStart;
      };
      final out = await phone.app.configureRadio(name: 'Dłuższa nazwa', txPower: 4, lat: 1, lon: 2);
      expect(out.allApplied, isTrue, reason: '${errors(out)}');
      final d = (await phone.app.radioDetails())!;
      expect((d.name, d.txPower, d.lat, d.lon, d.params!.sf), ('Dłuższa nazwa', 4, 1.0, 2.0, 8));
      expect((await phone.app.sendLimits())!.channelMax, 160 - 15 - 2);
      radio.ignore = null;
    });

    test('linked but not ready yet: said so', () async {
      radio.ignore = (f) => f[0] == Cmd.getChannel;
      phone.startService();
      await phone.openApp();
      await until(() => radio.commands.contains(Cmd.getChannel));
      await expectLater(phone.app.sendAdvert(flood: false), failsWith('radio_starting'));
      expect(radio.adverts, isEmpty);
    });

    test('client repeat stays on; with it only its frequencies are taken', () async {
      radio
        ..clientRepeat = true
        ..freqKhz = 869495;
      await begin();
      await phone.app.configureRadio(params: const RadioParams(freq: 869.495, bw: 62.5, sf: 7, cr: 5));
      expect((radio.sf, radio.clientRepeat), (7, true));
      final out = await phone.app.configureRadio(params: const RadioParams(freq: 869.618, bw: 62.5, sf: 7, cr: 5));
      expect(errors(out), {'radio': 'radio_rejected'});
      expect((radio.freqKhz, radio.clientRepeat), (869495, true));
    });

    test('while contacts are being read: both come through', () async {
      for (var i = 0; i < 20; i++) {
        radio.addContact(RadioContact(publicKey: (0x20 + i).toRadixString(16) * 32, name: 'N$i', type: 1, lastMod: 200 + i));
      }
      radio.contactEvery = const Duration(milliseconds: 15);
      phone.startService();
      await phone.openApp();
      await until(() => radio.commands.contains(Cmd.getContacts));
      final out = await phone.app.configureRadio(telemetryBase: TelemetryMode.everyone);
      expect(out.allApplied, isTrue);
      await phone.live();
      expect(await phone.backend.db.keysOnDevice(), hasLength(21));
    });

    test('the link goes in the middle: what is left was not tried', () async {
      await begin();
      radio.ignore = (f) {
        if (f[0] != Cmd.setTxPower) return false;
        radio.reachable = false;
        radio.dropLink();
        return true;
      };
      final out = await phone.app.configureRadio(name: 'X', txPower: 5, params: const RadioParams(freq: 869.525, bw: 250, sf: 11, cr: 5));
      expect(errors(out), {'name': null, 'tx_power': 'radio_offline', 'radio': 'radio_offline'});
      expect(radio.freqKhz, 869618);
      await expectLater(phone.app.configureRadio(name: 'Y'), failsWith('radio_offline'));
    });
  });

  test('the PIN: set, given back, never kept or logged', () async {
    await begin();
    await phone.app.setBluetoothPin(654321);
    expect((radio.pin, (await phone.app.radioDetails())!.ownPin), (654321, true));
    expect(await phone.backend.db.getMeta('self'), isNot(contains('654321')));
    expect(log.lines.join(), isNot(contains('654321')));
    await phone.app.setBluetoothPin(null);
    expect((radio.pin, (await phone.app.radioDetails())!.ownPin), (0, false));
    await expectLater(phone.app.setBluetoothPin(12), failsWith('invalid_input'));
    // The link goes right after the radio took it: that is no failure.
    radio.ignore = (f) {
      if (f[0] != Cmd.deviceQuery) return false;
      radio.reachable = false;
      radio.dropLink();
      return true;
    };
    await phone.app.setBluetoothPin(123456);
    expect((radio.pin, (await phone.app.radioDetails())!.ownPin), (123456, true));
  });

  group('the clock', () {
    Future<void> clockIs(Matcher m) => until(() => m.matches(radio.clock() - now(), {}));

    test('a radio that is behind is set by itself; a small difference stays', () async {
      radio.clock = () => now() - 5000;
      await begin();
      await clockIs(inInclusiveRange(-1, 1));
      radio.dropLink();
      radio.clock = () => now() - 20;
      final before = radio.commands.length;
      await until(() => radio.commands.skip(before).contains(Cmd.getContacts));
      await phone.live();
      await until(() => radio.commands.skip(before).where((c) => c == Cmd.getDeviceTime).length >= 2);
      expect(radio.commands.skip(before), isNot(contains(Cmd.setDeviceTime)));
      expect((await phone.app.syncRadioClock()).outcome, 'set');
      expect(radio.clock() - now(), inInclusiveRange(-1, 1));
      expect((await phone.app.syncRadioClock()).outcome, 'in_sync');
    });

    test('one that is ahead is left alone, and said so', () async {
      radio.clock = () => now() + 5000;
      await begin();
      final c = await phone.app.syncRadioClock();
      expect(c.outcome, 'ahead');
      expect(c.offset, inInclusiveRange(4998, 5001));
      expect((await phone.app.radioClock()).offset, inInclusiveRange(4998, 5001));
      expect(radio.commands, isNot(contains(Cmd.setDeviceTime)));
    });

    test('looked at again after an hour', () async {
      await begin();
      radio.clock = () => now();
      await until(() => radio.commands.where((c) => c == Cmd.getDeviceTime).length >= 2);
      phone.later(const Duration(minutes: 30));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(radio.commands, isNot(contains(Cmd.setDeviceTime)));
      phone.later(const Duration(minutes: 31));
      await clockIs(inInclusiveRange(3655, 3665));
    });

    test('a contact changed while the clock was back is not missed', () async {
      await begin();
      // The radio restarted in the past and heard a new name before the phone came.
      radio.reachable = false;
      radio.dropLink();
      radio.clock = () => 50;
      radio.contacts[alice] = RadioContact(publicKey: alice, name: 'Alicja', type: 1, lastMod: 50);
      radio.reachable = true;
      await phone.app.watchContact(alice).firstWhere((c) => c?.name == 'Alicja').timeout(const Duration(seconds: 5));
      await clockIs(inInclusiveRange(-1, 1));
    });
  });

  test('a reboot: waiting messages are read first, the link comes back', () async {
    await begin();
    // The notice of it got lost.
    radio.lose = (f) => f[0] == 0x83;
    radio.receiveChannel(0, 'Ola: hello');
    radio.lose = null;
    await phone.app.rebootRadio();
    expect(radio.reboots, 1);
    expect(texts(await phone.messages(testChannel, (m) => m.isNotEmpty)), ['hello']);
    await until(() => radio.connected);
    await phone.live();
  });

  test('adverts: to neighbours and by flood', () async {
    await begin();
    expect(radio.adverts, isEmpty);
    await phone.app.sendAdvert(flood: false);
    await phone.app.sendAdvert(flood: true);
    expect(radio.adverts, [false, true]);
  });

  group('counters', () {
    test('read, kept, and read again only when old', () async {
      await begin();
      final s = (await phone.app.radioStats())!;
      expect((s.batteryMv, s.storageTotalKb, s.lastSnr, s.noiseFloor, s.sent, s.recvErrors), (0x1010, 100, 5.5, -110, 20, 70));
      int asked() => radio.commands.where((c) => c == Cmd.getBattAndStorage).length;
      await phone.app.radioStats();
      expect(asked(), 1);
      await phone.app.radioStats(fresh: true);
      expect(asked(), 2);
      phone.later(const Duration(minutes: 2));
      await phone.app.radioStats();
      expect(asked(), 3);
      await phone.stopService();
      phone.backend.engineGone();
      phone.ahead += const Duration(minutes: 5);
      expect((await phone.app.radioStats())!.batteryMv, 0x1010);
      await expectLater(phone.app.radioStats(fresh: true), failsWith('radio_offline'));
    });

    test('older firmware: the battery alone', () async {
      radio.ignore = (f) {
        if (f[0] != Cmd.getStats) return false;
        radio.push([Resp.err, ErrCode.unsupportedCmd]);
        return true;
      };
      await begin();
      final s = (await phone.app.radioStats())!;
      expect((s.batteryMv, s.uptimeSecs, s.sent), (0x1010, null, null));
    });

    test('its own telemetry', () async {
      await begin();
      final v = await phone.app.ownTelemetry();
      expect([for (final x in v) (x.channel, x.type, x.value)], [(1, 'voltage', 4.1), (1, 'temperature', 21.5)]);
    });
  });

  group('alerts', () {
    test('a muted contact is quiet, its messages still count; then again', () async {
      await begin();
      await phone.app.setContactMuted(alice, true);
      expect((await phone.app.watchContact(alice).firstWhere((c) => c!.muted))!.muted, isTrue);
      radio.receiveDirect(alice, 'hello');
      await phone.messages('d:$alice', (m) => m.length == 1);
      final c = (await phone.app.watchConversations().firstWhere((l) => l.any((c) => c.id == 'd:$alice'))).firstWhere((c) => c.id == 'd:$alice');
      expect((c.muted, c.unreadCount, c.attentionCount), (true, 1, 0));
      expect(phone.alerts, isEmpty);
      await phone.app.setContactMuted(alice, false);
      radio.receiveDirect(alice, 'hello again');
      await until(() => phone.alerts.isNotEmpty);
      expect(phone.alerts.single.$1.preview, 'hello again');
      await expectLater(phone.app.setContactMuted(bob, true), failsWith('not_known'));
    });

    test('a notification goes with what makes it pointless', () async {
      await begin();
      radio.receiveDirect(alice, 'hello');
      await phone.messages('d:$alice', (m) => m.length == 1);
      await phone.app.markReadAt('d:$alice', now() + 5);
      await phone.app.setContactMuted(alice, true);
      await phone.app.setContactState(alice, blocked: true);
      await phone.app.setChannelNotify(testChannel, const ChannelNotify.muted());
      await phone.app.setChannelNotify(testChannel, const ChannelNotify.all());
      await phone.app.deleteChannel(testChannel);
      expect(phone.quiet, ['d:$alice', 'd:$alice', 'd:$alice', testChannel, testChannel]);
    });

    test('the notification of a contact may stand under the beginning of its key', () {
      expect(alertPlaces(radioKey, 'd:$alice'), ['d:$alice', 'd:${alice.substring(0, 12)}']);
      expect(alertPlaces(radioKey, testChannel), [testChannel]);
      expect(alertPlaces('0f8fad5b-d9cb-469f-a165-70867728950e', 'd:$alice'), ['d:$alice']);
    });

    test('one from a sender not known then opens the chat of the contact', () async {
      await begin();
      expect(await phone.backend.conversationNow('d:${alice.substring(0, 12)}'), 'd:$alice');
      expect(await phone.backend.conversationNow('d:${bob.substring(0, 12)}'), 'd:${bob.substring(0, 12)}');
      expect(await phone.backend.conversationNow(testChannel), testChannel);
    });
  });
}
