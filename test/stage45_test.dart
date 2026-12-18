// Stage 4.5: own radio, trace / ping, telemetry, repeaters.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/radio/hop_picker.dart';
import 'package:mc_app/features/radio/lpp_view.dart';
import 'package:mc_app/features/radio/op_runner.dart';
import 'package:mc_app/features/radio/probe_pages.dart';
import 'package:mc_app/features/radio/radio_params_page.dart';
import 'package:mc_app/features/radio/repeaters_page.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/manage_source.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import 'outbox_test.dart' show FakeWrites;
import 'support/fake_server.dart';

const kRep = 'ab000000000000000000000000000000000000000000000000000000000000a1';
const kRep2 = 'ac000000000000000000000000000000000000000000000000000000000000a2';
const kRoom = 'ad000000000000000000000000000000000000000000000000000000000000a3';
const kChat = 'ae000000000000000000000000000000000000000000000000000000000000a4';

Map<String, dynamic> opJson(String id, String kind, String state,
        {Object? result, String? errorType, bool cancellable = true}) =>
    {
      'id': id,
      'kind': kind,
      'state': state,
      'target': null,
      'created_at': 1,
      'finished_at': state == 'running' ? null : 2,
      'error': errorType,
      'error_type': errorType,
      'cancellable': cancellable,
      'result': result,
    };

/// A scripted server: each started operation answers the states in
/// [script] for its kind, one per GET, the last one repeated.
class FakeManage implements ManageSource {
  final started = <(String, Map<String, Object?>)>[];
  final script = <String, List<Map<String, dynamic> Function(String id)>>{};
  final cancelled = <String>[];
  final _polls = <String, int>{};
  final _kinds = <String, String>{};
  List<v1.Repeater> listed = [];

  /// Operation ids that answer 404 (server restarted) on GET.
  final lost = <String>{};

  /// GETs that fail with a network error before the script goes on.
  int networkErrors = 0;

  @override
  Future<v1.OperationWithResult> startOperation(String kind, Map<String, Object?> params, String? radio) async {
    started.add((kind, params));
    final id = 'op${started.length}';
    _kinds[id] = kind;
    _polls[id] = 0;
    return v1.OperationWithResult.fromJson(opJson(id, kind, 'running'));
  }

  @override
  Future<v1.OperationWithResult> operation(String id) async {
    if (lost.contains(id)) throw notFound();
    if (networkErrors > 0) {
      networkErrors--;
      throw httpError(502, null);
    }
    if (cancelled.contains(id)) {
      return v1.OperationWithResult.fromJson(opJson(id, _kinds[id]!, 'cancelled'));
    }
    final steps = script[_kinds[id]]!;
    final n = _polls[id]!;
    _polls[id] = n + 1;
    return v1.OperationWithResult.fromJson(steps[n < steps.length ? n : steps.length - 1](id));
  }

  @override
  Future<void> cancelOperation(String id, String? radio) async => cancelled.add(id);

  @override
  Future<List<v1.Repeater>> repeaters() async => listed;

  /// Null: the server has no /repeaters/sessions (it fails).
  List<v1.RepeaterSessionInfo>? sessions;
  @override
  Future<List<v1.RepeaterSessionInfo>> repeaterSessions() async => sessions ?? (throw notFound());

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

Map<String, Object?> sessionJson({bool loggedIn = false, bool? admin, int? permissions}) => {
      'logged_in': loggedIn,
      'is_admin': admin ?? loggedIn,
      'stale': false,
      'logged_in_at': null,
      'permissions': permissions,
    };

v1.Repeater repJson(String key, String name,
        {int type = 2, bool loggedIn = false, bool hasPassword = false, bool? admin, int? permissions}) =>
    v1.Repeater.fromJson({
      'public_key': key,
      'name': name,
      'type': type,
      'conversation': 'd:$key',
      'has_password': hasPassword,
      'added_at': 1,
      'last_login_at': null,
      'last_login_role': null,
      'session': sessionJson(loggedIn: loggedIn, admin: admin, permissions: permissions),
    });

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final l10n = AppLocalizationsEn();

