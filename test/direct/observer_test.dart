// The mobile observer against a broker in memory: logging in, what goes out,
// and what a lost network, a refusal, a renewal, a radio that goes away and a
// sleeping phone do to it.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart' show ObserverBrokerWrite;
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/engine/deadlines.dart';
import 'package:mc_app/features/direct/observer/mqtt.dart';
import 'package:mc_app/features/direct/observer/radio_observer.dart';
import 'package:mc_protocol/mc_protocol.dart';
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';
import '../support/fake_broker.dart';

const token = ObserverBroker(id: 'a', address: MqttAddress('broker.test', 8883), audience: 'broker.test', needsIata: true);
const typed = ObserverBroker(id: 'b', address: MqttAddress('own.test', 1883, tls: false), username: 'me', password: 'secret');
const on = ObserverSettings(enabled: true, iata: 'krk', brokers: [token]);

final packet = RxLog(-3.25, -100, fromHex('1100${'c0ffee' * 7}'));

/// What a radio says of itself, by its own frames.
(SelfInfo, DeviceInfo) said({String name = 'Marek', int freqKhz = 869618}) {
  final radio = SimRadio(publicKey: radioKey, name: name)..freqKhz = freqKhz;
  late (SelfInfo, DeviceInfo) got;
  fakeAsync((async) {
    final c = RadioClient(SimTransport(radio), onFrame: (_) {});
    () async {
      await c.start();
      got = (await c.run(Commands.appStart('t')), await c.run(Commands.deviceQuery()));
      await c.stop();
    }();
    async.elapse(const Duration(seconds: 1));
  });
  return got;
}

final marek = said();

class Rig {
  Rig(this.async) {
    deadlines = DeadlineQueue(clock: now);
    observer = RadioObserver(
      publicKey: radioKey,
      deadlines: deadlines,
      clock: now,
      dial: broker.dial,
      sign: (data) async {
        signed.add(utf8.decode(data));
        if (signFails case final e?) throw e;
        return Uint8List(64)..[0] = signed.length;
      },
    );
  }

  final FakeAsync async;
  final broker = FakeBroker();
  late final DeadlineQueue deadlines;
  late final RadioObserver observer;
  final signed = <String>[];
  Object? signFails;

  /// Time in which the phone slept: no timer ran.
  Duration slept = Duration.zero;
  DateTime now() => async.getClock(DateTime.utc(2026, 12, 27, 12)).now().add(slept);

  void pass(Duration d) => async.elapse(d);
  void settle() => async.elapse(const Duration(milliseconds: 10));

  void radioComes([(SelfInfo, DeviceInfo)? is_]) {
    final (self, device) = is_ ?? marek;
    observer
      ..radioIs(self, device)
      ..radioUp();
    settle();
  }

  void begin([ObserverSettings settings = on]) {
    observer.configure(settings);
    radioComes();
  }

  BrokerStatus get status => observer.brokers.values.single;
  (BrokerState, BrokerProblem?) get at => (status.state, status.problem);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late LogLines log;
  setUp(() => Log.sink = log = LogLines());
  tearDown(() {
    Log.sink = null;
    log.check();
    final all = log.lines.join('\n').toLowerCase();
    for (final secret in ['secret', '.test', radioKey.substring(0, 12), 'marek', 'krk']) {
      expect(all, isNot(contains(secret)));
    }
  });

  void rig(String what, void Function(Rig r) body) => test(what, () {
        fakeAsync((async) {
          final r = Rig(async);
          body(r);
          r.observer.stop();
          r.pass(const Duration(seconds: 10));
          expect(r.broker.open, isEmpty);
          expect(r.deadlines.next, isNull);
        });
      });

  test('a deadline set anew by one before it waits its turn', () {
    fakeAsync((async) {
      var now = DateTime(2026);
      final ran = <String>[];
      final d = DeadlineQueue(clock: () => now);
      d
        ..set('ping', now.add(const Duration(seconds: 1)), () {
          ran.add('ping');
          d.set('limit', now.add(const Duration(seconds: 30)), () => ran.add('limit'));
        })
        ..set('limit', now.add(const Duration(seconds: 2)), () => ran.add('old'));
      now = now.add(const Duration(minutes: 1));
      d.tick();
      expect(ran, ['ping']);
      d.clear();
    });
  });

