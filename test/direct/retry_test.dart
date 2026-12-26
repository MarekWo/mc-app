// Direct messages that get no answer: the tries, who ends them, and what a
// lost link, a restart or a sleeping phone does to them.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/engine/engine_wake.dart';
import 'package:mc_protocol/mc_protocol.dart' show Cmd, Resp;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late LogLines log;
  final dm = 'd:$alice';

  setUp(() {
    radio = newRadio()..answers = false;
    phone = Phone(radio);
    Log.sink = log = LogLines();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
  });

  Future<void> begin({int direct = 1, int flood = 1}) async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.app.setDmRetry({DmRetryField.directMaxRetries: direct, DmRetryField.directFloodRetries: flood});
  }

  Future<ChatMessage> shows(bool Function(ChatMessage m) ok) async =>
      (await phone.messages(dm, (l) => l.isNotEmpty && ok(l.last))).last;
  Future<ChatMessage> attempt(int n) => shows((m) => m.deliveryAttempt == n);
  Future<ChatMessage> status(String s) => shows((m) => m.deliveryStatus == s);

  /// Long enough for a try that must not come.
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 150));

  /// The next try is due.
  void due() => phone.later(const Duration(seconds: 61));

  test('N tries by the path, then by flood with the path dropped, then failed', () async {
    await begin();
    await phone.app.send(dm, 'hello');
    var m = await attempt(1);
    expect((m.deliveryMaxAttempts, m.deliveryPath), (3, 'a1b2'));
    phone.later(const Duration(seconds: 20)); // not yet
    await settle();
    expect(radio.sent, hasLength(1));
    phone.later(const Duration(seconds: 11));
    m = await attempt(2);
    expect((m.deliveryPath, radio.contacts[alice]!.path), ('a1b2', 'a1b2'));
    phone.later(const Duration(seconds: 31));
    m = await attempt(3);
    expect((m.deliveryPath, radio.contacts[alice]!.outPathLen), (null, null));
    expect((await phone.app.watchContact(alice).first)!.path, isNull);
    phone.later(const Duration(seconds: 31)); // a flood waits longer
    await settle();
    expect((await status('pending')).deliveryAttempt, 3);
    phone.later(const Duration(seconds: 30));
    await status('failed');
    expect(radio.sent.map((s) => s.attempt), [0, 1, 2]);
    // The receiver knows a repeat by its time.
    expect(radio.sent.map((s) => s.timestamp).toSet(), hasLength(1));
    due();
    await settle();
    expect(radio.sent, hasLength(3));
  });

  test('"keep path" never floods', () async {
    await begin(direct: 2);
    await phone.app.setKeepPath(alice, true);
    await phone.app.send(dm, 'hello');
    expect((await attempt(1)).deliveryMaxAttempts, 3);
    for (final n in [2, 3]) {
      due();
      await attempt(n);
    }
    due();
    await status('failed');
    expect(radio.sent, hasLength(3));
    expect(radio.contacts[alice]!.path, 'a1b2');
  });

  test('without a path: flood only, as many as set', () async {
    radio.contacts[alice] = radio.contacts[alice]!.copyWith(noPath: true);
    await begin();
    await phone.app.setDmRetry(const {DmRetryField.floodMaxRetries: 1});
    await phone.app.send(dm, 'hello');
    expect((await attempt(1)).deliveryMaxAttempts, 2);
    due();
    await attempt(2);
    due();
    await status('failed');
    expect(radio.commands, isNot(contains(Cmd.resetPath)));
  });

  test('an answer ends the tries, whichever try it is for', () async {
    await begin(direct: 3);
    await phone.app.send(dm, 'hello');
    await attempt(1);
    due();
    await attempt(2);
    radio.confirm(radio.sent.first.ack);
    expect((await status('delivered')).deliveryAttempt, 1);
    due();
    await settle();
    expect(radio.sent, hasLength(2));
  });

  test('cancelled: no more tries, and an answer still counts', () async {
    await begin(direct: 3);
    await phone.app.send(dm, 'hello');
    final m = await attempt(1);
    expect(await phone.app.cancelDmRetry(m.id), isTrue);
    await status('failed');
    expect(await phone.app.cancelDmRetry(m.id), isFalse);
    due();
    await settle();
    expect(radio.sent, hasLength(1));
    expect(phone.wake.until, isNull);
    radio.confirm(radio.sent.single.ack);
    await status('delivered');
  });

  test('the radio is away when a try is due: it goes out when it is back', () async {
    await begin();
    await phone.app.send(dm, 'hello');
    await attempt(1);
    radio.reachable = false;
    radio.dropLink();
    await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.connecting);
    due();
    await settle();
    expect((await status('pending')).deliveryAttempt, 1);
    radio.reachable = true;
    await attempt(2);
    expect(radio.sent.map((s) => s.attempt), [0, 1]);
  });

  test('away for too long: failed, nothing is sent late', () async {
    await begin();
    await phone.app.send(dm, 'hello');
    await attempt(1);
    radio.reachable = false;
    radio.dropLink();
    await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.connecting);
    due();
    await settle();
    phone.later(const Duration(minutes: 11));
    await status('failed');
    radio.reachable = true;
    await phone.live();
    await settle();
    expect(radio.sent, hasLength(1));
  });

  test('a restart in the middle goes on where it was', () async {
    await begin();
    await phone.app.send(dm, 'hello');
    await attempt(1);
    due();
    await attempt(2);
    await phone.stopService();
    phone.serviceAhead += const Duration(seconds: 61);
    phone.startService();
    await attempt(3);
    expect(radio.contacts[alice]!.outPathLen, isNull);
    due();
    await status('failed');
    expect(radio.sent.map((s) => s.attempt), [0, 1, 2]);
  });

  test('the link breaks after a try went out: it counts, and its answer too', () async {
    await begin(direct: 3);
    await phone.app.send(dm, 'hello');
    await attempt(1);
    radio.lose = (f) {
      if (f[0] != Resp.sent) return false;
      radio.lose = null;
      radio.dropLink();
      return true;
    };
    due();
    await attempt(2);
    await phone.live();
    expect(radio.sent, hasLength(2));
    radio.confirm(radio.sent.last.ack);
    expect((await status('delivered')).deliveryAttempt, 2);
  });

  test('the contact is gone from the radio: failed at the next try', () async {
    await begin(direct: 3);
    await phone.app.send(dm, 'hello');
    await attempt(1);
    radio.contacts.remove(alice);
    due();
    await status('failed');
    expect((await phone.app.watchContact(alice).first)!.onDevice, isFalse);
  });

  test('more than four tries: the last one is known by its code too', () async {
    await begin(direct: 5, flood: 0);
    await phone.app.send(dm, 'hello');
    for (var n = 1; n <= 6; n++) {
      await attempt(n);
      if (n < 6) due();
    }
    expect(radio.sent.map((s) => s.attempt), [0, 1, 2, 3, 4, 5]);
    radio.confirm(radio.sent.last.ack);
    await status('delivered');
  });

  test('the answer that wakes the phone after the deadline stops the next try', () async {
    await begin(direct: 0); // the next one would drop the path
    await phone.app.send(dm, 'hello');
    await attempt(1);
    phone.serviceAhead += const Duration(seconds: 61); // slept: no timer ran
    radio.confirm(radio.sent.single.ack);
    await status('delivered');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(radio.sent, hasLength(1));
    expect(radio.contacts[alice]!.path, 'a1b2');
  });

  test('cancelled while a try is being prepared: it does not go out', () async {
    await begin(direct: 0);
    await phone.app.send(dm, 'hello');
    final m = await attempt(1);
    Future<bool>? stopped;
    radio.ignore = (f) {
      if (f[0] == Cmd.resetPath) stopped = phone.service!.engine.cancelRetry(int.parse(m.id.substring(3)));
      return false;
    };
    due();
    await status('failed');
    expect(await stopped, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(radio.sent, hasLength(1));
  });

  test('a lost answer to the path reset does not use up the flood try', () async {
    phone.startService(commandTimeout: const Duration(milliseconds: 100));
    await phone.openApp();
    await phone.live();
    await phone.app.setDmRetry(const {DmRetryField.directMaxRetries: 0, DmRetryField.directFloodRetries: 1});
    await phone.app.send(dm, 'hello');
    await attempt(1);
    var lost = 0;
    radio.ignore = (f) => f[0] == Cmd.resetPath && lost++ == 0;
    due();
    expect((await attempt(2)).deliveryPath, isNull);
    expect((lost, radio.sent.length, radio.contacts[alice]!.outPathLen), (2, 2, null));
  });

  test('the processor is kept awake until the step after a send, and let go', () async {
    await begin(direct: 1, flood: 0);
    await phone.app.send(dm, 'hello');
    await attempt(1);
    final first = phone.wake.until!;
    expect(first.difference(DateTime.now()).inSeconds, inInclusiveRange(28, 33));
    due();
    await attempt(2);
    expect(phone.wake.until!.isAfter(first), isTrue);
    due();
    await status('failed');
    expect(phone.wake.until, isNull);
    await phone.app.send(dm, 'hello again');
    await shows((m) => m.deliveryAttempt == 1 && m.text == 'hello again');
    expect(phone.wake.until, isNotNull);
    await phone.stopService();
    expect(phone.wake.until, isNull);
  });

  group('saved paths', () {
    /// The way of every send, as the radio had it.
    late List<String?> ways;
    setUp(() {
      ways = [];
      radio.ignore = (f) {
        if (f[0] == Cmd.sendTxtMsg) ways.add(radio.contacts[alice]!.outPathLen == null ? null : radio.contacts[alice]!.path);
        return false;
      };
    });

    Future<void> set(Map<DmRetryField, int> s) => phone.app.setDmRetry(s);
    Future<void> save(String path, {bool primary = false}) => phone.app.addSavedPath(alice, path, 1, primary: primary);
    Future<void> onRadio(String? path) =>
        until(() => (radio.contacts[alice]!.outPathLen == null ? null : radio.contacts[alice]!.path) == path);

    /// Runs [m] from the attempt shown to its end.
    Future<void> toTheEnd(int attempts, {int from = 1}) async {
      for (var n = from; n <= attempts; n++) {
        await attempt(n);
        due();
      }
      await status('failed');
    }

    test('a path: by it, by each other saved one, the primary first, by flood; then the primary goes back', () async {
      await begin();
      await set(const {DmRetryField.directMaxRetries: 2, DmRetryField.floodMaxRetries: 1});
      await save('c3');
      await save('a1b2'); // the one it has: not tried twice
      await save('d4', primary: true);
      await phone.app.send(dm, 'hello');
      expect((await attempt(1)).deliveryMaxAttempts, 8);
      await toTheEnd(8);
      expect(ways, ['a1b2', 'a1b2', 'a1b2', 'd4', 'd4', 'c3', 'c3', null]);
      await onRadio('d4');
      expect(radio.sent.map((s) => s.timestamp).toSet(), hasLength(1));
      expect((await phone.app.watchContact(alice).firstWhere((c) => c!.path == 'd4'))!.hashSize, 1);
    });

    test('"keep path": the saved ones, but no flood', () async {
      await begin(direct: 1);
      await phone.app.setKeepPath(alice, true);
      await save('c3');
      await phone.app.send(dm, 'hello');
      await toTheEnd(3);
      expect(ways, ['a1b2', 'a1b2', 'c3']);
      expect(radio.commands, isNot(contains(Cmd.resetPath)));
    });

    test('no path: by flood first, then by the saved ones', () async {
      radio.contacts[alice] = radio.contacts[alice]!.copyWith(noPath: true);
      await begin();
      await set(const {DmRetryField.directMaxRetries: 0, DmRetryField.floodMaxRetries: 1});
      await save('c3');
      await save('d4');
      await phone.app.send(dm, 'hello');
      await toTheEnd(4);
      // No direct retries still means one try by each.
      expect(ways, [null, null, 'c3', 'd4']);
      await onRadio('c3'); // none is marked: the first one
    });

    test('delivered on a saved path: the primary goes back at once', () async {
      await begin(direct: 1);
      await save('d4', primary: true);
      await save('c3');
      await phone.app.send(dm, 'hello');
      for (var n = 1; n < 4; n++) {
        await attempt(n);
        due();
      }
      expect((await attempt(4)).deliveryPath, 'c3');
      radio.confirm(radio.sent.last.ack);
      await status('delivered');
      await onRadio('d4');
    });

    test('delivered on the path it had: nothing is changed', () async {
      await begin(direct: 1);
      await save('d4', primary: true);
      await phone.app.send(dm, 'hello');
      await attempt(1);
      radio.confirm(radio.sent.last.ack);
      await status('delivered');
      await settle();
      expect(radio.contacts[alice]!.path, 'a1b2');
    });

    test('cancelled on a saved path: the primary goes back', () async {
      await begin(direct: 0);
      await save('d4', primary: true);
      await save('c3');
      await phone.app.send(dm, 'hello');
      await attempt(1);
      due();
      await attempt(2);
      due();
      final m = await attempt(3);
      expect(radio.contacts[alice]!.path, 'c3');
      await phone.app.cancelDmRetry(m.id);
      await onRadio('d4');
    });

    test('the radio is away at the end: the primary goes back when it is there again', () async {
      await begin(direct: 0);
      await phone.app.setKeepPath(alice, true);
      await save('d4', primary: true);
      await save('c3');
      await phone.app.send(dm, 'hello');
      await attempt(1);
      due();
      await attempt(2);
      due();
      final m = await attempt(3);
      radio.reachable = false;
      radio.dropLink();
      await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.connecting);
      await phone.app.cancelDmRetry(m.id);
      await phone.stopService(); // remembered over a restart too
      expect(radio.contacts[alice]!.path, 'c3');
      radio.reachable = true;
      phone.startService();
      await onRadio('d4');
    });

    test('a restart in the middle goes on with the same plan', () async {
      await begin(direct: 1);
      await phone.app.setKeepPath(alice, true);
      await save('c3');
      await save('d4');
      await phone.app.send(dm, 'hello');
      await attempt(1);
      due();
      await attempt(2);
      due();
      await attempt(3);
      for (final p in await phone.app.savedPaths(alice)) {
        await phone.app.deleteSavedPath(alice, p.id);
      }
      await phone.stopService();
      phone.serviceAhead += const Duration(seconds: 61);
      phone.startService();
      await attempt(4);
      due();
      await status('failed');
      expect(ways, ['a1b2', 'a1b2', 'c3', 'd4']);
    });

    test('two messages at once: each goes its own way, the primary goes back after both', () async {
      await begin(direct: 1);
      await phone.app.setKeepPath(alice, true);
      await save('d4', primary: true);
      await save('c3');
      await phone.app.send(dm, 'hello');
      await attempt(1);
      due();
      await attempt(2);
      due();
      await attempt(3); // on d4
      await phone.app.send(dm, 'hello two');
      await shows((m) => m.text == 'hello two' && m.deliveryAttempt == 1);
      // It takes the path it finds for its own, so only c3 is left to try. While
      // the first one is on c3, so are its tries by "its own".
      due();
      await shows((m) => m.text == 'hello two' && m.deliveryAttempt == 2);
      due();
      await shows((m) => m.text == 'hello two' && m.deliveryAttempt == 3);
      due();
      await phone.messages(dm, (l) => l.length == 2 && l.every((m) => m.deliveryStatus == 'failed'));
      await onRadio('d4');
      expect(ways.where((w) => w == 'c3').length, greaterThanOrEqualTo(2));
    });

    test('a path the user sets meanwhile is not taken back', () async {
      await begin(direct: 0);
      await phone.app.setKeepPath(alice, true);
      await save('d4', primary: true);
      await phone.app.send(dm, 'hello');
      await attempt(1);
      due();
      await attempt(2);
      await phone.app.setPath(alice, 'e5', 1);
      due();
      await status('failed');
      await settle();
      expect(radio.contacts[alice]!.path, 'e5');
    });

    test('and the tries still to come go by it', () async {
      await begin(direct: 1);
      await save('d4', primary: true);
      await save('c3');
      await phone.app.send(dm, 'hello');
      await attempt(1);
      due();
      await attempt(2);
      due();
      final m = await attempt(3); // on d4; c3 and three floods to come
      expect(m.deliveryMaxAttempts, 7);
      await phone.app.setPath(alice, 'e5', 1);
      due();
      await toTheEnd(7, from: 4);
      await settle();
      expect(ways, ['a1b2', 'a1b2', 'd4', 'e5', 'e5', 'e5', 'e5']);
      expect(radio.contacts[alice]!.path, 'e5');
    });

    test('every saved path deleted meanwhile: not left on a deleted one', () async {
      await begin(direct: 0);
      await phone.app.setKeepPath(alice, true);
      await save('c3');
      await phone.app.send(dm, 'hello');
      await attempt(1);
      due();
      await attempt(2);
      await phone.app.deleteSavedPath(alice, (await phone.app.savedPaths(alice)).single.id);
      due();
      await status('failed');
      await onRadio(null);
    });

    test('a lost answer to the change of the path does not use up the try', () async {
      phone.startService(commandTimeout: const Duration(milliseconds: 100));
      await phone.openApp();
      await phone.live();
      await set(const {DmRetryField.directMaxRetries: 0});
      await save('c3');
      await phone.app.send(dm, 'hello');
      await attempt(1);
      var lost = 0;
      radio.ignore = (f) => f[0] == Cmd.addUpdateContact && lost++ == 0;
      due();
      expect((await attempt(2)).deliveryPath, 'c3');
      expect(radio.sent, hasLength(2));
    });

    test('kept in order, each once; the list needs no radio', () async {
      await phone.openApp();
      await expectLater(phone.app.addSavedPath(alice, 'c3', 1), throwsA(isA<ActionFailed>()));
      phone.startService();
      await phone.live();
      await save('C3');
      await phone.app.addSavedPath(alice, 'c3d4', 2, label: ' far ', primary: true);
      Matcher fails(String code) => throwsA(isA<ActionFailed>().having((e) => e.code, 'code', code));
      await expectLater(save('c3'), fails('duplicate_path'));
      for (final (path, size) in [('', 1), ('c3d', 1), ('c3', 2), ('zz', 1), ('c3', 4), ('c3' * 64, 1)]) {
        await expectLater(phone.app.addSavedPath(alice, path, size), fails('invalid_input'));
      }
      var l = await phone.app.savedPaths(alice);
      expect(l.map((p) => (p.path, p.hashSize, p.label, p.primary)), [('c3', 1, '', false), ('c3d4', 2, 'far', true)]);
      await phone.app.setPrimaryPath(alice, l.first.id);
      expect((await phone.app.savedPaths(alice)).map((p) => p.primary), [true, false]);
      await phone.app.applySavedPath(alice, l.last.id);
      expect((radio.contacts[alice]!.path, radio.contacts[alice]!.outPathLen!.hashSize), ('c3d4', 2));
      await phone.app.deleteSavedPath(alice, l.first.id);
      await expectLater(phone.app.applySavedPath(alice, l.first.id), fails('not_known'));
      l = await phone.app.savedPaths(alice);
      expect(l.single.path, 'c3d4');
      await phone.app.deleteContact(alice, 'all');
      expect(await phone.app.savedPaths(alice), isEmpty);
    });
  });

  group('alarm', () {
    test('set for the step after a send, taken back with the answer', () async {
      await begin();
      expect(phone.wake.alarmAt, isNull);
      await phone.app.send(dm, 'hello');
      await attempt(1);
      expect(phone.wake.alarmAt!.difference(DateTime.now()).inSeconds, inInclusiveRange(30, 34));
      radio.confirm(radio.sent.single.ack);
      await status('delivered');
      await until(() => phone.wake.alarmAt == null);
    });

    test('it wakes a sleeping phone for the next try', () async {
      await begin();
      await phone.app.send(dm, 'hello');
      await attempt(1);
      phone.serviceAhead += const Duration(seconds: 33); // slept: no timer ran
      phone.wake.ring();
      await attempt(2);
      expect(phone.wake.alarmAt, isNotNull);
      await phone.stopService();
      expect(phone.wake.alarmAt, isNull);
    });

    test('a radio that is away wakes the phone no more than once', () async {
      await begin();
      await phone.app.send(dm, 'hello');
      await attempt(1);
      radio.reachable = false;
      radio.dropLink();
      await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.connecting);
      phone.serviceAhead += const Duration(seconds: 33);
      phone.wake.ring();
      await until(() => phone.wake.alarmAt == null);
    });
  });

  group('WakePlan', () {
    var now = DateTime(2026);
    late FakeWake wake;
    late WakePlan plan;
    setUp(() {
      now = DateTime(2026);
      wake = FakeWake();
      plan = WakePlan(wake, () => now);
    });

    test('the default flood tries are covered to the end', () {
      for (var i = 0; i < 4; i++) {
        final due = now.add(Duration(seconds: DmRetrySettings.defaults[DmRetryField.floodInterval]));
        plan.sent(1, due);
        expect(wake.until!.isAfter(due), isTrue);
        now = due.add(const Duration(seconds: 3)); // the radio takes its time
      }
    });

    test('75 s for a try at most, five minutes for a message', () {
      plan.sent(1, now.add(const Duration(minutes: 5)));
      expect(wake.until, now.add(const Duration(seconds: 75)));
      final start = now;
      now = now.add(const Duration(seconds: 270));
      plan.sent(1, now.add(const Duration(seconds: 60)));
      expect(wake.until, start.add(const Duration(minutes: 5)));
      now = now.add(const Duration(seconds: 60));
      plan.sent(1, now.add(const Duration(seconds: 60)));
      expect(wake.until, isNull);
    });

    test('a step has its time also after those five minutes', () {
      plan.sent(1, now.add(const Duration(seconds: 30)));
      now = now.add(const Duration(minutes: 9));
      plan.busy(1);
      expect(wake.until, now.add(WakePlan.perStep));
      plan.done(1);
      expect(wake.until, isNull);
    });

    test('the last of several messages counts', () {
      plan.sent(1, now.add(const Duration(seconds: 30)));
      plan.sent(2, now.add(const Duration(seconds: 10)));
      expect(wake.until, now.add(const Duration(seconds: 32)));
      plan.done(1);
      expect(wake.until, now.add(const Duration(seconds: 12)));
      plan.done(2);
      expect(wake.until, isNull);
      final n = wake.asked.length;
      plan.done(2);
      plan.clear();
      expect(wake.asked, hasLength(n));
    });
  });
}
