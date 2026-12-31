// Moving contacts from a radio of the phone's own to the phone. The rules have
// the vectors of mc-webui, tests/test_contact_cleanup_rules.py.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/bulk_push.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/contact_cleanup.dart';
import 'package:mc_protocol/mc_protocol.dart' show Cmd, RadioContact;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';
import 'mesh_questions_test.dart' show failsWith;

final clock = DateTime.utc(2025, 12, 17, 19, 33);
final now = clock.millisecondsSinceEpoch ~/ 1000;
const day = 86400;
const krakow = (lat: 50.06, lon: 19.94), warsaw = (lat: 52.23, lon: 21.01);
String key(int n) => n.toRadixString(16).padLeft(2, '0') * 32;

Contact node(int n,
        {String? name, int? seen = -100 * day, int? first, NodeType type = NodeType.chat, ({double lat, double lon})? at}) =>
    Contact(
        publicKey: key(n), name: name ?? 'N$n', type: type, onDevice: true, firstSeen: first == null ? null : now + first,
        lastSeen: seen == null ? null : now + seen, lat: at?.lat, lon: at?.lon);

List<String> picked(List<Contact> nodes, CleanupFilters f,
        {Map<String, List<String>> holds = const {}, ({double lat, double lon})? own = krakow}) =>
    [for (final c in selectCleanup(nodes, f, holds, now: clock, own: own).contacts) c.name];