  group('a normal run', () {
    rig('login with a token the radio signed, status, packets', (r) {
      r.begin();
      final s = r.broker.last, c = r.broker.addresses.single;
      expect([c.host, c.port, c.tls], ['broker.test', 8883, true]);
      expect([s.username, s.keepAlive, s.clientId.length], ['v1_${radioKey.toUpperCase()}', 900, 23]);
      expect(s.password, '${r.signed.single}.01${'00' * 63}');
      expect(s.willTopic, 'meshcore/KRK/${radioKey.toUpperCase()}/status');
      expect(jsonDecode(s.will), containsPair('status', 'offline'));
      final online = r.broker.messages.single;
      expect([online.topic, online.retained, online.json['status'], online.json['origin']], [s.willTopic, true, 'online', 'Marek']);
      expect(online.json['client_version'], startsWith('mc-app/'));

      r.observer.heard(packet);
      r.settle();
      final p = r.broker.packets.single;
      expect([p.topic, p.retained], ['meshcore/KRK/${radioKey.toUpperCase()}/packets', false]);
      expect(p.json, observerPacket(packet, name: 'Marek', publicKey: radioKey, now: DateTime.parse(p.json['timestamp'] as String)));
      expect((r.observer.packetsHeard, r.observer.packetsPublished, r.status.published), (1, 1, 1));
      expect(r.at, (BrokerState.connected, null));
    });

    rig('a broker with a password; without a location the topics are flat', (r) {
      r.begin(const ObserverSettings(enabled: true, brokers: [typed]));
      expect([r.broker.last.username, r.broker.last.password, r.signed], ['me', 'secret', isEmpty]);
      expect(r.broker.last.willTopic, 'meshcore/status');
    });

    rig('a packet nobody can read goes out, one that was cut does not', (r) {
      r.begin();
      r.observer
        ..heard(RxLog(1, -1, packet.raw, cut: true))
        ..heard(RxLog(1, -1, Uint8List.fromList([0x15])));
      r.settle();
      expect(r.broker.packets.single.json['route'], 'U');
    });

    rig('off, or no radio yet: nothing at all', (r) {
      r.radioComes();
      r.observer.configure(const ObserverSettings(brokers: [token]));
      r.observer.heard(packet);
      r.settle();
      expect([r.broker.dials, r.observer.packetsHeard, r.observer.brokers], [0, 0, isEmpty]);
    });

    rig('two brokers: one that is away does not hold up the other', (r) {
      final other = FakeBroker()..reachable = false;
      final o = RadioObserver(
          publicKey: radioKey, deadlines: r.deadlines, clock: r.now, sign: (_) async => Uint8List(64),
          dial: (a) => a.host == 'own.test' ? r.broker.dial(a) : other.dial(a));
      o
        ..configure(const ObserverSettings(enabled: true, iata: 'KRK', brokers: [token, typed]))
        ..radioIs(marek.$1, marek.$2)
        ..radioUp();
      r.settle();
      o.heard(packet);
      r.settle();
      expect(r.broker.packets, hasLength(1));
      expect([for (final b in o.brokers.values) b.state], [BrokerState.waiting, BrokerState.connected]);
      o.stop();
      r.settle();
    });
  });

  group('settings', () {
    rig('a location code is asked for before anything is signed', (r) {
      r.begin(const ObserverSettings(enabled: true, brokers: [token]));
      expect([r.at, r.signed, r.broker.dials], [(BrokerState.waiting, BrokerProblem.needsIata), isEmpty, 0]);
      r.observer.configure(on);
      r.settle();
      expect(r.at, (BrokerState.connected, null));
    });

    rig('switched off: "offline", goodbye, closed', (r) {
      r.begin();
      r.observer.configure(const ObserverSettings(iata: 'krk', brokers: [token]));
      r.settle();
      expect(r.broker.statuses, ['online', 'offline']);
      expect((r.broker.last.goodbye, r.broker.last.closed), (true, true));
    });

    rig('another location: "offline" at the old one; the token still counts', (r) {
      r.begin();
      r.observer.configure(const ObserverSettings(enabled: true, iata: 'waw', brokers: [token]));
      r.settle();
      expect([for (final m in r.broker.messages) '${m.topic.split('/')[1]} ${m.json['status']}'],
          ['KRK online', 'KRK offline', 'WAW online']);
      expect((r.signed.length, r.broker.open.length), (1, 1));
    });

    rig('the same settings again change nothing', (r) {
      r.begin();
      r.observer.configure(const ObserverSettings(enabled: true, iata: 'krk', brokers: [token]));
      r.settle();
      expect(r.broker.dials, 1);
    });

    rig('a new name of the radio: a new last will, no "offline"', (r) {
      r.begin();
      final (self, device) = said(name: 'Other');
      r.observer.radioIs(self, device);
      r.settle();
      expect(r.broker.statuses, ['online', 'online']);
      expect(jsonDecode(r.broker.last.will), containsPair('origin', 'Other'));
      expect((r.broker.open.length, r.broker.sessions.first.goodbye), (1, true));
    });
  });

