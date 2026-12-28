// Changing repeaters over a radio of the phone's own: settings, regions, actions
// and removing neighbours.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_protocol/mc_protocol.dart' show AnonType, PathLen, RadioContact;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';
import 'mesh_questions_test.dart' show failsWith;

final hill = 'c3' * 32;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late SimRepeater rpt;
  late Phone phone;
  late LogLines log;

  /// What the node says to a line; nothing to all others.
  final says = <String, String>{};

  setUp(() async {
    says.clear();
    rpt = SimRepeater(hill, password: 'adminpass', guestPassword: 'guestpass')..console = (l) => says[l];
    radio = newRadio()
      ..addContact(RadioContact(publicKey: hill, name: 'Hill', type: 2, lastMod: 101, outPathLen: const PathLen(0, 1), path: ''))
      ..addNode(rpt);
    phone = Phone(radio);
    Log.sink = log = LogLines();
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.app.loginRepeater(hill, 'adminpass', save: true);
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
    expect(log.lines.join('\n'), isNot(contains('pass')));
    expect(log.lines.join('\n'), isNot(contains('n3w')));
  });

  /// The [n]th line is out and gets no answer: time passes.
  Future<void> silence(int n, {Duration time = const Duration(seconds: 12)}) async {
    await until(() => rpt.lines.length >= n);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    phone.later(time);
  }

  Map<String, String?> read(Map<String, RepeaterSettingRead> m) => m.map((k, v) => MapEntry(k, v.value ?? v.error ?? v.status));
  Map<String, String> written(RepeaterSettingsWritten w) => w.fields.map((k, v) => MapEntry(k, v.error ?? v.status));

  test('settings are read one after another, with each step told', () async {
    says.addAll({'get name': '> Hill', 'get cad': '??: cad', 'get tx': 'what?'});
    final op = await phone.app.readRepeaterSettings(hill, ['name', 'cad', 'tx', 'name']);
    final steps = <OpProgress>[];
    op.progress.listen(steps.add);
    expect(read(await op.result), {'name': 'Hill', 'cad': 'unsupported', 'tx': 'unexpected_reply'});
    expect([for (final s in steps) (s.field, s.status, s.done, s.total)],
        [('name', 'value', 1, 3), ('cad', 'unsupported', 2, 3), ('tx', 'failed', 3, 3)]);
    await expectLater((await phone.app.readRepeaterSettings(hill, ['password'])).result, failsWith('invalid_input'));
  });

  test('reading goes on after a silence, when no late answer can come any more', () async {
    says.addAll({'get tx': '> 22', 'get lon': '> 19.9'});
    final op = await phone.app.readRepeaterSettings(hill, ['lat', 'tx', 'lon']);
    await silence(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(rpt.lines, ['get lat']);
    phone.later(const Duration(seconds: 31));
    expect(read(await op.result), {'lat': 'radio_timeout', 'tx': '22', 'lon': '19.9'});
  });

  test('the late answer lets the next one go, and is not taken for it', () async {
    says['get tx'] = '> 22';
    final op = await phone.app.readRepeaterSettings(hill, ['lat', 'tx']);
    await silence(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    radio.receiveCli(hill, '> 50.1');
    expect(read(await op.result), {'lat': 'radio_timeout', 'tx': '22'});
  });

  test('two silences in a row end the reading', () async {
    final op = await phone.app.readRepeaterSettings(hill, ['lat', 'lon', 'tx', 'name']);
    await silence(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    phone.later(const Duration(seconds: 31));
    await silence(2);
    expect(read(await op.result), {'lat': 'radio_timeout', 'lon': 'radio_timeout', 'tx': 'not_tried', 'name': 'not_tried'});
    expect(rpt.lines, ['get lat', 'get lon']);
  });

  test('a cancel while it waits for a late answer', () async {
    final op = await phone.app.readRepeaterSettings(hill, ['lat', 'lon', 'tx']);
    await silence(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await op.cancel();
    expect(read(await op.result), {'lat': 'radio_timeout', 'lon': 'cancelled', 'tx': 'cancelled'});
    expect(rpt.lines, ['get lat']);
  });

  test('settings are written, the password last, and the saved one follows', () async {
    says.addAll({
      'set tx 5': 'OK', 'set cad on': 'OK - reboot to apply', 'set radio.rxgain on': 'Error: unsupported', //
      'set lat 95': 'Error, max is 90', 'password n3w': 'password now: n3w',
    });
    final r = await (await phone.app.writeRepeaterSettings(
            hill, {'password': 'n3w', 'tx': '5', 'cad': 'on', 'radio.rxgain': 'on', 'lat': '95'}))
        .result;
    expect(written(r), {'tx': 'applied', 'cad': 'reboot_required', 'radio.rxgain': 'unsupported', 'lat': 'refused', 'password': 'applied'});
    expect(r.fields['lat']!.message, 'Error, max is 90');
    expect(rpt.lines.last, 'password n3w');
    expect((r.savedPassword, r.roomPassword, r.warning), ('updated', null, null));
    expect(await phone.secrets.nodePassword(radioKey, hill), 'n3w');
  });

  test('a password the node did not confirm, and one that is not saved', () async {
    says['password n3w'] = 'OK';
    var r = await (await phone.app.writeRepeaterSettings(hill, {'password': 'n3w'})).result;
    expect(written(r), {'password': 'radio_timeout'}); // it may have changed
    expect(r.savedPassword, isNull);
    expect(await phone.secrets.nodePassword(radioKey, hill), 'adminpass');
    phone.later(const Duration(seconds: 31));
    await phone.secrets.writeNodePassword(radioKey, hill, null);
    says['password n3w'] = 'password now: n3w';
    r = await (await phone.app.writeRepeaterSettings(hill, {'password': 'n3w'})).result;
    expect(written(r), {'password': 'applied'});
    expect(r.savedPassword, isNull);
    expect(await phone.secrets.nodePassword(radioKey, hill), isNull);
  });

  test('one bad value: nothing is written', () async {
    for (final bad in [{'lat': 'nan'}, {'password': 'x' * 16}, {'prv.key': '00'}]) {
      await expectLater((await phone.app.writeRepeaterSettings(hill, {'tx': '5', ...bad})).result, failsWith('invalid_input'));
    }
    await expectLater((await phone.app.writeRepeaterSettings(hill, const {})).result, failsWith('invalid_input'));
    expect(rpt.lines, isEmpty);
  });

  test('a silence ends the writing: that one may be written, the rest is not tried', () async {
    says['set tx 5'] = 'OK';
    final op = await phone.app.writeRepeaterSettings(hill, {'tx': '5', 'lat': '1', 'lon': '2', 'password': 'n3w'});
    await silence(2);
    final r = await op.result;
    expect(written(r), {'tx': 'applied', 'lat': 'radio_timeout', 'lon': 'not_tried', 'password': 'not_tried'});
    expect(rpt.lines, ['set tx 5', 'set lat 1']);
  });

  test('a cancel waits for the answer to what went out', () async {
    final op = await phone.app.writeRepeaterSettings(hill, {'lat': '1', 'tx': '5'});
    await until(() => rpt.lines.isNotEmpty);
    await op.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    radio.receiveCli(hill, 'OK');
    expect(written(await op.result), {'lat': 'applied', 'tx': 'cancelled'});
    expect(rpt.lines, ['set lat 1']);
  });

  test('the link goes in the middle of the writing', () async {
    says['set tx 5'] = 'OK';
    final op = await phone.app.writeRepeaterSettings(hill, {'tx': '5', 'lat': '1', 'lon': '2'});
    await until(() => rpt.lines.length == 2);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    radio.dropLink();
    expect(written(await op.result), {'tx': 'applied', 'lat': 'radio_timeout', 'lon': 'not_tried'});
  });

  test('a writing goes on when the app is closed', () async {
    final op = await phone.app.writeRepeaterSettings(hill, {'lat': '1', 'tx': '5'});
    op.result.ignore();
    await until(() => rpt.lines.isNotEmpty);
    await phone.closeApp();
    says['set tx 5'] = 'OK';
    radio.receiveCli(hill, 'OK');
    await until(() => rpt.lines.length == 2);
    expect(rpt.lines, ['set lat 1', 'set tx 5']);
    await phone.openApp();
  });

  test('the answer of another line: that write may be done, and no other goes out', () async {
    says.addAll({'set tx 5': '> 22', 'set lat 1': 'OK'});
    var r = await (await phone.app.writeRepeaterSettings(hill, {'tx': '5', 'lat': '1'})).result;
    expect(written(r), {'tx': 'radio_timeout', 'lat': 'not_tried'});
    await expectLater((await phone.app.writeRepeaterSettings(hill, {'lat': '1'})).result, failsWith('answer_open'));
    phone.later(const Duration(seconds: 31));
    r = await (await phone.app.writeRepeaterSettings(hill, {'lat': '1'})).result;
    expect(written(r), {'lat': 'applied'});
  });

  test('the link goes while settings are read', () async {
    says['get tx'] = '> 22';
    final op = await phone.app.readRepeaterSettings(hill, ['tx', 'lat', 'lon']);
    await until(() => rpt.lines.length == 2);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    radio.dropLink();
    expect(read(await op.result), {'tx': '22', 'lat': 'radio_offline', 'lon': 'not_tried'});
  });

  test('only for an admin', () async {
    await phone.app.loginRepeater(hill, 'guestpass');
    for (final op in [
      await phone.app.writeRepeaterSettings(hill, {'tx': '5'}),
      await phone.app.readRepeaterSettings(hill, ['tx']),
      await phone.app.repeaterRegions(hill),
      await phone.app.removeAllRepeaterNeighbours(hill),
      await phone.app.repeaterAction(hill, RepeaterAction.reboot),
    ]) {
      await expectLater(op.result, failsWith('admin_required'));
    }
    expect(rpt.lines, isEmpty);
  });

  Future<RepeaterOutcome> act(RepeaterAction a, {String? name}) async =>
      (await phone.app.repeaterAction(hill, a, confirmName: name)).result;

  test('actions', () async {
    rpt.console = (l) => switch (l) {
          'advert' => 'OK - Advert sent',
          'advert.zerohop' => 'OK - zerohop advert sent',
          'discover.neighbors' => 'Unknown command',
          _ when l.startsWith('time ') => '(ERR: clock cannot go backwards)',
          _ => null,
        };
    expect((await act(RepeaterAction.floodAdvert)).applied, isTrue);
    expect((await act(RepeaterAction.zerohopAdvert)).applied, isTrue);
    expect((await (await phone.app.discoverRepeaterNeighbours(hill)).result).outcome, 'unsupported');
    final clock = await act(RepeaterAction.clockSync);
    expect((clock.outcome, clock.message), ('refused', '(ERR: clock cannot go backwards)'));
    final sent = int.parse(rpt.lines.last.substring(5));
    expect((sent - DateTime.now().millisecondsSinceEpoch ~/ 1000).abs(), lessThan(3));
  });

  test('a reboot says nothing: it counts as sent; any other silence may be done', () async {
    final reboot = act(RepeaterAction.reboot);
    await silence(1);
    expect((await reboot).outcome, 'sent');
    phone.later(const Duration(seconds: 31));
    final advert = expectLater(act(RepeaterAction.floodAdvert),
        throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', ('radio_timeout', true))));
    await silence(2);
    await advert;
  });

  test('power off wants the name', () async {
    await expectLater(act(RepeaterAction.poweroff), failsWith('invalid_input'));
    await expectLater(act(RepeaterAction.poweroff, name: 'Lake'), failsWith('invalid_input'));
    expect(rpt.lines, isEmpty);
    final off = act(RepeaterAction.poweroff, name: ' hill ');
    await silence(1);
    expect((await off).outcome, 'sent');
  });

  test('neighbours are removed: one, all, never all by a slip', () async {
    says.addAll({'neighbor.remove ab12': 'OK', 'neighbor.remove ': 'ERR: bad pubkey'});
    expect((await (await phone.app.removeRepeaterNeighbour(hill, 'ab12')).result).applied, isTrue);
    expect((await (await phone.app.removeAllRepeaterNeighbours(hill)).result).outcome, 'refused');
    expect(rpt.lines, ['neighbor.remove ab12', 'neighbor.remove ']);
    await expectLater(phone.app.removeRepeaterNeighbour(hill, ''), failsWith('invalid_input'));
    await expectLater((await phone.app.removeRepeaterNeighbour(hill, 'ab1')).result, failsWith('invalid_input'));
  });

  const tree = '*^ F\n pl F\n  kra\n de F\n';
  Future<RegionEditResult> edit(RegionEdit a, {String? name, String? parent}) async =>
      (await phone.app.editRepeaterRegion(hill, a, name: name, parent: parent)).result;

  test('regions are read, also without the default', () async {
    says.addAll({'region': tree, 'region default': ' default scope is pl'});
    var r = await (await phone.app.repeaterRegions(hill)).result;
    expect([for (final e in r.entries) (e.name, e.parent, e.floodAllowed, e.isHome)],
        [('*', null, true, true), ('pl', '*', true, false), ('kra', 'pl', false, false), ('de', '*', true, false)]);
    expect((r.defaultKnown, r.defaultScope, r.truncated), (true, 'pl', false));
    says.remove('region default');
    final op = await phone.app.repeaterRegions(hill);
    await silence(4);
    r = await op.result;
    expect((r.defaultKnown, r.entries.length), (false, 4));
    // Asked again at once: it waits for the late answer.
    says['region'] = 'Err - ??';
    final again = expectLater((await phone.app.repeaterRegions(hill)).result, failsWith('bad_answer'));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(rpt.lines, hasLength(4));
    phone.later(const Duration(seconds: 31));
    await again;
  });

  test('the names of regions need no login', () async {
    await phone.app.logoutRepeater(hill);
    rpt.anonymous = (type, _) => type == AnonType.regions ? [1, 0, 0, 0, ...'*,pl'.codeUnits, 0, 0] : null;
    final r = await (await phone.app.repeaterRegionsAnonymous(hill)).result;
    expect(r.regions, ['*', 'pl']);
    expect(r.repeaterTime, 1);
  });

  test('regions are changed: what is only in memory is told', () async {
    says.addAll({
      'region put at de': 'OK - (flood allowed)', 'region remove pl': 'Err - not empty', //
      'region default <null>': ' default scope is now <null>', 'region save': 'OK',
    });
    var r = await edit(RegionEdit.add, name: 'at', parent: 'de');
    expect((r.outcome, r.unsaved), ('applied', true));
    r = await edit(RegionEdit.remove, name: 'pl');
    expect((r.outcome, r.unsaved, r.message), ('refused', false, 'Err - not empty'));
    r = await edit(RegionEdit.clearDefault);
    expect((r.outcome, r.unsaved), ('applied', false));
    r = await edit(RegionEdit.save);
    expect((r.outcome, r.unsaved), ('applied', false));
    await expectLater(edit(RegionEdit.add, name: 'a b'), failsWith('invalid_input'));
  });

  test('a move keeps "no flood", and never cuts a branch off', () async {
    says.addAll({'region': tree, 'region put kra de': 'OK - (flood allowed)', 'region denyf kra': 'OK', 'region put de': 'OK'});
    var r = await edit(RegionEdit.move, name: 'kra', parent: 'de');
    expect((r.outcome, r.unsaved, r.floodRestored), ('applied', true, true));
    expect(rpt.lines, ['region', 'region put kra de', 'region denyf kra']);
    r = await edit(RegionEdit.move, name: 'de', parent: '*');
    expect((r.outcome, r.floodRestored), ('applied', null));
    rpt.lines.clear();
    for (final (n, p) in [('pl', 'kra'), ('pl', 'pl'), ('nope', 'pl'), ('pl', 'nope')]) {
      r = await edit(RegionEdit.move, name: n, parent: p);
      expect((r.outcome, r.unsaved), ('refused', false), reason: '$n $p');
    }
    expect(rpt.lines.toSet(), {'region'});
    says['region denyf kra'] = 'Err - unknown region';
    r = await edit(RegionEdit.move, name: 'kra', parent: 'de');
    expect((r.outcome, r.floodRestored), ('applied', false));
  });

  test('a move without the tree sends nothing; the last of a cut tree is not trusted', () async {
    for (final (t, o) in [('Unknown command', 'unsupported'), ('OK', 'failed')]) {
      says['region'] = t;
      expect((await edit(RegionEdit.move, name: 'kra', parent: 'de')).outcome, o);
    }
    final long = '* F\n${[for (var i = 10; i < 25; i++) ' region$i F\n'].join()}'.substring(0, 159);
    final last = long.split('\n').last.trim().split(' ').first;
    says['region'] = long;
    expect((await edit(RegionEdit.move, name: last, parent: 'region10')).outcome, 'refused');
    expect(rpt.lines.toSet(), {'region'});
  });

  test('a move without an answer: "no flood" is put back all the same, or said to be unsure', () async {
    says.addAll({'region': tree, 'region denyf kra': 'OK'});
    for (final (code, restored) in [('radio_timeout', true), ('flood_unsure', false)]) {
      if (!restored) says.remove('region denyf kra');
      rpt.lines.clear();
      final failed = expectLater(edit(RegionEdit.move, name: 'kra', parent: 'de'),
          throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', (code, true))));
      await silence(2);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(rpt.lines, ['region', 'region put kra de']);
      phone.later(const Duration(seconds: 31));
      if (!restored) await silence(3);
      await failed;
      expect(rpt.lines.last, 'region denyf kra');
    }
  });

  test('a cancelled move still puts "no flood" back', () async {
    says.addAll({'region': tree, 'region denyf kra': 'OK'});
    final op = await phone.app.editRepeaterRegion(hill, RegionEdit.move, name: 'kra', parent: 'de');
    await until(() => rpt.lines.length == 2);
    await op.cancel();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    radio.receiveCli(hill, 'OK - (flood allowed)');
    expect((await op.result).floodRestored, isTrue);
    expect(rpt.lines.last, 'region denyf kra');
  });
}
