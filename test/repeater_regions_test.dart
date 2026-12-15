// WebView migration part 4 (2026-12-15): the native regions screen, the
// repeater page without its web section, and the info bubble.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/common/ui_helpers.dart';
import 'package:mc_app/features/radio/repeater_regions_page.dart';
import 'package:mc_app/features/radio/repeaters_page.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'outbox_test.dart' show FakeWrites;
import 'repeater_console_test.dart' show CliBackend, MemoryCliStore, pumpPage, rptKey;
import 'repeater_console_test.dart' as console show dir;
import 'stage45_test.dart' show FakeManage, opJson;
import 'support/fake_server.dart';

final l10n = AppLocalizationsEn();

const tree = RepeaterRegions(entries: [
  RepeaterRegion(name: '*', isRoot: true, isHome: true),
  RepeaterRegion(name: 'pl', depth: 1, parent: '*'),
  RepeaterRegion(name: 'pl-kra', depth: 2, parent: 'pl', floodAllowed: false),
  RepeaterRegion(name: 'de', depth: 1, parent: '*'),
], defaultScope: 'pl');

class RgBackend extends CliBackend {
  RgBackend({this.admin = true});
  final bool admin;

  int loads = 0;
  RepeaterRegions rtree = tree;
  final edits = <(RegionEdit, String?, String?)>[];
  RegionEditResult result = const RegionEditResult(outcome: 'applied', message: 'OK', unsaved: true);
  Object? editFails;
  Object? loadFails;

  @override
  Future<List<RepeaterInfo>> repeaters() async =>
      [RepeaterInfo(publicKey: rptKey, name: 'Hill', listed: true, loggedIn: true, isAdmin: admin)];

  MeshOp<T> _op<T>(Future<T> f) => MeshOp(id: 'op', result: f, cancellable: false, cancel: () async {});

  @override
  Future<MeshOp<RepeaterRegions>> repeaterRegions(String publicKey) async {
    loads++;
    final f = loadFails;
    return _op(f != null ? Future.error(f) : Future.value(rtree));
  }

  @override
  Future<MeshOp<RegionEditResult>> editRepeaterRegion(String publicKey, RegionEdit action,
      {String? name, String? parent}) async {
    edits.add((action, name, parent));
    final f = editFails;
    if (action == RegionEdit.save || action == RegionEdit.setDefault || action == RegionEdit.clearDefault) {
      return _op(f != null ? Future.error(f) : Future.value(RegionEditResult(outcome: result.outcome)));
    }
    return _op(f != null ? Future.error(f) : Future.value(result));
  }
}

Widget page({bool? isAdmin}) => RepeaterRegionsPage(serverId: 's1', publicKey: rptKey, name: 'Hill', isAdmin: isAdmin);