  group('trouble', () {
    rig('nobody there: 1 s, then twice as long, up to 2 minutes; the network back: at once', (r) {
      r.broker.reachable = false;
      r.begin();
      expect(r.at, (BrokerState.waiting, BrokerProblem.unreachable));
      var before = r.broker.dials;
      for (final s in [1, 2, 4, 8, 16, 32, 64, 120, 120]) {
        r.pass(Duration(seconds: s, milliseconds: -100));
        expect(r.broker.dials, before, reason: 'before $s s');
        r.pass(const Duration(milliseconds: 100));
        expect(r.broker.dials, ++before, reason: 'after $s s');
      }
      r.broker.reachable = true;
      r.observer.networkUp();
      r.settle();
      expect((r.at, r.signed.length), ((BrokerState.connected, null), 1));
    });

    rig('a lost connection comes back; what is heard meanwhile is not kept', (r) {
      r.begin();
      r.pass(const Duration(minutes: 5));
      r.broker.last.drop();
      r.settle();
      expect(r.at, (BrokerState.waiting, BrokerProblem.lost));
      r.observer.heard(packet);
      r.pass(const Duration(seconds: 1));
      expect(r.at, (BrokerState.connected, null));
      expect([r.broker.packets, r.broker.statuses, r.observer.packetsHeard], [isEmpty, ['online', 'online'], 1]);
    });

    rig('a broker that takes the login and closes at once is not hammered', (r) {
      r.begin();
      for (var i = 0; i < 600; i++) {
        r.pass(const Duration(seconds: 1));
        if (!r.broker.last.closed) r.broker.last.drop();
      }
      expect(r.broker.dials, lessThan(14));
    });

    rig('no answer to the login: given up after 30 s', (r) {
      r.broker.answer = (_) => null;
      r.begin();
      r.pass(const Duration(seconds: 29));
      expect(r.at.$1, BrokerState.connecting);
      r.pass(const Duration(seconds: 1));
      expect((r.at, r.broker.last.closed), ((BrokerState.waiting, BrokerProblem.unreachable), true));
    });

    rig('a silent connection shows by its ping', (r) {
      r.begin();
      r.pass(const Duration(minutes: 31));
      expect((r.broker.last.pings, r.at.$1), (2, BrokerState.connected));
      r.broker.answersPings = false;
      r.pass(const Duration(minutes: 14));
      r.pass(const Duration(seconds: 29));
      expect(r.broker.dials, 1);
      r.pass(const Duration(seconds: 33));
      expect((r.broker.dials, r.at.$1), (2, BrokerState.connected));
    });

    rig('after a sleep an answer that is there already counts', (r) {
      r.begin();
      r.broker.answersPings = false;
      r.slept += const Duration(minutes: 40); // no timer ran
      r.deadlines.tick();
      r.settle();
      expect(r.broker.last.pings, 1);
      r.slept += const Duration(minutes: 40);
      r.deadlines.tick(); // a frame of the radio, before the socket is read
      r.broker.last.say([0xD0, 0]);
      r.pass(const Duration(minutes: 1));
      expect((r.broker.dials, r.at.$1), (1, BrokerState.connected));
    });

    rig('the network came back: an open connection is tried out', (r) {
      r.begin();
      r.broker.answersPings = false;
      r.observer.networkUp();
      r.pass(const Duration(seconds: 32));
      expect(r.broker.dials, 2);
    });

    rig('a slow broker: what it does not take is dropped, nothing waits', (r) {
      r.begin();
      final slow = r.broker.slow = Completer();
      for (var i = 0; i < 500; i++) {
        r.observer.heard(packet);
      }
      expect([r.status.dropped, r.status.published + r.status.dropped], [greaterThan(200), 500]);
      r.broker.slow = null;
      slow.complete();
      r.settle();
      expect(r.broker.packets, hasLength(r.status.published));
      r.observer.heard(packet);
      r.settle();
      expect(r.broker.packets, hasLength(r.status.published));
    });

    rig('data that is no MQTT ends the connection', (r) {
      for (final bad in [[0x20, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF], ascii.encode('HTTP/1.1 400 Bad Request\r\n'), [0x20, 1, 0]]) {
        r.broker.answer = (s) {
          s.say(bad);
          return null;
        };
        r.observer.configure(const ObserverSettings());
        r.settle();
        r.begin();
        expect((r.at.$2, r.broker.last.closed), (BrokerProblem.unreachable, true));
      }
    });

    rig('an answer in pieces', (r) {
      r.broker.answer = (s) {
        for (final b in [0x20, 2, 0, 0]) {
          s.say([b]);
        }
        return null;
      };
      r.begin();
      expect(r.at.$1, BrokerState.connected);
    });

    rig('the network came back while connecting: begun anew at once', (r) {
      r.broker.answer = (_) => null;
      r.begin();
      r.pass(const Duration(seconds: 10));
      r.broker.answer = (_) => 0;
      r.observer.networkUp();
      r.settle();
      expect([r.broker.dials, r.at.$1, r.broker.sessions.first.closed], [2, BrokerState.connected, true]);
    });

    rig('settings changed twice in a moment: "offline" never comes last', (r) {
      r.begin();
      final slow = r.broker.slow = Completer();
      for (final iata in ['waw', 'gdn']) {
        r.observer.configure(ObserverSettings(enabled: true, iata: iata, brokers: const [token]));
        r.settle();
      }
      expect(r.broker.dials, 1); // waits for the first to say goodbye
      r.broker.slow = null;
      slow.complete();
      r.settle();
      expect([r.broker.statuses.last, r.broker.open.length, r.at.$1], ['online', 1, BrokerState.connected]);
    });

    rig('connections that hang and cannot be closed are not started without end', (r) {
      var dials = 0;
      final o = RadioObserver(
          publicKey: radioKey, deadlines: r.deadlines, clock: r.now, sign: (_) async => Uint8List(64),
          dial: (_) => Future.delayed(const Duration(seconds: 30), () => throw TimeoutException('hangs')).whenComplete(() => dials++));
      o
        ..configure(on)
        ..radioIs(marek.$1, marek.$2)
        ..radioUp();
      r.pass(const Duration(hours: 2));
      expect(dials, inInclusiveRange(10, 25));
      o.stop();
      r.pass(const Duration(minutes: 1));
    });
  });

