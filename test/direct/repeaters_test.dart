// Reading repeaters over a radio of the phone's own, through the app's
// MeshBackend: the list, a login, status, telemetry, owner and clock.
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

  test('a cleanup keeps those logged in to', () async {
    await phone.app.loginRepeater(hill, 'adminpass');
    final p = await phone.app.previewCleanup(CleanupScope.device, const CleanupFilters(types: {NodeType.repeater}));
    expect([for (final c in p.contacts) c.name], ['Lake']);
    expect(p.keptReasons, {'my_repeater': 1, 'favourite': 1});
  });
}
