// Reading repeaters over a radio of the phone's own, through the app's
// MeshBackend: the list, a login, status, telemetry, owner and clock, neighbours
// and the console.
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_protocol/mc_protocol.dart' show AnonType, PathLen, RadioContact, ReqType;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';
import 'mesh_questions_test.dart' show failsWith;

final hill = 'c3' * 32, lake = 'd4' * 32, wood = 'e5' * 32;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late SimRepeater rpt;
  late Phone phone;
  late LogLines log;

  Uint8List status() => (ByteData(60)
        ..setUint16(0, 4100, Endian.little)
        ..setUint32(20, 3600, Endian.little))
      .buffer
      .asUint8List();

  setUp(() async {
    rpt = SimRepeater(hill, password: 'adminpass', guestPassword: 'guestpass', answer: (r) => switch (r.first) {
          ReqType.status => status(),
          ReqType.telemetry => [1, 116, 0x01, 0x9A, 0, 0],
          ReqType.ownerInfo => [...'v1.19.0\nHill\nMarek'.codeUnits, 0, 0, 0],
          _ => null,
        });
    radio = newRadio()
      ..addContact(RadioContact(publicKey: hill, name: 'Hill', type: 2, lastMod: 101, outPathLen: const PathLen(2, 2), path: 'a1a2b1b2'))
      ..addContact(RadioContact(publicKey: lake, name: 'Lake', type: 2, lastMod: 102))
      ..addContact(RadioContact(publicKey: wood, name: 'Wood', type: 2, lastMod: 103, flags: 1))
      ..addNode(rpt);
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
    expect(log.lines.join('\n'), isNot(contains('pass')));
  });

  Future<RepeaterInfo> info() async => (await phone.app.repeaters()).firstWhere((r) => r.publicKey == hill);

  test('the list: favourites and those logged in to first; a login and a logout', () async {
    List<(String, bool)> names(List<RepeaterInfo> l) => [for (final r in l) (r.name, r.listed)];
    expect(names(await phone.app.repeaters()), [('Wood', true), ('Hill', false), ('Lake', false)]);
    var r = await phone.app.loginRepeater(hill, 'adminpass', save: true);
    expect((r.sessionRole, r.passwordSaved, r.warning), (RepeaterRole.admin, true, null));
    expect((r.nodeTime! - radio.clock()).abs(), lessThan(3));
    expect((await info()).role, RepeaterRole.admin);
    // A guest's password is a good one here, unlike in a room.
    r = await phone.app.loginRepeater(hill, 'guestpass', save: true);
    expect((r.sessionRole, r.passwordSaved), (RepeaterRole.guest, true));
    await phone.app.logoutRepeater(hill);
    expect(names(await phone.app.repeaters()), [('Hill', true), ('Wood', true), ('Lake', false)]);
    expect(((await info()).loggedIn, (await info()).hasPassword), (false, true));
    // Off the radio it stays in the list; one that is not ours goes.
    await phone.app.moveToCache(hill);
    await phone.app.moveToCache(lake);
    expect(names(await phone.app.repeaters()), [('Hill', true), ('Wood', true)]);
    expect(await phone.app.rooms(), isEmpty);
  });

  test('a restart of the radio changes nothing for a repeater', () async {
    await phone.app.loginRepeater(hill, 'adminpass');
    phone.later(const Duration(minutes: 11));
    radio.reboot();
    await until(() => !radio.connected || radio.appVersion == 0);
    await phone.live();
    expect(((await info()).stale, (await info()).loggedIn), (false, true));
  });

  test('status, telemetry and the owner with the version', () async {
    await phone.app.loginRepeater(hill, 'guestpass');
    final s = await (await phone.app.repeaterStatus(hill)).result;
    expect((s['battery_mv'], s['uptime_secs']), (4100, 3600));
    expect((await (await phone.app.repeaterTelemetry(hill)).result).single.value, 4.1);
    final o = await (await phone.app.repeaterOwnerInfo(hill, withVersion: true)).result;
    expect((o.firmwareVersion, o.name, o.owner, o.versionTooOld), ('v1.19.0', 'Hill', 'Marek', false));
  });

  test('without a login: owner and clock, with the way back; not without a path', () async {
    final asked = <(int, List<int>)>[];
    rpt.anonymous = (type, path) {
      asked.add((type, path));
      final t = radio.clock() - 100;
      return [t & 0xFF, t >> 8 & 0xFF, t >> 16 & 0xFF, t >> 24 & 0xFF, if (type == AnonType.owner) ...'Hill\nMarek'.codeUnits, 0];
    };
    final o = await (await phone.app.repeaterOwnerInfo(hill)).result;
    expect((o.firmwareVersion, o.name, o.owner, o.versionAsked), (null, 'Hill', 'Marek', false));
    final c = await (await phone.app.repeaterClock(hill)).result;
    expect(c.offset, closeTo(-100, 3));
    expect(asked, hasLength(2));
    expect(asked.last.$2, [0x42, 0xB1, 0xB2, 0xA1, 0xA2]);
    await expectLater((await phone.app.repeaterClock(lake)).result, failsWith('no_path'));
    // The radio is never asked about one it lacks: it would add a contact.
    radio.contacts.remove(wood);
    await expectLater((await phone.app.repeaterClock(wood)).result, failsWith('not_on_device'));
    expect(radio.contacts, isNot(contains(wood)));
  });

  test('no answer, and one that makes no sense', () async {
    rpt.answer = (_) => null;
    final op = await phone.app.repeaterStatus(hill);
    final failed = expectLater(op.result, failsWith('radio_timeout'));
    await until(() => radio.asked.isNotEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    phone.later(const Duration(seconds: 17));
    await failed;
    rpt.answer = (_) => [1, 2, 3];
    await expectLater((await phone.app.repeaterStatus(hill)).result, failsWith('bad_answer'));
  });

  List<int> neighbours(Uint8List r, int total, {int size = 14}) {
    final offset = r[3] | r[4] << 8, n = (total - offset).clamp(0, size);
    return [
      total, 0, n, 0,
      for (var i = offset; i < offset + n; i++) ...[0xD0 + i ~/ 16, i, 0xEE, 0xEE, i, 0, 0, 0, 20],
      0, 0,
    ];
  }

  test('neighbours come in pages, named after our contacts', () async {
    await phone.app.loginRepeater(hill, 'guestpass');
    final near = 'd000eeee${'11' * 28}';
    radio.hear(RadioContact(publicKey: near, name: 'Near', type: 2, lat: 50.1, lon: 19.9));
    await phone.app.watchContact(near).firstWhere((c) => c != null);
    rpt.answer = (r) => neighbours(r, 30);
    final n = await (await phone.app.repeaterNeighbours(hill)).result;
    expect((n.total, n.fetched, n.neighbours.length), (30, 30, 30));
    final first = n.neighbours.first;
    expect((first.name, first.lat, first.snr, first.secsAgo), ('Near', 50.1, 5.0, 0));
    expect((n.neighbours.last.name, n.neighbours.last.prefix, n.neighbours.last.hasPosition), (null, 'd11deeee', false));
    rpt.answer = (r) => neighbours(r, 0);
    expect((await (await phone.app.repeaterNeighbours(hill)).result).total, 0);
  });

  test('a lost page of neighbours: what came before is shown', () async {
    await phone.app.loginRepeater(hill, 'guestpass');
    var asked = 0;
    rpt.answer = (r) => ++asked > 1 ? null : neighbours(r, 30);
    final op = await phone.app.repeaterNeighbours(hill);
    await until(() => asked == 2);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    phone.later(const Duration(seconds: 17));
    final n = await op.result;
    expect((n.total, n.fetched), (30, 14));
    // The same when the link goes.
    asked = 0;
    final again = await phone.app.repeaterNeighbours(hill);
    await until(() => asked == 2);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    radio.dropLink();
    expect((await again.result).fetched, 14);
  });

  Future<RepeaterCliReply> run(String line, {String? name}) async =>
      (await phone.app.repeaterCli(hill, line, confirmName: name)).result;

  test('the console: an answer goes to the one who asked and nowhere else', () async {
    rpt.console = (l) => l == 'ver' ? 'v1.19.0 hidden' : null;
    await expectLater(run('ver'), failsWith('login_required'));
    await phone.app.loginRepeater(hill, 'guestpass');
    await expectLater(run('ver'), failsWith('admin_required'));
    expect(rpt.lines, isEmpty);
    await phone.app.loginRepeater(hill, 'adminpass');
    final r = await run('  ver ');
    expect((r.reply, r.elapsedMs == null), ('v1.19.0 hidden', false));
    expect(rpt.lines, ['ver']);
    // One nobody waits for, and one of another node.
    radio.receiveCli(hill, 'late hidden');
    await until(() => log.lines.any((l) => l.contains('cli_reply_dropped')));
    expect(phone.alerts, isEmpty);
    expect((await phone.app.watchConversations().first).where((c) => c.id.contains(hill)), isEmpty);
    expect(log.lines.join(), isNot(contains('hidden')));
  });

  test('the console: silence may mean it was done; another node does not answer for it', () async {
    await phone.app.loginRepeater(hill, 'adminpass');
    final failed = expectLater(run('reboot'),
        throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', ('radio_timeout', true))));
    await until(() => rpt.lines.isNotEmpty);
    radio.receiveCli(lake, 'not mine');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    phone.later(const Duration(seconds: 12));
    await failed;
  });

  Future<void> giveUp(String line) async {
    final op = await phone.app.repeaterCli(hill, line), n = rpt.lines.length;
    final failed = expectLater(op.result,
        throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', ('cancelled', true))));
    await until(() => rpt.lines.length > n);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await op.cancel();
    await failed;
  }

  test('the console: a late answer is not taken for that of the next line', () async {
    await phone.app.loginRepeater(hill, 'adminpass');
    rpt.console = (l) => l == 'ver' ? 'v1' : null;
    await giveUp('password n3wpass');
    await expectLater(run('ver'), failsWith('answer_open'));
    expect(rpt.lines, ['password n3wpass']);
    // It comes, and the next line may go.
    radio.receiveCli(hill, 'password now: n3wpass');
    await until(() => log.lines.any((l) => l.contains('cli_reply_dropped')));
    expect((await run('ver')).reply, 'v1');
    // It never comes.
    await giveUp('reboot');
    await expectLater(run('ver'), failsWith('answer_open'));
    phone.later(const Duration(seconds: 31));
    expect((await run('ver')).reply, 'v1');
  });

  test('the console: the link goes after a line, and an old answer comes with the next link', () async {
    await phone.app.loginRepeater(hill, 'adminpass');
    final failed = expectLater(run('set tx 5'),
        throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', ('radio_offline', true))));
    await until(() => rpt.lines.isNotEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    radio.dropLink();
    await failed;
    radio.receiveCli(hill, 'OK');
    await phone.live();
    await until(() => log.lines.any((l) => l.contains('cli_reply_dropped')));
    rpt.console = (_) => 'v1';
    expect((await run('ver')).reply, 'v1');
  });

  test('the console: what is never sent, and what wants the name', () async {
    await phone.app.loginRepeater(hill, 'adminpass');
    rpt.console = (_) => 'OK';
    await expectLater(run('region load'), failsWith('region_load'));
    for (final (line, name) in [('', null), ('a\nb', null), ('x' * 161, null), ('poweroff', null), ('poweroff', 'Lake')]) {
      await expectLater(run(line, name: name), failsWith('invalid_input'));
    }
    expect(rpt.lines, isEmpty);
    expect((await run('poweroff', name: ' hill')).reply, 'OK');
    expect((await run('x' * 160)).reply, 'OK');
  });

  test('a cleanup keeps those logged in to', () async {
    await phone.app.loginRepeater(hill, 'adminpass');
    final p = await phone.app.previewCleanup(CleanupScope.device, const CleanupFilters(types: {NodeType.repeater}));
    expect([for (final c in p.contacts) c.name], ['Lake']);
    expect(p.keptReasons, {'my_repeater': 1, 'favourite': 1});
  });
}