  group('the token', () {
    rig('refused: a new one after 10 minutes, not sooner', (r) {
      r.broker.answer = (_) => MqttAnswer.notAuthorized;
      r.begin();
      expect(r.at, (BrokerState.waiting, BrokerProblem.refused));
      r.observer.networkUp();
      // Off and on again does not make it sooner either.
      r.observer.configure(const ObserverSettings());
      r.observer.configure(on);
      r.pass(const Duration(minutes: 9, seconds: 58));
      expect((r.signed.length, r.broker.dials, r.at.$2), (1, 1, BrokerProblem.refused));
      r.broker.answer = (_) => 0;
      r.pass(const Duration(seconds: 3));
      expect((r.signed.length, r.broker.dials, r.at), (2, 2, (BrokerState.connected, null)));
      expect(r.broker.last.password, isNot(r.broker.sessions.first.password));
    });

    rig('a wrong password is tried every 10 minutes', (r) {
      r.broker.answer = (_) => MqttAnswer.badLogin;
      r.begin(const ObserverSettings(enabled: true, brokers: [typed]));
      r.pass(const Duration(minutes: 35));
      expect((r.broker.dials, r.at.$2), (4, BrokerProblem.refused));
    });

    rig('made anew 5 minutes before its end, without "offline"', (r) {
      r.begin();
      r.pass(const Duration(hours: 23, minutes: 54));
      expect((r.signed.length, r.broker.dials), (1, 1));
      r.pass(const Duration(minutes: 1, seconds: 1));
      expect((r.signed.length, r.broker.dials, r.at.$1), (2, 2, BrokerState.connected));
      expect([r.broker.statuses, r.broker.sessions.first.goodbye, r.broker.open.length], [['online', 'online'], true, 1]);
      r.pass(const Duration(hours: 23, minutes: 56));
      expect(r.signed, hasLength(3));
    });

    rig('a renewal that fails leaves the connection, and is tried again', (r) {
      r.begin();
      r.signFails = const CommandTimeout('sign_finish');
      r.pass(const Duration(hours: 23, minutes: 56));
      expect((r.signed.length, r.broker.dials, r.at.$1), (2, 1, BrokerState.connected));
      r.signFails = null;
      r.pass(const Duration(minutes: 5));
      expect((r.signed.length, r.broker.dials, r.at.$1), (3, 2, BrokerState.connected));
    });

    rig('firmware that cannot sign is asked again only in the next session', (r) {
      r.signFails = const RadioRefused('sign_start', ErrCode.unsupportedCmd);
      r.begin();
      r.pass(const Duration(hours: 1));
      expect((r.at.$2, r.signed.length, r.broker.dials), (BrokerProblem.cannotSign, 1, 0));
      r.signFails = null;
      r.observer.radioDown();
      r.radioComes();
      expect(r.at.$1, BrokerState.connected);
    });

    rig('signing failed: again after 5 minutes', (r) {
      r.signFails = const CommandTimeout('sign_data');
      r.begin();
      r.pass(const Duration(minutes: 4));
      expect((r.at.$2, r.signed.length), (BrokerProblem.signFailed, 1));
      r.signFails = null;
      r.pass(const Duration(minutes: 2));
      expect(r.at.$1, BrokerState.connected);
    });

    rig('the link was lost while signing: goes on when the radio is back', (r) {
      r.signFails = const LinkDown('sign_data', maybeDone: true);
      r.begin();
      expect(r.at.$2, BrokerProblem.radioAway);
      r.signFails = null;
      r.observer.radioDown();
      r.pass(const Duration(seconds: 20));
      expect(r.signed, hasLength(1));
      r.radioComes();
      expect(r.at.$1, BrokerState.connected);
    });
  });