void main() {
  group('rules', () {
    test('no filter: everything that is not kept, the longest silent first', () {
      final nodes = [node(1, seen: -5), node(2, seen: null), node(3)];
      expect(picked(nodes, const CleanupFilters()), ['N2', 'N3', 'N1']);
      final p = selectCleanup(nodes, const CleanupFilters(), {
        key(1): ['protected', 'room'],
        key(2): ['room'],
      }, now: clock);
      expect([for (final c in p.contacts) c.name], ['N3']);
      expect(p.keptBack, 2);
      expect(p.keptReasons, {'protected': 1, 'room': 2});
    });

    test('names ignore case', () {
      final nodes = [node(1, name: 'Żółw RPT'), node(2, name: 'żółw'), node(3, name: '')];
      expect(picked(nodes, const CleanupFilters(nameContains: 'ŻÓŁ')), ['Żółw RPT', 'żółw']);
      expect(picked(nodes, const CleanupFilters(nameContains: 'żół', nameExcludes: 'rpt')), ['żółw']);
      expect(picked(nodes, const CleanupFilters(nameExcludes: 'żółw')), ['']);
    });

    test('a missing or future date is not inactivity', () {
      final nodes = [node(1, seen: null), node(2, seen: day), node(3, seen: -30 * day), node(4, seen: -30 * day - 1)];
      expect(picked(nodes, const CleanupFilters(notHeardDays: 30)), ['N4']);
    });

    test('distance needs both positions', () {
      final nodes = [node(1, at: warsaw), node(2), node(3, at: krakow)];
      expect(picked(nodes, const CleanupFilters(fartherThanKm: 250)), ['N1']);
      expect(picked(nodes, const CleanupFilters(fartherThanKm: 260)), isEmpty);
      expect(() => picked(nodes, const CleanupFilters(fartherThanKm: 1), own: null),
          throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'own_position_unknown')));
      expect(picked(nodes, const CleanupFilters(noPosition: true), own: null), ['N2']);
    });

    test('of one name the one heard last stays', () {
      final nodes = [
        node(1, name: 'A', seen: -9), node(2, name: ' A ', seen: -5), node(3, name: 'A', seen: -5), node(4, name: 'a'),
        node(5, name: '', seen: -99), node(6, name: '', seen: -98), node(7, name: 'A', seen: null),
      ];
      final p = selectCleanup(nodes, const CleanupFilters(sameName: true), const {}, now: clock);
      expect((p.contacts.single.publicKey, p.contacts.single.newerLastSeen), (key(1), now - 5));
    });

    test('all that is set must match; one day only when it is over', () {
      final nodes = [
        node(1, type: NodeType.repeater, at: warsaw, first: -100 * day - 60),
        node(2, at: warsaw, first: -200 * day),
        node(3, type: NodeType.repeater, at: warsaw, seen: 0, first: -60),
      ];
      expect(picked(nodes, const CleanupFilters(types: {NodeType.repeater}, fartherThanKm: 100, notHeardDays: 30)), ['N1']);
      expect(picked(nodes, const CleanupFilters(heardOneDay: true)), ['N1']);
    });
  });

  group('on the radio', () {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    late SimRadio radio;
    late Phone phone;
    late LogLines log;

    setUp(() async {
      radio = newRadio(); // Alice is a favourite
      for (var i = 1; i <= 9; i++) {
        radio.addContact(RadioContact(publicKey: key(i), name: 'N$i', type: i == 5 || i == 7 ? 2 : (i == 6 ? 3 : 1), lastMod: 100 + i));
      }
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

    Future<CleanupPreview> preview() => phone.app.previewCleanup(CleanupScope.device, const CleanupFilters());

    test('what stays, and why; the rest moves to the phone and can go back', () async {
      await phone.app.setContactState(key(1), protected: true);
      radio.receiveDirect(key(2), 'hello');
      await phone.messages('d:${key(2)}', (m) => m.length == 1);
      await phone.app.addSavedPath(key(3), '05', 1); // through N5
      await phone.app.setContactState(key(8), blocked: true);
      radio.addNode(SimRoom(key(6)));
      await phone.app.loginRoom(key(6), 'room');
      final p = await preview();
      expect(p.keptReasons, {'favourite': 1, 'protected': 1, 'direct_messages': 1, 'own_paths': 1, 'saved_path': 1, 'room': 1});
      expect({for (final c in p.contacts) c.name}, {'N4', 'N7', 'N8', 'N9'});

      final op = await phone.app.cleanupContacts(p.scope, [for (final c in p.contacts) c.publicKey, key(1)]);
      final steps = <OpProgress>[];
      op.progress.listen(steps.add);
      final r = await op.result;
      expect((r.deleted, r.failed, r.cancelled), (4, 1, false));
      expect((r.failures.single.name, r.failures.single.outcome), ('N1', 'protected'));
      expect((steps.last.done, steps.last.total, steps.last.deleted, steps.last.failed), (5, 5, 4, 1));
      expect(radio.contacts.keys, unorderedEquals([alice, for (final i in [1, 2, 3, 5, 6]) key(i)]));
      final c = (await phone.app.watchContact(key(4)).firstWhere((c) => !c!.onDevice))!;
      expect((c.name, c.pending), ('N4', false));
      expect((await phone.app.watchContact(key(8)).first)!.blocked, isTrue);
      // Heard again it stays on the phone and does not ask to be added.
      radio.manualAdd = 1;
      radio.hear(RadioContact(publicKey: key(4), name: 'N4', type: 1));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(await phone.app.pendingContacts(), isEmpty);
      await phone.app.pushToRadio(key(4));
      expect(radio.contacts, contains(key(4)));
    });

    test('stopped: what moved stays moved', () async {
      final keys = [for (final c in (await preview()).contacts) c.publicKey];
      final op = await phone.app.cleanupContacts(CleanupScope.device, keys);
      await op.progress.first;
      await op.cancel();
      final r = await op.result;
      expect(r.cancelled, isTrue);
      expect(r.deleted, inInclusiveRange(1, keys.length - 1));
      expect(radio.contacts, hasLength(10 - r.deleted));
    });

    test('the link goes: it ends, and the lists agree afterwards', () async {
      final keys = [for (final c in (await preview()).contacts) c.publicKey];
      radio.ignore = (f) => f[0] == Cmd.removeContact && radio.contacts.length <= 7;
      final op = await phone.app.cleanupContacts(CleanupScope.device, keys);
      final failed = expectLater(op.result, failsWith('radio_offline'));
      await until(() => radio.contacts.length <= 7);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      radio
        ..ignore = null
        ..dropLink();
      await failed;
      await phone.live();
      expect({for (final c in (await phone.app.watchContacts().first)) if (c.onDevice) c.publicKey}, radio.contacts.keys.toSet());
    });

    Future<Map<String, Contact>> known() async =>
        {for (final c in await phone.app.watchContacts().first) c.publicKey: c};
    Future<Set<String>> names(CleanupScope scope) async =>
        {for (final c in (await phone.app.previewCleanup(scope, const CleanupFilters())).contacts) c.name};
    Future<CleanupResult> clean(CleanupScope scope, List<int> n) async =>
        (await phone.app.cleanupContacts(scope, [for (final i in n) key(i)])).result;

    test('the phone alone: listed apart, forgotten; one on the radio is not touched (B18)', () async {
      expect(await names(CleanupScope.cache), isEmpty);
      await clean(CleanupScope.device, [1, 2, 3]);
      expect(await names(CleanupScope.cache), {'N1', 'N2', 'N3'});
      expect(await names(CleanupScope.device), {for (var i = 4; i <= 9; i++) 'N$i'});
      expect(await names(CleanupScope.all), {for (var i = 1; i <= 9; i++) 'N$i'});
      final r = await clean(CleanupScope.cache, [1, 2, 4]);
      expect((r.deleted, r.failed, r.failures.single.name, r.failures.single.outcome), (2, 1, 'N4', 'on_device'));
      expect((await known()).keys, isNot(anyOf(contains(key(1)), contains(key(2)))));
      expect(await known(), contains(key(3)));
      expect(radio.contacts, contains(key(4)));
    });

    test('deleted for good: off the radio and off the phone; what is kept stays (B18)', () async {
      await phone.app.setContactState(key(5), protected: true);
      await phone.app.setContactState(key(6), blocked: true);
      await clean(CleanupScope.device, [1]);
      final p = await phone.app.previewCleanup(CleanupScope.all, const CleanupFilters());
      expect(p.keptReasons, {'favourite': 1, 'protected': 1, 'blocked': 1});
      final op = await phone.app.cleanupContacts(CleanupScope.all, [for (final i in [1, 2, 3, 5, 6]) key(i)]);
      final steps = <OpProgress>[];
      op.progress.listen(steps.add);
      final r = await op.result;
      expect((r.deleted, r.failed, r.cancelled), (3, 2, false));
      expect({for (final f in r.failures) f.outcome}, {'protected', 'blocked'});
      expect((steps.last.total, steps.last.failed), (5, 2));
      final left = await known();
      for (final i in [1, 2, 3]) {
        expect(left, isNot(contains(key(i))));
        expect(radio.contacts, isNot(contains(key(i))));
      }
      expect(radio.contacts.keys, containsAll([key(5), key(6)]));
      expect(left[key(6)]!.blocked, isTrue);
    });

    test('many go onto the radio at once; an ignored one is not ignored any more (B18)', () async {
      await clean(CleanupScope.device, [1, 2, 3]);
      await phone.app.setContactState(key(2), ignored: true);
      final op = await phone.app.pushContacts([key(1), key(2), key(3)]);
      final steps = <OpProgress>[];
      op.progress.listen(steps.add);
      final r = await op.result;
      expect((r.deleted, r.failed, r.cancelled), (3, 0, false));
      await pumpEventQueue(); // the last step comes with the result
      expect((steps.last.phase, steps.last.done, steps.last.total), ('push', 3, 3));
      expect(radio.contacts.keys, containsAll([key(1), key(2), key(3)]));
      expect((await known())[key(2)]!.ignored, isFalse);
    });
  });

  group('one by one onto the radio (B18)', () {
    Future<(CleanupResult, List<String>)> push(List<String> keys, Map<String, String> fails) async {
      final tried = <String>[];
      final op = pushOneByOne(keys, nameOf: (k) async => k.toUpperCase(), push: (k) async {
        tried.add(k);
        if (fails[k] case final code?) throw ActionFailed(code);
      });
      return (await op.result, tried);
    }

    test('one refused: the others go on', () async {
      final (r, tried) = await push(['a', 'b', 'c'], {'b': 'radio_rejected'});
      expect((r.deleted, r.failed, r.failures.single.name, tried.length), (2, 1, 'B', 3));
    });

    test('a full radio ends it; the rest is told', () async {
      final (r, tried) = await push(['a', 'b', 'c', 'd'], {'b': 'contacts_full'});
      expect((r.deleted, r.failed, r.cancelled), (1, 3, false));
      expect(tried, ['a', 'b']);
      expect({for (final f in r.failures) f.outcome}, {'contacts_full'});
    });

    test('silent three times in a row: given up', () async {
      final (r, tried) = await push(['a', 'b', 'c', 'd', 'e'], {for (final k in ['b', 'c', 'd']) k: 'radio_timeout'});
      expect([r.deleted, r.failed, tried], [1, 4, ['a', 'b', 'c', 'd']]);
    });

    test('not reachable from the start: an error', () async {
      await expectLater(push(['a', 'b'], {'a': 'radio_offline'}), failsWith('radio_offline'));
    });

    test('stopped by the user', () async {
      late final MeshOp<CleanupResult> op;
      var n = 0;
      op = pushOneByOne(['a', 'b', 'c'], nameOf: (_) async => null, push: (_) async {
        await Future<void>.delayed(Duration.zero);
        if (++n == 2) await op.cancel();
      });
      final r = await op.result;
      expect((r.deleted, r.failed, r.cancelled), (2, 0, true));
    });
  });
}