Future<void> openRow(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(Key('region-$name')));
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async => console.dir = await Directory.systemTemp.createTemp('rg'));

  testWidgets('the tree on opening: indented, flood, home, the default scope', (tester) async {
    final b = RgBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(b.loads, 1);
    expect(find.text(l10n.rgWildcard), findsOneWidget);
    expect(find.text('pl-kra'), findsOneWidget);
    expect(find.text(l10n.rgFloodDenied), findsOneWidget);
    expect(find.text(l10n.rgFloodAllowed), findsNWidgets(3));
    expect(find.text(l10n.rgHome), findsOneWidget);
    final pl = tester.widget<ListTile>(find.byKey(const Key('region-pl')));
    final kra = tester.widget<ListTile>(find.byKey(const Key('region-pl-kra')));
    expect((kra.contentPadding! as EdgeInsetsDirectional).start,
        greaterThan((pl.contentPadding! as EdgeInsetsDirectional).start));
    expect(find.descendant(of: find.byKey(const Key('regions-default')), matching: find.text('pl')), findsOneWidget);
    expect(find.byKey(const Key('regions-unsaved')), findsNothing);
  });

  testWidgets('deny flood: one command, the row changes, unsaved, no read again', (tester) async {
    final b = RgBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'de');
    await tapKey(tester, 'region-flood');
    expect(b.edits, [(RegionEdit.denyFlood, 'de', null)]);
    expect(find.text(l10n.rgFloodDenied), findsNWidgets(2));
    expect(find.byKey(const Key('regions-unsaved')), findsOneWidget);
    expect(b.loads, 1);

    // Save: the banner goes.
    await tapKey(tester, 'regions-save');
    expect(b.edits.last.$1, RegionEdit.save);
    expect(find.text(l10n.rgSaved), findsOneWidget);
    expect(find.byKey(const Key('regions-unsaved')), findsNothing);
  });

  testWidgets('the root: only flood (and home when it is not)', (tester) async {
    final b = RgBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, '*');
    expect(find.byKey(const Key('region-flood')), findsOneWidget);
    expect(find.byKey(const Key('region-home')), findsNothing); // it is the home
    expect(find.byKey(const Key('region-move')), findsNothing);
    expect(find.byKey(const Key('region-remove')), findsNothing);
  });

  testWidgets('home: the mark moves to the region', (tester) async {
    final b = RgBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'pl');
    await tapKey(tester, 'region-home');
    expect(b.edits.single, (RegionEdit.setHome, 'pl', null));
    final home = find.text(l10n.rgHome);
    expect(home, findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('region-pl')), matching: home), findsOneWidget);
  });

  testWidgets('add: name checked (rule, taken), parent, then the tree is read again', (tester) async {
    final b = RgBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await tapKey(tester, 'regions-add');
    final ok = find.byKey(const Key('region-add-ok'));
    await tester.enterText(find.byKey(const Key('region-name')), 'a b');
    await tester.pump();
    expect(find.text(l10n.rgNameChar), findsOneWidget);
    expect(tester.widget<FilledButton>(ok).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('region-name')), 'pl');
    await tester.pump();
    expect(find.text(l10n.rgNameTaken), findsOneWidget);
    await tester.enterText(find.byKey(const Key('region-name')), 'x' * 31);
    await tester.pump();
    expect(find.text(l10n.rgNameLong), findsOneWidget);
    await tester.enterText(find.byKey(const Key('region-name')), 'pl-waw');
    await tester.pump();
    await tester.tap(find.byKey(const Key('region-parent')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('pl').last);
    await tester.pumpAndSettle();
    await tester.tap(ok);
    await tester.pumpAndSettle();
    expect(b.edits.single, (RegionEdit.add, 'pl-waw', 'pl'));
    expect(find.text(l10n.rgAddedUnder('pl-waw', 'pl')), findsOneWidget);
    expect(b.loads, 2);
  });

  testWidgets('move: not into itself or under it; the same place sends nothing', (tester) async {
    final b = RgBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'pl');
    await tapKey(tester, 'region-move');
    expect(find.byKey(const Key('pick-pl')), findsNothing);
    expect(find.byKey(const Key('pick-pl-kra')), findsNothing);
    expect(find.byKey(const Key('pick-de')), findsOneWidget);
    await tapKey(tester, 'pick-ok'); // already at the top level
    expect(b.edits, isEmpty);

    await openRow(tester, 'pl');
    await tapKey(tester, 'region-move');
    await tapKey(tester, 'pick-de');
    await tapKey(tester, 'pick-ok');
    expect(b.edits.single, (RegionEdit.move, 'pl', 'de'));
    expect(find.text(l10n.rgMoved('pl', 'de')), findsOneWidget);
    expect(b.loads, 2);
  });

  testWidgets('a move whose flood could not be denied again says so', (tester) async {
    final b = RgBackend()
      ..result = const RegionEditResult(outcome: 'applied', unsaved: true, floodRestored: false);
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'pl-kra');
    await tapKey(tester, 'region-move');
    await tapKey(tester, 'pick-');
    await tapKey(tester, 'pick-ok');
    expect(b.edits.single, (RegionEdit.move, 'pl-kra', ''));
    expect(find.text(l10n.rgMovedFloodLost('pl-kra')), findsOneWidget);
  });

  testWidgets('remove: asked first; a refusal shows the words and reads nothing', (tester) async {
    final b = RgBackend()..result = const RegionEditResult(outcome: 'refused', message: 'Err - not empty');
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'pl');
    await tapKey(tester, 'region-remove');
    expect(find.text(l10n.rgRemoveTitle('pl')), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.rgRemove)));
    await tester.pumpAndSettle();
    expect(b.edits.single, (RegionEdit.remove, 'pl', null));
    expect(find.text(l10n.repeaterOutcomeRefused('Err - not empty')), findsOneWidget);
    expect(find.byKey(const Key('regions-unsaved')), findsNothing);
    expect(b.loads, 1);
  });

  testWidgets('no reply: may have been done, read again, and Save is offered', (tester) async {
    final b = RgBackend()..editFails = const ActionFailed('RadioTimeout', maybeDone: true);
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'de');
    await tapKey(tester, 'region-flood');
    expect(find.text('${l10n.opNoReply} ${l10n.maybeDone} ${l10n.rgReadAgain}'), findsOneWidget);
    expect(find.byKey(const Key('regions-unsaved')), findsOneWidget);
    // The row is not changed on a guess.
    expect(find.text(l10n.rgFloodDenied), findsOneWidget);
  });

  testWidgets('default scope: picked, applied, never from an unread one', (tester) async {
    final b = RgBackend()..rtree = tree.copyWith(defaultKnown: false, defaultScope: () => null);
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(find.text(l10n.rgDefaultUnknown), findsOneWidget);
    await tapKey(tester, 'regions-default');
    // Nothing chosen: OK is off.
    expect(tester.widget<FilledButton>(find.byKey(const Key('pick-ok'))).onPressed, isNull);
    await tapKey(tester, 'pick-');
    await tapKey(tester, 'pick-ok');
    expect(b.edits.single, (RegionEdit.clearDefault, null, null));
    expect(find.text(l10n.rgDefaultCleared), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('regions-default')), matching: find.text(l10n.rgDefaultNone)),
        findsOneWidget);
    // The default is saved at once: no banner.
    expect(find.byKey(const Key('regions-unsaved')), findsNothing);

    await tapKey(tester, 'regions-default');
    await tapKey(tester, 'pick-de');
    await tapKey(tester, 'pick-ok');
    expect(b.edits.last, (RegionEdit.setDefault, 'de', null));
  });

  testWidgets('the (i) of a tappable row shows its bubble, not the row\'s dialog', (tester) async {
    final b = RgBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await tester.tap(find.descendant(of: find.byKey(const Key('regions-default')), matching: find.byType(InfoHint)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.rgDefaultInfo), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
  });

  testWidgets('a cut tree: the banner, no actions on its last row', (tester) async {
    final b = RgBackend()..rtree = const RepeaterRegions(truncated: true, entries: [
          RepeaterRegion(name: '*', isRoot: true),
          RepeaterRegion(name: 'pl', depth: 1, parent: '*'),
          RepeaterRegion(name: 'pl-kr', depth: 2, parent: 'pl'),
        ]);
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(find.byKey(const Key('regions-truncated')), findsOneWidget);
    await openRow(tester, 'pl-kr');
    expect(find.text(l10n.rgLastCut), findsOneWidget);
    expect(find.byKey(const Key('region-flood')), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    // Not offered as a default nor as a parent; Add warns.
    await tapKey(tester, 'regions-default');
    expect(find.byKey(const Key('pick-pl')), findsOneWidget);
    expect(find.byKey(const Key('pick-pl-kr')), findsNothing);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    await tapKey(tester, 'regions-add');
    expect(find.byKey(const Key('region-add-cut')), findsOneWidget);
  });

  testWidgets('leaving with unsaved changes asks; the flag outlives the page', (tester) async {
    final b = RgBackend();
    final c = await pumpPage(
      tester,
      b,
      MemoryCliStore(),
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page())),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await openRow(tester, 'de');
    await tapKey(tester, 'region-flood');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(l10n.rgLeaveTitle), findsOneWidget);
    await tester.tap(find.text(l10n.rgLeave));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(c.read(regionsUnsavedProvider(('s1', rptKey))), isTrue);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('regions-unsaved')), findsOneWidget);
  });

  testWidgets('a guest: no actions, no add', (tester) async {
    final b = RgBackend(admin: false);
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(find.byKey(const Key('regions-add')), findsNothing);
    expect(tester.widget<ListTile>(find.byKey(const Key('region-pl'))).enabled, isFalse);
  });

  testWidgets('a failed read: the error and Try again', (tester) async {
    final b = RgBackend()..loadFails = const ActionFailed('AdminRequired');
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(find.text(l10n.errAdminRequired), findsOneWidget);
    b.loadFails = null;
    await tester.tap(find.text(l10n.opTryAgain));
    await tester.pumpAndSettle();
    expect(find.text('pl-kra'), findsOneWidget);
  });

  test('region names: the firmware rule in bytes', () {
    expect(regionNameError(''), 'empty');
    expect(regionNameError('pl-kra#1\$'), isNull);
    expect(regionNameError('Żarnów'), isNull); // bytes from A up
    expect(regionNameError('a b'), 'char');
    expect(regionNameError('a.b'), 'char');
    expect(regionNameError('ż' * 15), isNull); // 30 bytes
    expect(regionNameError('ż' * 16), 'long');
  });

  test('the tree as the server sends it; descendants', () {
    final r = RepeaterRegions.of({
      'entries': [
        {'name': '*', 'depth': 0, 'parent': null, 'flood_allowed': true, 'is_home': false, 'is_root': true},
        {'name': 'pl', 'depth': 1, 'parent': '*', 'flood_allowed': false, 'is_home': true, 'is_root': false},
        {'name': 'pl-kra', 'depth': 2, 'parent': 'pl', 'flood_allowed': true, 'is_home': false, 'is_root': false},
      ],
      'truncated': false,
      'default_known': true,
      'default_scope': '',
    });
    expect(r.entries[1].floodAllowed, isFalse);
    expect(r.entries[1].isHome, isTrue);
    expect(r.entries[1].parentName, '');
    expect(r.defaultScope, isNull);
    expect(r.descendantsOf('pl'), {'pl-kra'});
    expect(r.descendantsOf('pl-kra'), isEmpty);
    final e = RegionEditResult.of({'outcome': 'applied', 'unsaved': true, 'flood_restored': false, 'message': ' '});
    expect(e.applied && e.unsaved, isTrue);
    expect(e.floodRestored, isFalse);
    expect(e.message, isNull);
  });

  group('the repeater page', () {
    testWidgets('regions are native; one web tile (the analyzer), no headers for single tools', (tester) async {
      final b = RgBackend();
      await pumpPage(tester, b, MemoryCliStore(), RepeaterPage(serverId: 's1', publicKey: rptKey, name: 'Hill'));
      expect(find.text('IN THE WEB UI'), findsNothing);
      for (final gone in [l10n.repeaterStatus, l10n.repeaterTelemetry, l10n.repeaterClock, l10n.neighboursTitle]) {
        expect(find.text(gone.toUpperCase()), findsNothing);
      }
      expect(find.text(l10n.repeaterSession.toUpperCase()), findsOneWidget);
      final regions = find.byKey(const Key('repeater-regions'));
      await tester.scrollUntilVisible(regions, 200);
      await tester.pumpAndSettle();
      final analyzer = find.byKey(const Key('repeater-analyzer'));
      expect(analyzer, findsOneWidget);
      expect(find.text(l10n.repeaterAnalyzer), findsOneWidget);
      // Regions, then the analyzer, then the diagnostics.
      expect(tester.getTopLeft(regions).dy, lessThan(tester.getTopLeft(analyzer).dy));
      expect(find.byIcon(Icons.open_in_new), findsOneWidget);
      await tester.tap(regions);
      await tester.pumpAndSettle();
      expect(find.byType(RepeaterRegionsPage), findsOneWidget);
      expect(b.loads, 1);
    });

    testWidgets('the session: role and last login, the rest in the bubble', (tester) async {
      final b = RgBackend();
      await pumpPage(tester, b, MemoryCliStore(), RepeaterPage(serverId: 's1', publicKey: rptKey, name: 'Hill'));
      final session = find.byKey(const Key('repeater-session'));
      expect(find.descendant(of: session, matching: find.text(l10n.roleAdminShort)), findsOneWidget);
      expect(find.textContaining(l10n.repeaterLoggedIn(l10n.roleAdmin)), findsNothing);
      await tester.tap(find.byKey(const Key('repeater-session-info')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining(l10n.repeaterLoggedIn(l10n.roleAdmin)), findsOneWidget);
      // A tap anywhere hides it.
      await tester.tapAt(const Offset(200, 500));
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.repeaterLoggedIn(l10n.roleAdmin)), findsNothing);
    });

    testWidgets('a stale session marks the (i)', (tester) async {
      final b = _StaleBackend();
      await pumpPage(tester, b, MemoryCliStore(), RepeaterPage(serverId: 's1', publicKey: rptKey, name: 'Hill'));
      final hint = tester.widget<InfoHint>(find.byKey(const Key('repeater-session-info')));
      expect(hint.attention, isTrue);
      expect(hint.message, contains(l10n.repeaterStaleHint));
      expect(find.text(l10n.repeaterStaleHint), findsNothing);
    });
  });

  group('RemoteBackend regions', () {
    late FakeManage manage;
    late RemoteBackend backend;

    setUp(() async {
      manage = FakeManage();
      backend = RemoteBackend(
        serverId: 's1',
        dataDir: Directory.systemTemp,
        source: FakeSyncSource(),
        writes: FakeWrites(),
        sink: _Sink(),
        manage: manage,
        lastRadio: 'aa11',
        openDb: (_, _, _) => DataDb.memory(),
      );
      await backend.start();
    });
    tearDown(() => backend.dispose());

    test('read and edits as the API has them', () async {
      manage.script['repeater.regions.read'] = [
        (id) => opJson(id, 'repeater.regions.read', 'succeeded', result: {
              'entries': [
                {'name': '*', 'depth': 0, 'parent': null, 'flood_allowed': true, 'is_home': true, 'is_root': true},
              ],
              'truncated': true,
              'default_known': false,
              'default_scope': null,
            }),
      ];
      final r = await (await backend.repeaterRegions(rptKey)).result;
      sentIs(manage, ('repeater.regions.read', {'public_key': rptKey}));
      expect(r.truncated, isTrue);
      expect(r.defaultKnown, isFalse);

      manage.script['repeater.regions.edit'] = [
        (id) => opJson(id, 'repeater.regions.edit', 'succeeded', result: {
              'action': 'add',
              'name': 'pl',
              'parent': null,
              'outcome': 'applied',
              'message': 'OK',
              'unsaved': true,
              'flood_restored': null,
            }),
      ];
      final e = await (await backend.editRepeaterRegion(rptKey, RegionEdit.add, name: ' pl ', parent: '')).result;
      sentIs(manage,
          ('repeater.regions.edit', {'public_key': rptKey, 'action': 'add', 'name': 'pl', 'parent': ''}));
      expect(e.unsaved, isTrue);
      await (await backend.editRepeaterRegion(rptKey, RegionEdit.save)).result;
      sentIs(manage, ('repeater.regions.edit', {'public_key': rptKey, 'action': 'save'}));
      await (await backend.editRepeaterRegion(rptKey, RegionEdit.denyFlood, name: 'pl', parent: 'x')).result;
      sentIs(manage,
          ('repeater.regions.edit', {'public_key': rptKey, 'action': 'deny_flood', 'name': 'pl'}));
      final before = manage.started.length;
      expect(() => backend.editRepeaterRegion(rptKey, RegionEdit.remove, name: ' '), throwsArgumentError);
      expect(manage.started.length, before);
    });

    test('no reply to an edit may have been done', () async {
      manage.script['repeater.regions.edit'] = [
        (id) => opJson(id, 'repeater.regions.edit', 'failed', errorType: 'RadioTimeout'),
      ];
      final op = await backend.editRepeaterRegion(rptKey, RegionEdit.remove, name: 'pl');
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.maybeDone, 'maybeDone', isTrue)));
    });
  });
}

class _StaleBackend extends RgBackend {
  @override
  Future<List<RepeaterInfo>> repeaters() async =>
      [RepeaterInfo(publicKey: rptKey, name: 'Hill', listed: true, loggedIn: true, isAdmin: true, stale: true)];
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

void sentIs(FakeManage m, (String, Map<String, Object?>) want) {
  expect(m.started.last.$1, want.$1);
  expect(m.started.last.$2, want.$2);
}