  group('the radio goes away', () {
    rig('for a moment: nobody notices', (r) {
      r.begin();
      r.observer.radioDown();
      r.pass(const Duration(seconds: 50));
      r.radioComes();
      r.pass(const Duration(minutes: 2));
      expect([r.broker.dials, r.broker.statuses], [1, ['online']]);
    });

    rig('for longer: "offline"; back with the token it had', (r) {
      r.begin();
      r.observer.radioDown();
      r.pass(const Duration(seconds: 61));
      expect([r.broker.statuses, r.broker.last.goodbye, r.observer.brokers], [['online', 'offline'], true, isEmpty]);
      r.pass(const Duration(hours: 1));
      r.radioComes();
      expect([r.broker.statuses.last, r.signed.length], ['online', 1]);
    });

    rig('a link that comes and goes without a session does not put it off', (r) {
      r.begin();
      for (var i = 0; i < 7; i++) {
        r.observer.radioDown();
        r.pass(const Duration(seconds: 10));
      }
      expect(r.broker.statuses, ['online', 'offline']);
    });
  });

  test('in the engine: signs, publishes foreign channels too, says goodbye', () async {
    final radio = newRadio();
    final broker = FakeBroker();
    final phone = Phone(radio)..dial = broker.dial;
    await phone.openApp();
    await phone.app.updateObserver(enabled: true, iata: 'krk');
    await phone.app.saveObserverBroker(const ObserverBrokerWrite(preset: 'marwoj-analyzer'));
    phone.startService();
    final observer = phone.service!.engine.observer;
    await until(() => broker.statuses.isNotEmpty);
    expect(radio.commands, containsAllInOrder([Cmd.signStart, Cmd.signData, Cmd.signData, Cmd.signFinish]));

    radio.receiveChannel(0, 'Alice: hello');
    radio.hearPacket(PayloadType.grpTxt, List.filled(40, 0x77)); // no channel of ours
    radio.push([Push.logRx, 4, 0xA0, 0xC5, 0x01, 0x02]); // a version of the future
    await until(() => broker.packets.length == 3);
    expect([for (final p in broker.packets) p.json['route']], ['F', 'F', 'U']);
    await phone.messages(testChannel, (l) => l.length == 1);

    radio.reboot();
    await until(() => broker.dials == 1 && phone.service!.isLive);
    expect(broker.statuses, ['online']);
    await phone.stopService();
    expect([broker.statuses, broker.last.goodbye, observer.brokers], [['online', 'offline'], true, isEmpty]);
    await phone.dispose();
  });
}
