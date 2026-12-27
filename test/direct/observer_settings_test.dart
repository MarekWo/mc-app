// The settings of a radio's observer: from the screen's side to the broker,
// passwords, the switch of each radio and a list that comes from a server.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/library_sync.dart';
import 'package:mc_app/features/direct/observer/observer_config.dart';
import 'package:mc_app/features/direct/settings_library.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_protocol/testing.dart';

import '../chat_widgets_test.dart' show FakeBackend;
import '../support/direct_phone.dart';
import '../support/fake_broker.dart';

const home = ServerConfig(id: 'home', name: 'Home', baseUrl: 'https://x.example');
const own = ObserverBrokerWrite(name: 'Own', host: 'own.test', port: 1883, username: 'me', password: 'hush');

class Server extends FakeBackend {
  List<ObserverBrokerInfo> rows = const [];
  @override
  Future<ObserverState> observer() async => ObserverState(
      config: const ObserverConfig(enabled: true, iata: 'xyz', advertIntervalHours: 0),
      status: const ObserverRunState(enabled: true, running: true),
      brokers: rows,
      presets: const []);
  @override
  Future<void> dispose() async {}
}

Matcher failsWith(String code, [String? field, String? reason]) => throwsA(isA<ActionFailed>()
    .having((e) => e.code, 'code', code)
    .having((e) => e.field, 'field', field)
    .having((e) => e.reason, 'reason', reason));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late FakeBroker broker;
  late LogLines log;
  setUp(() {
    Log.sink = log = LogLines();
    radio = newRadio();
    broker = FakeBroker();
    phone = Phone(radio)..dial = broker.dial;
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
    final all = log.lines.join('\n');
    for (final secret in ['hush', 'own.test', 'krk']) {
      expect(all, isNot(contains(secret)));
    }
  });

  Future<void> begin() async {
    phone.startService();
    await phone.openApp();
    await phone.live();
  }

  /// Until the page would show what [ok] wants.
  Future<ObserverState> shows(bool Function(ObserverState s) ok) async {
    for (var i = 0; i < 300; i++) {
      final s = await phone.app.observer();
      if (ok(s)) return s;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('not shown in time');
  }

  test('off at first; a preset is added, a location asked for, then it runs', () async {
    await begin();
    var s = await phone.app.observer();
    expect((s.config.enabled, s.config.iata, s.config.advertIntervalHours, s.config.wifiOnly, s.status.running),
        (false, '', 0, false, false));
    expect(s.brokers, isEmpty);
    expect([for (final p in s.presets) p.id], ['meshcore-analyzer-eu', 'marwoj-analyzer']);

    await phone.app.updateObserver(enabled: true);
    expect((await phone.app.observer()).status.reason, ObserverCode.noBrokers);
    final b = await phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: 'marwoj-analyzer'));
    expect((b.name, b.host, b.port, b.tokenAuth, b.useTls), ('MarWoj Analyzer (CoreScope)', 'mqtt.marwoj.net', 8883, true, true));
    s = await shows((s) => s.brokers.single.lastError != null);
    expect((s.brokers.single.lastError, broker.dials), ('needs_iata', 0));

    await expectLater(phone.app.updateObserver(iata: 'kr'), failsWith('invalid_request', 'iata', 'invalid'));
    await phone.app.updateObserver(iata: ' KRK ');
    s = await shows((s) => s.status.running);
    expect((s.config.iata, s.brokers.single.connected, s.brokers.single.lastError), ('krk', true, null));
    final to = broker.addresses.single;
    expect((to.host, to.port, to.webSocketPath, to.tls, to.verify), ('mqtt.marwoj.net', 8883, null, true, true));
    radio.receiveChannel(0, 'Alice: hello');
    s = await shows((s) => s.status.packetsPublished == 1);
    expect(s.status.packetsSeen, 1);

    await phone.app.updateObserver(enabled: false);
    await until(() => broker.statuses.last == 'offline');
    s = await phone.app.observer();
    expect((s.status.running, s.brokers.single.connected), (false, false));
  });

  test('the other preset goes over a WebSocket', () {
    final p = observerPreset('meshcore-analyzer-eu')!;
    expect((p.address.host, p.address.port, p.address.webSocketPath, p.address.tls, p.audience),
        ('mqtt.meshcore-analyzer.eu', 443, '/', true, 'mqtt.meshcore-analyzer.eu'));
  });

  test('settings are there after a restart of the service, also when made without it', () async {
    await phone.openApp();
    await phone.app.updateObserver(enabled: true, iata: 'krk');
    await phone.app.saveObserverBroker(own);
    expect((await phone.app.observer()).status.reason, ObserverCode.radioAway);
    phone.startService();
    await until(() => broker.statuses.isNotEmpty);
    expect((broker.last.username, broker.last.password), ('me', 'hush'));
  });

  test('a typed-in broker: the password stays through changes, and goes with it', () async {
    await begin();
    await phone.app.updateObserver(enabled: true);
    final id = (await phone.app.saveObserverBroker(own)).id;
    await until(() => broker.statuses.where((s) => s == 'online').length == 1);
    // The file has no password.
    expect(File('${phone.dir.path}/library.json').readAsStringSync(), isNot(contains('hush')));

    var b = await phone.app.saveObserverBroker(const ObserverBrokerWrite(host: 'new.test', username: 'you', useTls: true), id: id);
    expect((b.name, b.host, b.username, b.useTls, b.hasPassword), ('Own', 'new.test', 'you', true, true));
    await until(() => broker.statuses.where((s) => s == 'online').length == 2);
    expect(broker.dials, 2); // none without the password on the way
    expect((broker.last.username, broker.last.password, broker.addresses.last.tls), ('you', 'hush', true));
    await until(() => phone.secrets.brokers.length == 1);

    b = await phone.app.saveObserverBroker(const ObserverBrokerWrite(password: ''), id: id);
    expect(b.hasPassword, isFalse);
    await until(() => broker.statuses.where((s) => s == 'online').length == 3);
    expect(broker.last.password, isNull);

    await phone.app.saveObserverBroker(const ObserverBrokerWrite(password: 'hush'), id: id);
    await phone.app.deleteObserverBroker(id);
    await until(() => phone.secrets.brokers.isEmpty && broker.open.isEmpty);
    expect((await phone.app.observer()).brokers, isEmpty);
  });

  test('what is not right is refused with its field', () async {
    await phone.openApp();
    Future<void> save(ObserverBrokerWrite w, {int? id}) => phone.app.saveObserverBroker(w, id: id);
    await expectLater(save(const ObserverBrokerWrite(name: ' ', host: 'x')), failsWith('invalid_request', 'name', 'required'));
    await expectLater(save(const ObserverBrokerWrite(name: 'x', host: ' ')), failsWith('invalid_request', 'host', 'required'));
    await expectLater(save(const ObserverBrokerWrite(name: 'x', host: 'x', port: 70000)), failsWith('invalid_request', 'port', 'out_of_range'));
    await expectLater(save(const ObserverBrokerWrite(preset: 'nope')), failsWith('invalid_request', 'preset', 'unknown'));
    await expectLater(save(const ObserverBrokerWrite(isDisabled: true), id: 9), failsWith('not_known'));
    expect((await phone.app.observer()).brokers, isEmpty);
  });

  test('the same broker twice is refused; its password stays', () async {
    await phone.openApp();
    final id = (await phone.app.saveObserverBroker(own)).id;
    await expectLater(phone.app.saveObserverBroker(const ObserverBrokerWrite(name: 'x', host: 'OWN.test', port: 1883, username: 'me')),
        failsWith('invalid_request', 'host', 'duplicate'));
    await phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: 'marwoj-analyzer'));
    await expectLater(phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: 'marwoj-analyzer')),
        failsWith('invalid_request', 'preset', 'duplicate'));
    expect((await phone.app.observer()).brokers.firstWhere((b) => b.id == id).hasPassword, isTrue);
  });

  test('from a preset to a typed-in one and back', () async {
    await phone.openApp();
    final id = (await phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: 'marwoj-analyzer'))).id;
    await expectLater(phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: ''), id: id),
        failsWith('invalid_request', 'host', 'required'));
    var b = await phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: '', host: 'own.test'), id: id);
    expect((b.preset, b.host, b.port, b.useTls, b.tokenAuth), (null, 'own.test', 1883, false, false));
    b = await phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: 'marwoj-analyzer'), id: id);
    expect((b.id, b.host, b.tokenAuth), (id, 'mqtt.marwoj.net', true));
  });

  test('a broker is switched off for this radio alone', () async {
    await begin();
    await phone.app.updateObserver(enabled: true);
    final id = (await phone.app.saveObserverBroker(own)).id;
    await until(() => broker.open.length == 1);
    await phone.app.saveObserverBroker(const ObserverBrokerWrite(isDisabled: true), id: id);
    await until(() => broker.open.isEmpty);
    expect((await phone.app.observer()).brokers.single.isDisabled, isTrue);
    expect((await phone.library.brokers()).single.isDisabled, isFalse);
    // Kept when something else is changed.
    final b = await phone.app.saveObserverBroker(const ObserverBrokerWrite(host: 'new.test'), id: id);
    expect((b.isDisabled, broker.dials), (true, 1));
  });

  test('only over Wi-Fi: closed on mobile data, and said why', () async {
    await begin();
    await phone.app.updateObserver(enabled: true, wifiOnly: true);
    await phone.app.saveObserverBroker(own);
    await until(() => broker.statuses.length == 1);
    phone.service!.setOnWifi(false);
    await until(() => broker.open.isEmpty);
    final s = await phone.app.observer();
    expect((s.config.wifiOnly, s.status.running, s.status.reason), (true, false, ObserverCode.noWifi));
    phone.service!.setNetworkAvailable(true);
    expect(broker.dials, 1);
    phone.service!.setOnWifi(true);
    await until(() => broker.open.length == 1);
    // Without the switch any network will do.
    phone.service!.setOnWifi(false);
    await until(() => broker.open.isEmpty);
    await phone.app.updateObserver(wifiOnly: false);
    await until(() => broker.open.length == 1);
  });

  group('scheduled adverts', () {
    /// Lets what was due happen.
    Future<void> later(Duration d) async {
      phone.later(d);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    test('every so many hours, over a restart too; an own one puts it off', () async {
      await begin();
      await phone.app.updateObserver(advertIntervalHours: 12);
      await later(const Duration(minutes: 2));
      expect(radio.adverts, isEmpty); // the observer is off
      await phone.app.updateObserver(enabled: true);
      expect(radio.adverts, isEmpty);
      await later(const Duration(minutes: 2));
      expect(radio.adverts, [true]);
      await later(const Duration(hours: 11));
      expect(radio.adverts, hasLength(1));
      await phone.stopService();
      phone.startService();
      await phone.live();
      await later(const Duration(minutes: 5));
      expect(radio.adverts, hasLength(1));
      await phone.app.sendAdvert(flood: true);
      await later(const Duration(hours: 2));
      expect(radio.adverts, hasLength(2));
      await later(const Duration(hours: 10));
      expect(radio.adverts, hasLength(3));

      await phone.app.updateObserver(advertIntervalHours: 0);
      await later(const Duration(days: 3));
      expect(radio.adverts, hasLength(3));
    });

    test('refused: again after 10 minutes; without the radio: in the next session', () async {
      await begin();
      radio.unsupported.add(7);
      await phone.app.updateObserver(enabled: true, advertIntervalHours: 1);
      await later(const Duration(minutes: 2));
      radio.unsupported.clear();
      await later(const Duration(minutes: 5));
      expect(radio.adverts, isEmpty);
      await later(const Duration(minutes: 6));
      expect(radio.adverts, hasLength(1));

      radio.reachable = false;
      radio.dropLink();
      await until(() => !phone.service!.isLive);
      await later(const Duration(hours: 3));
      radio.reachable = true;
      await phone.serviceLive();
      await later(const Duration(minutes: 2));
      expect(radio.adverts, hasLength(2));
    });

    test('one that waited behind the user\'s own is not sent', () async {
      await begin();
      await phone.app.updateObserver(enabled: true, advertIntervalHours: 1);
      // The user's own takes a while; the scheduled one falls due meanwhile.
      final own = phone.service!.engine.sendAdvert(flood: true);
      await later(const Duration(minutes: 2));
      await own;
      await later(const Duration(minutes: 2));
      expect(radio.adverts, hasLength(1));
      await later(const Duration(hours: 1));
      expect(radio.adverts, hasLength(2));
    });

    test('the hours are checked', () async {
      await phone.openApp();
      for (final h in [-1, 8761]) {
        await expectLater(phone.app.updateObserver(advertIntervalHours: h),
            failsWith('invalid_request', 'advert_interval_hours', 'out_of_range'));
      }
    });
  });

  group('a list from a server', () {
    late Server server;
    late LibrarySync sync;
    const row = ObserverBrokerInfo(id: 7, name: 'Of the server', host: 'own.test', port: 1883, username: 'me', hasPassword: true, useTls: true);
    setUp(() async {
      server = Server()..rows = const [row, ObserverBrokerInfo(id: 8, name: 'Z', host: 'x', preset: 'of-the-future', tokenAuth: true)];
      await begin();
      sync = LibrarySync(library: phone.library, servers: () async => const [home], open: (_) async => server);
      await phone.app.updateObserver(enabled: true);
      await sync.link(LibraryKind.brokers, home);
    });

    test('read here; the password is typed, the switch is the radio\'s', () async {
      var s = await phone.app.observer();
      expect((s.brokersFromServer, s.config.iata), (true, ''));
      expect([for (final b in s.brokers) b.lastError], [ObserverCode.needsPassword, ObserverCode.unknownPreset]);
      expect(broker.dials, 0);
      await expectLater(phone.app.saveObserverBroker(own), failsWith('from_server'));
      await expectLater(phone.app.saveObserverBroker(const ObserverBrokerWrite(name: 'x'), id: 7), failsWith('from_server'));
      await expectLater(phone.app.deleteObserverBroker(7), failsWith('from_server'));

      await phone.app.saveObserverBroker(const ObserverBrokerWrite(password: 'hush', isDisabled: false), id: 7);
      s = await shows((s) => s.status.running);
      expect((broker.last.password, s.brokers.first.hasPassword), ('hush', true));
      await phone.app.saveObserverBroker(const ObserverBrokerWrite(isDisabled: true), id: 7);
      await until(() => broker.open.isEmpty);
      // A refresh leaves both as they are.
      await sync.refresh(force: true);
      s = await phone.app.observer();
      expect((s.brokers.first.isDisabled, s.brokers.first.hasPassword), (true, true));
    });

    test('a broker that moves on the server does not get the password', () async {
      await phone.app.saveObserverBroker(const ObserverBrokerWrite(password: 'hush', isDisabled: false), id: 7);
      await until(() => broker.statuses.where((s) => s == 'online').length == 1);
      for (final moved in const [
        ObserverBrokerInfo(id: 7, name: 'x', host: 'elsewhere.test', port: 1883, username: 'me', hasPassword: true, useTls: true),
        ObserverBrokerInfo(id: 7, name: 'x', host: 'own.test', port: 1883, username: 'me', hasPassword: true),
      ]) {
        server.rows = [moved];
        await sync.refresh(force: true);
        await until(() => broker.open.isEmpty && phone.secrets.brokers.isEmpty);
        expect((await phone.app.observer()).brokers.single.lastError, ObserverCode.needsPassword);
      }
      expect(broker.dials, 1);
    });

    test('one that moved while its page was open takes no password', () async {
      final seen = (await phone.app.observer()).brokers.first;
      server.rows = const [ObserverBrokerInfo(id: 7, name: 'x', host: 'elsewhere.test', port: 1883, username: 'me', hasPassword: true, useTls: true)];
      await sync.refresh(force: true);
      await expectLater(phone.app.saveObserverBroker(ObserverBrokerWrite(password: 'hush', isDisabled: false, seen: seen), id: 7),
          failsWith('broker_changed'));
      expect(phone.secrets.brokers, isEmpty);
      final now = (await phone.app.observer()).brokers.first;
      await phone.app.saveObserverBroker(ObserverBrokerWrite(password: 'hush', isDisabled: false, seen: now), id: 7);
      expect(phone.secrets.brokers, hasLength(1));
    });

    test('one switched off stays off when it moves, and in the user\'s own list', () async {
      server.rows = const [ObserverBrokerInfo(id: 7, name: 'x', host: 'a.test', port: 1883)];
      await sync.refresh(force: true);
      await phone.app.saveObserverBroker(const ObserverBrokerWrite(isDisabled: true), id: 7);
      server.rows = const [ObserverBrokerInfo(id: 7, name: 'x', host: 'b.test', port: 1883)];
      await sync.refresh(force: true);
      expect((await phone.app.observer()).brokers.single.isDisabled, isTrue);
      await phone.app.saveObserverBroker(const ObserverBrokerWrite(isDisabled: false), id: 7);
      await phone.app.saveObserverBroker(const ObserverBrokerWrite(isDisabled: true), id: 7);
      await phone.library.unlink(LibraryKind.brokers);
      expect((await phone.app.observer()).brokers.single.isDisabled, isTrue);
    });

    test('a list refreshed while no screen of the radio is open reaches the engine', () async {
      await phone.app.saveObserverBroker(const ObserverBrokerWrite(password: 'hush', isDisabled: false), id: 7);
      await until(() => broker.open.length == 1);
      final library = SettingsLibrary(phone.dir);
      await phone.closeApp();
      server.rows = const [];
      await LibrarySync(library: library, servers: () async => const [home], open: (_) async => server).refresh(force: true);
      phone.later(const Duration(minutes: 11));
      await until(() => broker.open.isEmpty);
      // The password goes when the radio is opened.
      expect(phone.secrets.brokers, hasLength(1));
      await phone.openApp();
      await until(() => phone.secrets.brokers.isEmpty);
    });

    test('its missing password is still told in the user\'s own list', () async {
      await phone.library.unlink(LibraryKind.brokers);
      await phone.app.saveObserverBroker(const ObserverBrokerWrite(name: 'Renamed'), id: 7);
      expect((await phone.app.observer()).brokers.first.lastError, ObserverCode.needsPassword);
    });

    test('made the user\'s own: it can be changed, a new one gets a new id', () async {
      await phone.library.unlink(LibraryKind.brokers);
      expect((await phone.app.observer()).brokersFromServer, isFalse);
      expect((await phone.app.saveObserverBroker(const ObserverBrokerWrite(name: 'New', host: 'new.test'))).id, 9);
      await phone.app.deleteObserverBroker(8);
    });
  });
}
