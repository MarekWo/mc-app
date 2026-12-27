// Questions to other nodes over a radio of the phone's own: trace, ping,
// discovery and the telemetry of a contact, through the app's MeshBackend.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/engine/radio_engine.dart' show questionQueue;
import 'package:mc_protocol/mc_protocol.dart' show Cmd, RadioContact, Resp, bytesEqual, regionKey;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

final rpt = 'c3' * 32;

Matcher failsWith(String code, {bool maybeDone = false}) =>
    throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', (code, maybeDone)));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late LogLines log;

  setUp(() async {
    radio = newRadio()..addContact(RadioContact(publicKey: bob, name: 'Bob', type: 1, lastMod: 100));
    phone = Phone(radio);
    Log.sink = log = LogLines();
    phone.startService();
    await phone.openApp();
    await phone.live();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
  });

  // 4.1 V, padded as the encryption does it.
  const volts = [1, 116, 0x01, 0x9A, 0, 0, 0, 0];
  Future<void> asked(int n) => until(() => radio.asked.length == n);

  group('trace and ping', () {
    test('hops of one and of two bytes, the way back last', () async {
      var r = await (await phone.app.trace('5E, d1,5e')).result;
      expect([for (final h in r.hops) (h.hash, h.snr)], [('5e', 5.0), ('d1', 3.5), ('5e', 2.0), (null, 4.5)]);
      r = await (await phone.app.trace('5e34,d103')).result;
      expect([for (final h in r.hops) h.hash], ['5e34', 'd103', null]);
      expect(radio.traces, ['5ed15e', '5e34d103']);
    });

    test('what cannot be sent is not sent', () async {
      await expectLater((await phone.app.trace('5e,d103')).result, failsWith('invalid_input'));
      await expectLater((await phone.app.trace('')).result, failsWith('invalid_input'));
      await expectLater((await phone.app.trace(List.filled(20, 'aabbccdd11223344').join(','))).result, failsWith('trace_too_long'));
      expect(radio.traces, isEmpty);
    });

    test('an answer to another trace is not taken; none at all is said in time', () async {
      radio.traceComesBack = false;
      final op = await phone.app.trace('5e');
      await until(() => radio.traces.length == 1);
      radio.traced(radio.lastTag ^ 1, [0x5E], 1);
      var over = false;
      op.result.then((_) {}, onError: (_) {}).whenComplete(() => over = true).ignore();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(over, isFalse);
      phone.later(const Duration(seconds: 6));
      await expectLater(op.result, failsWith('radio_timeout'));
    });

    test('a sleeping phone: the answer that wakes it still counts', () async {
      radio.traceComesBack = false;
      final op = await phone.app.trace('5e');
      await until(() => radio.traces.length == 1);
      final tag = radio.lastTag;
      phone.later(const Duration(minutes: 2)); // something else woke it first
      radio.traced(tag, [0x5E], 1);
      expect((await op.result).hops, hasLength(2));
      expect(phone.wake.until, isNull);
    });

    test('ping: a trace of one hop, as long as the radio\'s own hops', () async {
      radio
        ..addContact(RadioContact(publicKey: rpt, name: 'Rpt', type: 2, lastMod: 101))
        ..hashMode = 2;
      radio.dropLink();
      await phone.live();
      await until(() => phone.service!.engine.link.name == 'live');
      final p = await (await phone.app.ping(rpt)).result;
      expect((p.name, p.hash, p.snrThere, p.snrBack), ('Rpt', 'c3c3c3c3', 5.0, 4.5));
      expect(p.rttMs, greaterThan(0));
    });
  });

  group('discovery', () {
    test('those that answer, once each, of the type asked for', () async {
      radio
        ..addNode(SimNode(rpt, snr: 7.5, snrThere: -3))
        ..addNode(SimNode('d4' * 32))
        ..addNode(SimNode('e5' * 32, type: 3));
      final op = await phone.app.discoverNodes(type: NodeType.repeater);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      radio
        ..discovered(radio.nodes[rpt]!, radio.lastTag)
        ..discovered(radio.nodes['e5' * 32]!, radio.lastTag ^ 1); // someone else's
      await Future<void>.delayed(const Duration(milliseconds: 50));
      phone.later(const Duration(seconds: 13));
      final found = await op.result;
      expect([for (final n in found) (n.key, n.type, n.snr, n.snrThere, n.rssi)], [
        ('c3' * 8, NodeType.repeater, 7.5, -3.0, -90),
        ('d4' * 8, NodeType.repeater, 5.0, 6.0, -90),
      ]);
    });

    test('the link goes: those found until then count', () async {
      radio.addNode(SimNode(rpt));
      final op = await phone.app.discoverNodes();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      radio.dropLink();
      expect((await op.result).single.key, 'c3' * 8);
    });

    test('nobody there is an answer too; answers without end are not waited for', () async {
      var op = await phone.app.discoverNodes();
      await until(() => radio.commands.contains(Cmd.sendControlData));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      phone.later(const Duration(seconds: 10)); // a slow one may still answer
      phone.later(const Duration(seconds: 3));
      expect(await op.result, isEmpty);
      radio.commands.clear();
      op = await phone.app.discoverNodes();
      await until(() => radio.commands.contains(Cmd.sendControlData));
      var over = false;
      op.result.whenComplete(() => over = true).ignore();
      for (var i = 0; i < 12 && !over; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        radio.discovered(SimNode('${10 + i}' * 32), radio.lastTag);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        phone.later(const Duration(seconds: 4));
      }
      expect((await op.result).length, inInclusiveRange(7, 9));
    });
  });

  group('telemetry of a contact', () {
    test('asked, told and kept', () async {
      radio.addNode(SimNode(alice, answer: (_) => volts));
      expect(await phone.app.cachedTelemetry(alice), isNull);
      final v = await (await phone.app.contactTelemetry(alice)).result;
      expect([for (final x in v) (x.channel, x.type, x.value)], [(1, 'voltage', 4.1)]);
      expect(radio.asked.single.$1, alice);
      expect(radio.asked.single.$2.take(5), [3, 0, 0, 0, 0]);
      CachedTelemetry? kept;
      for (var i = 0; i < 100 && kept == null; i++) {
        kept = await phone.app.cachedTelemetry(alice);
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(kept!.values.single.value, 4.1);
      expect(kept.receivedAt.difference(DateTime.now()).inSeconds.abs(), lessThan(5));
      // It goes with the contact.
      await phone.app.deleteContact(alice, 'all');
      expect(await phone.app.cachedTelemetry(alice), isNull);
    });

    test('one question at a time: the second waits for the first', () async {
      radio
        ..addNode(SimNode(alice))
        ..addNode(SimNode(bob, answer: (_) => volts));
      final first = await phone.app.contactTelemetry(alice);
      await asked(1);
      final tag = radio.lastTag;
      final second = await phone.app.contactTelemetry(bob);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(radio.asked, hasLength(1));
      radio
        ..answered(tag ^ 1, [1, 116, 0, 1, 0, 0]) // nobody asked for this
        ..answered(tag, volts);
      expect((await first.result).single.value, 4.1);
      expect((await second.result).single.value, 4.1);
      expect([for (final a in radio.asked) a.$1], [alice, bob]);
    });

    test('cancelled while it waits for its turn: never sent, and the next one goes', () async {
      radio
        ..addNode(SimNode(alice))
        ..addNode(SimNode(bob, answer: (_) => volts));
      final first = await phone.app.contactTelemetry(alice);
      await asked(1);
      final second = await phone.app.contactTelemetry(bob);
      final third = await phone.app.contactTelemetry(bob);
      await second.cancel();
      await expectLater(second.result, failsWith('cancelled'));
      expect(radio.asked, hasLength(1));
      await first.cancel();
      await expectLater(first.result, failsWith('cancelled'));
      expect((await third.result), hasLength(1));
      expect(radio.asked, hasLength(2));
      expect(questionQueue, lessThan(const Duration(minutes: 3)));
    });

    test('cancelled while the radio is still busy: said at once, and not sent later', () async {
      await phone.stopService();
      phone.startService(commandTimeout: const Duration(milliseconds: 400));
      await phone.serviceLive();
      radio.addNode(SimNode(alice, answer: (_) => volts));
      var lost = 0;
      radio.lose = (f) => f[0] == Resp.sent && lost++ == 0;
      final first = await phone.app.contactTelemetry(alice);
      await until(() => lost == 1);
      final time = Stopwatch()..start();
      await first.cancel();
      await expectLater(first.result, failsWith('cancelled'));
      expect(time.elapsedMilliseconds, lessThan(200));
      // The slot is held until the radio is free again.
      expect(await (await phone.app.contactTelemetry(alice)).result, hasLength(1));
      expect(time.elapsedMilliseconds, greaterThan(300));
      expect(radio.asked, hasLength(2));
    });

    test('the link goes: said at once, also to the one that waits; the next session asks anew', () async {
      radio.addNode(SimNode(alice));
      final first = await phone.app.contactTelemetry(alice);
      await asked(1);
      final second = await phone.app.contactTelemetry(alice);
      radio
        ..reachable = false
        ..dropLink();
      await expectLater(first.result, failsWith('radio_offline'));
      await expectLater(second.result, failsWith('radio_offline'));
      radio
        ..reachable = true
        ..nodes[alice]!.answer = (_) => volts;
      await phone.live();
      expect(await (await phone.app.contactTelemetry(alice)).result, hasLength(1));
    });

    test('the service ends or is not there', () async {
      radio.addNode(SimNode(alice));
      final op = await phone.app.contactTelemetry(alice);
      await asked(1);
      await phone.stopService();
      await expectLater(op.result, failsWith('radio_offline'));
      phone.backend.engineGone();
      await expectLater((await phone.app.contactTelemetry(alice)).result, failsWith('radio_offline'));
    });

    test('no answer, and a contact the radio does not have', () async {
      radio.addNode(SimNode(alice));
      final op = await phone.app.contactTelemetry(alice);
      await asked(1);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      phone.later(const Duration(seconds: 17));
      await expectLater(op.result, failsWith('radio_timeout'));
      radio.contacts.remove(bob);
      await expectLater((await phone.app.contactTelemetry(bob)).result, failsWith('not_on_device'));
      expect((await phone.app.watchContact(bob).first)!.onDevice, isFalse);
    });

    test('never in the region of a channel message sent at that moment', () async {
      radio.addNode(SimNode(alice, answer: (_) => volts));
      await phone.app.addRegion('pl');
      await phone.app.setChannelRegion(testChannel, 'pl');
      // The region is set, but its answer gets lost: it stays a while, and the
      // question comes in just then.
      await phone.stopService();
      phone.startService(commandTimeout: const Duration(milliseconds: 200));
      await phone.serviceLive();
      var lost = 0;
      radio.lose = (f) => f[0] == Resp.ok && radio.commands.last == Cmd.setFloodScope && radio.scope != null && lost++ == 0;
      await phone.app.send(testChannel, 'hello region');
      await until(() => lost == 1);
      await (await phone.app.contactTelemetry(alice)).result;
      await until(() => radio.sent.isNotEmpty);
      expect(bytesEqual(radio.sent.single.scope!, regionKey('pl')), isTrue);
      expect(radio.asked.single.$3, isNull);
    });
  });

  test('the answer of a node\'s console is no message: not stored, no alert, nothing in the log', () async {
    radio
      ..receiveCli(alice, 'guest password is hello123')
      ..receiveDirect(alice, 'hello after');
    final m = await phone.messages('d:$alice', (m) => m.isNotEmpty);
    expect(texts(m), ['hello after']);
    expect(phone.alerts, hasLength(1));
    expect((await phone.app.searchMessages('password')).hits, isEmpty);
  });
}