  late FakeManage manage;
  late FakeSyncSource sync;
  late RemoteBackend backend;

  setUp(() async {
    manage = FakeManage();
    sync = FakeSyncSource();
    backend = RemoteBackend(
      serverId: 's1',
      dataDir: Directory.systemTemp,
      source: sync,
      writes: FakeWrites(),
      sink: _Sink(),
      manage: manage,
      lastRadio: 'aa11',
      openDb: (_, _, _) => DataDb.memory(),
    );
    await backend.start();
  });

  tearDown(() => backend.dispose());

  group('operations', () {
    test('a trace is followed to its TRACE_DATA, hops with SNR', () async {
      manage.script['path.trace'] = [
        (id) => opJson(id, 'path.trace', 'succeeded', result: {
              'path': [
                {'hash': 'a1', 'snr': 6.25},
                {'hash': 'b2', 'snr': -3.5},
                {'snr': 4.0},
              ],
            }),
      ];
      final op = await backend.trace('a1,b2,a1');
      expect(manage.started.single.$1, 'path.trace');
      expect(manage.started.single.$2, {'path': 'a1,b2,a1'});
      expect(op.cancellable, isTrue);
      final r = await op.result;
      expect([for (final h in r.hops) h.hash], ['a1', 'b2', null]);
      expect(r.hops.last.snr, 4.0);
    });

    test('cancel ends the follower with cancelled; a timeout is no reply, not "maybe done"', () async {
      manage.script['node.ping'] = [(id) => opJson(id, 'node.ping', 'running')];
      final op = await backend.ping(kRep);
      await op.cancel();
      expect(manage.cancelled, [op.id]);
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'cancelled')));

      manage.script['contact.telemetry'] = [
        (id) => opJson(id, 'contact.telemetry', 'failed', errorType: 'RadioTimeout'),
      ];
      final t = await backend.contactTelemetry(kChat);
      await expectLater(
        t.result,
        throwsA(isA<ActionFailed>()
            .having((e) => e.code, 'code', 'RadioTimeout')
            .having((e) => e.maybeDone, 'maybeDone', isFalse)),
      );
    });

    test('an operation the server forgot (404) is lost, not a hang', () async {
      manage.script['repeater.status'] = [(id) => opJson(id, 'repeater.status', 'running')];
      manage.lost.add('op1');
      final op = await backend.repeaterStatus(kRep);
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'operation_lost')));
    });

    test('a few failed polls (network change) do not end the follow', () async {
      manage.script['device.time'] = [
        (id) => opJson(id, 'device.time', 'succeeded', cancellable: false,
            result: {'radio_time': 100, 'server_time': 90, 'offset': 10}),
      ];
      manage.networkErrors = 2;
      final c = await backend.radioClock();
      expect(c.offset, 10);
    });

    test('a cancel the server reports as OperationCancelled is "cancelled"', () async {
      manage.script['path.trace'] = [
        (id) => opJson(id, 'path.trace', 'cancelled', errorType: 'OperationCancelled'),
      ];
      final op = await backend.trace('a1');
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'cancelled')));
    });

    test('repeater status and telemetry results are parsed', () async {
      manage.script['repeater.status'] = [
        (id) => opJson(id, 'repeater.status', 'succeeded',
            result: {'battery_mv': 4012, 'uptime_secs': 90061, 'last_snr': 7.5, 'noise_floor': -112}),
      ];
      final s = await (await backend.repeaterStatus(kRep)).result;
      expect(s['battery_mv'], 4012);
      expect(voltsText(s['battery_mv']), '4.01 V');
      expect(durationText(s['uptime_secs']), '1d 1h 1m');

      manage.script['repeater.telemetry'] = [
        (id) => opJson(id, 'repeater.telemetry', 'succeeded', result: {
              'lpp': [
                {'channel': 1, 'type': 'voltage', 'value': 4.0123},
                {'channel': 2, 'type': 'gps', 'value': {'latitude': 50.1, 'longitude': 19.9, 'altitude': 210.0}},
              ],
            }),
      ];
      final lpp = await (await backend.repeaterTelemetry(kRep)).result;
      expect(lpp.map(lppText).toList(), ['4.012 V', '50.10000, 19.90000 (210 m)']);
    });
  });

  group('own radio', () {
    test('configure sends only the given fields and reports each one', () async {
      manage.script['device.configure'] = [
        (id) => opJson(id, 'device.configure', 'succeeded', cancellable: false, result: {
              'fields': {
                'radio': {'status': 'applied'},
                'tx_power': {'status': 'failed', 'error': 'radio_rejected'},
              },
              'name': 'Home',
            }),
      ];
      final out = await backend.configureRadio(
        params: const RadioParams(freq: 869.618, bw: 62.5, sf: 8, cr: 8),
        txPower: 22,
        telemetryLocation: TelemetryMode.contacts,
      );
      final (kind, params) = manage.started.first;
      expect(kind, 'device.configure');
      expect(params, {
        'tx_power': 22,
        'radio': {'freq': 869.618, 'bw': 62.5, 'sf': 8, 'cr': 8},
        'telemetry': {'location': 'contacts'},
      });
      expect(out.fields['radio']!.applied, isTrue);
      expect(out.fields['tx_power']!.error, 'radio_rejected');
      expect(out.allApplied, isFalse);
      expect(out.name, 'Home');
    });

    test('nothing to change sends nothing', () async {
      final out = await backend.configureRadio();
      expect(out.fields, isEmpty);
      expect(manage.started, isEmpty);
    });

    test('stats of the server and of a fresh read have the same shape', () {
      final s = radioStatsOf({
        'read_at': 1700000000,
        'battery_mv': 3950,
        'uptime_secs': 7200,
        'storage': {'used_kb': 120, 'total_kb': 480},
        'radio': {'tx_air_secs': 36, 'rx_air_secs': 36, 'noise_floor': -110},
        'packets': {'sent': 10, 'flood_tx': 6, 'direct_tx': 4},
      })!;
      expect(s.storageUsedKb, 120);
      expect(s.airtimePercent, closeTo(1.0, 1e-9));
      expect(s.noiseFloor, -110);
      expect(radioStatsOf(null), isNull);
    });

    test('radio parameters are checked against the firmware limits and the radio\'s own TX maximum', () {
      final bad = RadioParamsInput.check(l10n, freq: '100', bw: 62.5, sf: 8, cr: 8, tx: '23', maxTx: 22);
      expect(bad.errors.keys, containsAll(['freq', 'tx']));
      final ok = RadioParamsInput.check(l10n, freq: '869,618', bw: 62.5, sf: 8, cr: 8, tx: '-9', maxTx: 22);
      expect(ok.errors, isEmpty);
      expect(ok.params, const RadioParams(freq: 869.618, bw: 62.5, sf: 8, cr: 8));
      expect(ok.params!.label, '869.618 MHz · BW 62.5 · SF8 · CR 8');
      // A radio that never said its power: an empty field is no error and no change.
      final noTx = RadioParamsInput.check(l10n, freq: '869.618', bw: 62.5, sf: 8, cr: 8, tx: '');
      expect(noTx.errors, isEmpty);
      expect(noTx.txPower, isNull);
    });
  });

  group('telemetry permissions', () {
    test('flags bits and the contact.flags write', () async {
      expect(const Contact(publicKey: kChat, name: 'x', type: NodeType.chat, flags: 0x0B).telemetryPermissions.location,
          isFalse);
      final p = TelemetryPermissions.ofFlags(0x1D);
      expect((p.base, p.location, p.environment, p.remoteCli), (false, true, true, true));
      manage.script['contact.flags'] = [(id) => opJson(id, 'contact.flags', 'succeeded', result: {'flags': 2})];
      // Only the flag that changed: a second quick tap cannot undo the first.
      await backend.setContactPermission(kChat, ContactPermission.telemetryBase, true);
      await backend.setContactPermission(kChat, ContactPermission.telemetryLocation, true);
      expect([for (final s in manage.started) s.$2], [
        {'contact': kChat, 'telemetry_base': true},
        {'contact': kChat, 'telemetry_location': true},
      ]);
    });
  });

  group('repeaters', () {
    test('the server\'s list first, then repeaters on the radio; rooms and cache-only left out', () async {
      manage.listed = [repJson(kRep2, 'Zeta', loggedIn: true, hasPassword: true), repJson(kRoom, 'Room', type: 3)];
      sync.contactsByKey[kRep] = contactJson(kRep, name: 'Alpha', type: 2);
      sync.contactsByKey[kRep2] = contactJson(kRep2, name: 'Zeta', type: 2);
      sync.contactsByKey[kChat] = contactJson(kChat, name: 'Chat', type: 1);
      sync.contactsByKey['af${'0' * 62}'] = contactJson('af${'0' * 62}', name: 'Cached', type: 2, onDevice: false);
      await backend.refresh();
      await backend.refreshContacts();
      final list = await backend.repeaters();
      expect([for (final r in list) (r.name, r.listed)], [('Zeta', true), ('Alpha', false)]);
      expect(list.first.loggedIn && list.first.hasPassword, isTrue);
    });

    test('T17: the role from the ACL byte; sessions of repeaters not in the list', () async {
      manage.listed = [repJson(kRep2, 'Zeta', loggedIn: true, admin: false, permissions: 0)];
      sync.contactsByKey[kRep] = contactJson(kRep, name: 'Alpha', type: 2);
      sync.contactsByKey[kRep2] = contactJson(kRep2, name: 'Zeta', type: 2);
      await backend.refresh();
      await backend.refreshContacts();
      // An old server: the radio-only one is not known.
      var list = await backend.repeaters();
      expect(list.first.role, RepeaterRole.guest);
      expect(list.last.sessionKnown, isFalse);
      expect(list.last.role, isNull);
      manage.sessions = [
        v1.RepeaterSessionInfo.fromJson({
          'public_key': kRep.toUpperCase(),
          'name': 'Alpha',
          'type': 2,
          'saved': false,
          'session': sessionJson(loggedIn: true, admin: false, permissions: 1),
        }),
      ];
      list = await backend.repeaters();
      expect((list.last.name, list.last.sessionKnown, list.last.role), ('Alpha', true, RepeaterRole.readOnly));
      // Known, but no session: not logged in.
      manage.sessions = [];
      list = await backend.repeaters();
      expect((list.last.sessionKnown, list.last.loggedIn, list.last.role), (true, false, null));
    });

    test('T17: owner info: anonymous repeater.owner, or owner_info with the version', () async {
      manage.script['repeater.owner'] = [
        (id) => opJson(id, 'repeater.owner', 'succeeded', result: {'name': 'Hill', 'owner': 'Marek\u0000\u0000'}),
      ];
      manage.script['repeater.owner_info'] = [
        (id) => opJson(id, 'repeater.owner_info', 'succeeded',
            result: {'name': 'Hill', 'owner': '', 'firmware_version': 'v1.19.0'}),
      ];
      final a = await (await backend.repeaterOwnerInfo(kRep)).result;
      expect(manage.started.last.$1, 'repeater.owner');
      expect(manage.started.last.$2, {'contact': kRep});
      expect((a.name, a.owner, a.firmwareVersion, a.versionAsked), ('Hill', 'Marek', null, false));
      final v = await (await backend.repeaterOwnerInfo(kRep, withVersion: true)).result;
      expect(manage.started.last.$1, 'repeater.owner_info');
      expect(manage.started.last.$2, {'public_key': kRep});
      expect((v.owner, v.firmwareVersion, v.versionAsked), (null, 'v1.19.0', true));
      // Old firmware: refused before sending; the anonymous request instead.
      manage.script['repeater.owner_info'] = [
        (id) => opJson(id, 'repeater.owner_info', 'failed', errorType: 'RadioRejected'),
      ];
      final o = await (await backend.repeaterOwnerInfo(kRep, withVersion: true)).result;
      expect(manage.started.last.$1, 'repeater.owner');
      expect((o.owner, o.firmwareVersion, o.versionTooOld), ('Marek', null, true));
    });

    test('T19: repeater.regions.anonymous: names and the clock', () async {
      manage.script['repeater.regions.anonymous'] = [
        (id) => opJson(id, 'repeater.regions.anonymous', 'succeeded',
            result: {'regions': ['*', 'pl-kra', ' ', 7], 'repeater_time': 1765000000}),
      ];
      final r = await (await backend.repeaterRegionsAnonymous(kRep)).result;
      expect(manage.started.last.$1, 'repeater.regions.anonymous');
      expect(manage.started.last.$2, {'public_key': kRep});
      expect(r.regions, ['*', 'pl-kra']);
      expect(r.repeaterTime, 1765000000);
    });

    test('T17: RepeaterRole.of', () {
      expect(RepeaterRole.of(isAdmin: true, permissions: 0), RepeaterRole.admin);
      expect(RepeaterRole.of(isAdmin: false, permissions: 3), RepeaterRole.admin);
      expect(RepeaterRole.of(isAdmin: false, permissions: 0x82), RepeaterRole.readWrite); // upper bits are flags
      expect(RepeaterRole.of(isAdmin: false, permissions: 1), RepeaterRole.readOnly);
      expect(RepeaterRole.of(isAdmin: false, permissions: 0), RepeaterRole.guest);
      // Old firmware: no byte; the server's role name, else guest.
      expect(RepeaterRole.of(isAdmin: false, role: 'read_only'), RepeaterRole.readOnly);
      expect(RepeaterRole.of(isAdmin: false), RepeaterRole.guest);
      expect(const RepeaterLogin(role: 'guest', permissions: 1).sessionRole, RepeaterRole.readOnly);
      expect(const RepeaterInfo(publicKey: 'k', name: 'n').role, isNull);
    });

    test('login: no password = the saved one, an empty one is sent as blank', () async {
      manage.script['repeater.login'] = [
        (id) => opJson(id, 'repeater.login', 'succeeded',
            cancellable: false,
            result: {'role': 'admin', 'is_admin': true, 'permissions': 3, 'password_saved': false, 'warning': 'not_saved'}),
      ];
      final r = await backend.loginRepeater(kRep, null);
      expect((r.permissions, r.sessionRole), (3, RepeaterRole.admin));
      expect(manage.started.last.$2, {'public_key': kRep, 'save': false});
      expect(r.isAdmin, isTrue);
      expect(r.warning, 'not_saved');
      expect(repeaterPasswordError('hasło-długie12'), 'long'); // 14 characters, 16 bytes
      expect(repeaterPasswordError('abc '), 'blank');
      expect(repeaterPasswordError(''), isNull);
      await backend.loginRepeater(kRep, '', save: true);
      expect(manage.started.last.$2, {'public_key': kRep, 'password': '', 'save': true});
    });
  });

  group('trace path helpers', () {
    test('3-byte hops are cut to 2 bytes, a return leg is added, typed hops are checked', () {
      expect(traceHopsOf('a1b2c3, d4e5f6'), ['a1b2', 'd4e5']);
      expect(withReturnPath(['a1', 'b2', 'c3']), ['a1', 'b2', 'c3', 'b2', 'a1']);
      expect(withReturnPath(['a1']), ['a1']);
      expect(traceHopsError(['a1', 'b2c3']), 'size');
      expect(traceHopsError(['zz']), 'hex');
      expect(traceHopsError(['a1b2c3']), 'size');
      expect(traceHopsError([for (var i = 0; i < 65; i++) 'a1']), 'long');
      expect(traceHopsError(['a1', 'b2']), isNull);
    });

    test('a trace to a node that forwards ends at the node; to a companion at its last repeater', () {
      final rep = Contact(publicKey: kRep, name: 'R', type: NodeType.repeater, onDevice: true, path: 'c1d2', hashSize: 1);
      expect(traceHopsTo(rep), ['c1', 'd2', 'ab']);
      final direct = Contact(publicKey: kRep, name: 'R', type: NodeType.repeater, onDevice: true, path: '', hashSize: 3);
      expect(traceHopsTo(direct), ['ab00']);
      final wide = Contact(publicKey: kRep, name: 'R', type: NodeType.room, onDevice: true, path: 'c1c1c1', hashSize: 3);
      expect(traceHopsTo(wide), ['c1c1', 'ab00']);
      final chat = Contact(publicKey: kChat, name: 'C', type: NodeType.chat, onDevice: true, path: 'c1', hashSize: 1);
      expect(traceHopsTo(chat), ['c1']);
      expect(traceHopsTo(Contact(publicKey: kChat, name: 'C', type: NodeType.chat, onDevice: true, path: '')), isNull);
      expect(traceHopsTo(Contact(publicKey: kRep, name: 'R', type: NodeType.repeater, onDevice: true)), isNull);
    });

    test('hop picker: repeaters by a piece of the name or key, on the radio first; hop width', () {
      final all = [
        const Contact(publicKey: 'aa11bb', name: 'PL-KRA Bolen', type: NodeType.repeater, lastSeen: 50),
        const Contact(publicKey: 'cc22dd', name: 'PL-KRA Wegrzce 2', type: NodeType.repeater, onDevice: true, lastSeen: 10),
        const Contact(publicKey: 'ee33ff', name: 'Kraków chat', type: NodeType.chat),
      ];
      expect([for (final c in filterRepeaters(all, 'kra')) c.name], ['PL-KRA Wegrzce 2', 'PL-KRA Bolen']);
      expect([for (final c in filterRepeaters(all, '22D')) c.name], ['PL-KRA Wegrzce 2']);
      expect(filterRepeaters(all, 'chat'), isEmpty);
      expect(traceHopWidth([], 3), 4);
      expect(traceHopWidth([], null), 2);
      expect(traceHopWidth(['a1b2'], 1), 4);
    });

    test('hop names: repeaters first, several matches counted', () {
      final all = [
        const Contact(publicKey: 'a1ff', name: 'Chat A', type: NodeType.chat),
        const Contact(publicKey: 'a1ee', name: 'Rep A', type: NodeType.repeater, onDevice: true),
      ];
      expect(contactsForHash(all, 'A1').first.name, 'Rep A');
    });
  });

  group('widgets', () {
    Widget app(Widget child) => ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: child),
          ),
        );

    testWidgets('a lost reply keeps the last answer and counts the tries', (t) async {
      var n = 0;
      await t.pumpWidget(app(OpRunner<List<LppValue>>(
        actionLabel: 'Ask',
        start: () async {
          n++;
          final result = n == 1
              ? Future.value(const [LppValue(channel: 1, type: 'temperature', value: 41.5)])
              : Future<List<LppValue>>.error(const ActionFailed('RadioTimeout'));
          return MeshOp(id: '$n', result: result, cancellable: true, cancel: () async {});
        },
        resultBuilder: (_, v) => LppView(values: v),
      )));
      await t.tap(find.text('Ask'));
      await t.pumpAndSettle();
      expect(find.text('41.5 °C'), findsOneWidget);
      expect(find.text('MCU temperature'), findsOneWidget);
      await t.tap(find.text('Ask'));
      await t.pumpAndSettle();
      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.textContaining('No reply'), findsOneWidget);
      expect(find.textContaining('2 tries'), findsOneWidget);
      expect(find.textContaining('Last answer'), findsOneWidget);
      expect(find.text('41.5 °C'), findsOneWidget);
    });

    testWidgets('autoStart runs once; cancel is offered while it waits', (t) async {
      var n = 0;
      var cancels = 0;
      await t.pumpWidget(app(OpRunner<int>(
        actionLabel: 'Ping',
        autoStart: true,
        start: () async {
          n++;
          return MeshOp(id: 'x', result: Future<int>.delayed(const Duration(seconds: 5), () => 1), cancellable: true,
              cancel: () async => cancels++);
        },
        resultBuilder: (_, v) => Text('got $v'),
      )));
      await t.pump();
      await t.pump();
      expect(n, 1);
      expect(find.text('Cancel'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      expect(cancels, 1);
      await t.pump(const Duration(seconds: 6));
      expect(find.text('got 1'), findsOneWidget);
    });
  });
}
