// WebView migration part 2 (testing week T11): the native neighbours screen.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/radio/repeater_neighbours_page.dart';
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
final hillKey = 'beef0123${'1' * 56}';

class NbBackend extends CliBackend {
  NbBackend({this.admin = true, this.listed = true}) {
    contacts.add(Contact(publicKey: hillKey, name: 'Beef Hill', type: NodeType.repeater, lat: 50.01, lon: 19.95));
  }
  final bool admin;
  final bool listed;

  int loads = 0;
  RepeaterNeighbours list = const RepeaterNeighbours(total: 3, fetched: 2, neighbours: [
    RepeaterNeighbour(prefix: 'beef0123', name: 'Beef Hill', lat: 50.01, lon: 19.95, snr: 7.25, secsAgo: 75),
    RepeaterNeighbour(prefix: 'c0ffee00', snr: -9.5, secsAgo: 4000),
  ]);
  final removed = <String>[];
  int removedAll = 0;
  int discovered = 0;
  RepeaterOutcome outcome = const RepeaterOutcome(outcome: 'applied', message: 'OK');
  Object? removeFails;

  @override
  Future<List<RepeaterInfo>> repeaters() async => [
        if (listed) RepeaterInfo(publicKey: rptKey, name: 'Hill', listed: true, loggedIn: true, isAdmin: admin),
      ];
  @override
  Stream<List<Contact>> watchContacts() => Stream.value(contacts);

  MeshOp<T> _op<T>(Future<T> f) => MeshOp(id: 'op', result: f, cancellable: false, cancel: () async {});

  @override
  Future<MeshOp<RepeaterNeighbours>> repeaterNeighbours(String publicKey) async {
    loads++;
    return _op(Future.value(list));
  }

  @override
  Future<MeshOp<RepeaterOutcome>> removeRepeaterNeighbour(String publicKey, String prefix) async {
    removed.add(prefix);
    final f = removeFails;
    return _op(f != null ? Future.error(f) : Future.value(outcome));
  }

  @override
  Future<MeshOp<RepeaterOutcome>> removeAllRepeaterNeighbours(String publicKey) async {
    removedAll++;
    return _op(Future.value(outcome));
  }

  @override
  Future<MeshOp<RepeaterOutcome>> discoverRepeaterNeighbours(String publicKey) async {
    discovered++;
    return _op(Future.value(outcome));
  }
}

Widget page({bool? isAdmin}) =>
    RepeaterNeighboursPage(serverId: 's1', publicKey: rptKey, name: 'Hill', isAdmin: isAdmin);

Future<void> openRow(WidgetTester tester, String prefix) async {
  await tester.tap(find.byKey(Key('neighbour-$prefix')));
  await tester.pumpAndSettle();
}

Future<void> confirmDialog(WidgetTester tester, String ok) async {
  await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(ok)));
  await tester.pumpAndSettle();
}

/// The texts of the menu's items, the menu closed again.
Future<List<String>> menuItems(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('neighbours-menu')));
  await tester.pumpAndSettle();
  final texts = [
    for (final e in find.descendant(of: find.byType(PopupMenuItem<String>), matching: find.byType(Text)).evaluate())
      (e.widget as Text).data!,
  ];
  await tester.tapAt(const Offset(10, 300));
  await tester.pumpAndSettle();
  return texts;
}

void main() {
  setUpAll(() async => console.dir = await Directory.systemTemp.createTemp('nb'));

  testWidgets('the repeater page opens the native neighbours, the web tile is gone', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), RepeaterPage(serverId: 's1', publicKey: rptKey, name: 'Hill'));
    // In the web UI: regions and the routes, no neighbours (settings: part 3).
    expect(find.byIcon(Icons.open_in_new), findsNWidgets(2));
    final tile = find.byKey(const Key('repeater-neighbours'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(RepeaterNeighboursPage), findsOneWidget);
    expect(b.loads, 1);
  });

  testWidgets('the list on opening: names or prefixes, SNR, heard, the partial count', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(b.loads, 1);
    expect(find.text('Beef Hill'), findsOneWidget);
    expect(find.text('[c0ffee00]'), findsOneWidget);
    expect(find.text('7.25 dB'), findsOneWidget);
    expect(find.text(l10n.neighbourHeardAgo('1 min 15 s')), findsOneWidget);
    expect(find.text(l10n.neighbourHeardAgo('1 h 6 min')), findsOneWidget);
    final count = tester.widget<Text>(find.byKey(const Key('neighbours-count'))).data!;
    expect(count, startsWith('${l10n.neighboursCount(3)} · ${l10n.neighboursPartial(2)}'));
    await tester.tap(find.byKey(const Key('neighbours-refresh')));
    await tester.pumpAndSettle();
    expect(b.loads, 2);
  });

  testWidgets('none: says so', (tester) async {
    final b = NbBackend()..list = const RepeaterNeighbours(total: 0, fetched: 0, neighbours: []);
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(find.textContaining(l10n.neighboursNone), findsOneWidget);
    expect(find.byKey(const Key('neighbours-map')), findsNothing);
  });

  testWidgets('remove one: asked first, the prefix goes, the list is read again', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'c0ffee00');
    expect(find.text('c0ffee00'), findsOneWidget); // the key prefix row
    expect(find.text(l10n.neighbourAgo('1 h 6 min')), findsOneWidget); // heard, not "heard … ago" twice
    await tester.tap(find.byKey(const Key('neighbour-remove')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.neighbourRemoveTitle('[c0ffee00]')), findsOneWidget);
    // Cancelled: nothing sent.
    await confirmDialog(tester, l10n.cancel);
    expect(b.removed, isEmpty);

    await openRow(tester, 'c0ffee00');
    await tester.tap(find.byKey(const Key('neighbour-remove')));
    await tester.pumpAndSettle();
    await confirmDialog(tester, l10n.remove);
    expect(b.removed, ['c0ffee00']);
    expect(b.removedAll, 0);
    expect(find.text(l10n.neighbourRemoved('[c0ffee00]')), findsOneWidget);
    expect(b.loads, 2);
  });

  testWidgets('a refusal is not a removal: the words shown, the list not read again', (tester) async {
    final b = NbBackend()..outcome = const RepeaterOutcome(outcome: 'refused', message: 'Err - not found');
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'beef0123');
    await tester.tap(find.byKey(const Key('neighbour-remove')));
    await tester.pumpAndSettle();
    await confirmDialog(tester, l10n.remove);
    expect(b.removed, ['beef0123']);
    expect(find.text(l10n.repeaterOutcomeRefused('Err - not found')), findsOneWidget);
    expect(find.text(l10n.neighbourRemoved('Beef Hill')), findsNothing);
    expect(b.loads, 1);
  });

  testWidgets('no reply to a removal: it may have been done', (tester) async {
    final b = NbBackend()..removeFails = const ActionFailed('RadioTimeout', maybeDone: true);
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'beef0123');
    await tester.tap(find.byKey(const Key('neighbour-remove')));
    await tester.pumpAndSettle();
    await confirmDialog(tester, l10n.remove);
    expect(find.text('${l10n.opNoReply} ${l10n.maybeDone}'), findsOneWidget);
  });

  testWidgets('remove all: its own call, after the question', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await tester.tap(find.byKey(const Key('neighbours-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.neighboursRemoveAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.neighboursRemoveAllTitle('Hill')), findsOneWidget);
    await confirmDialog(tester, l10n.neighboursRemoveAll);
    expect(b.removedAll, 1);
    expect(b.removed, isEmpty);
    expect(find.text(l10n.neighboursRemovedAll), findsOneWidget);
    expect(b.loads, 2);
  });

  testWidgets('discover: sent, the list is not read again', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await tester.tap(find.byKey(const Key('neighbours-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.neighboursDiscover));
    await tester.pumpAndSettle();
    expect(b.discovered, 1);
    expect(find.text(l10n.neighboursDiscoverSent), findsOneWidget);
    expect(b.loads, 1);
  });

  testWidgets('a guest: no menu, no removal', (tester) async {
    final b = NbBackend(admin: false);
    await pumpPage(tester, b, MemoryCliStore(), page());
    // The menu holds only the export.
    expect(await menuItems(tester), [l10n.neighboursExport]);
    await openRow(tester, 'beef0123');
    expect(find.byKey(const Key('neighbour-remove')), findsNothing);
  });

  testWidgets('a repeater the server does not list: the actions are offered', (tester) async {
    final b = NbBackend(listed: false);
    await pumpPage(tester, b, MemoryCliStore(), page());
    expect(await menuItems(tester), [l10n.neighboursExport, l10n.neighboursDiscover, l10n.neighboursRemoveAll]);
    await tester.pumpWidget(const SizedBox());
    await pumpPage(tester, b, MemoryCliStore(), page(isAdmin: false));
    expect(await menuItems(tester), [l10n.neighboursExport]);
  });

  testWidgets('export is in the menu once the list is there', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await tester.tap(find.byKey(const Key('neighbours-menu')));
    await tester.pumpAndSettle();
    final item = find.ancestor(of: find.text(l10n.neighboursExport), matching: find.byType(PopupMenuItem<String>));
    expect(tester.widget<PopupMenuItem<String>>(item).enabled, isTrue);
  });

  test('the CSV: a header, quoted where needed, heard_at counted back', () {
    const data = RepeaterNeighbours(total: 2, fetched: 2, neighbours: [
      RepeaterNeighbour(prefix: 'beef0123', name: 'Hill, "top"', lat: 50.01, lon: 19.95, snr: 7.25, secsAgo: 75),
      RepeaterNeighbour(prefix: 'c0ffee00'),
    ]);
    final csv = neighboursCsv(data, DateTime.utc(2026, 12, 14, 10, 30, 0));
    expect(csv, startsWith('﻿'));
    expect(csv.substring(1).split('\r\n'), [
      'prefix,name,snr_db,heard_secs_ago,heard_at,lat,lon',
      'beef0123,"Hill, ""top""",7.25,75,2026-12-14T10:28:45.000Z,50.01,19.95',
      'c0ffee00,,,,,,',
      '',
    ]);
    // A name a spreadsheet would run as a formula stays text; a negative SNR stays a number.
    const evil = RepeaterNeighbours(total: 1, fetched: 1, neighbours: [
      RepeaterNeighbour(prefix: 'dd00', name: '=HYPERLINK("x")', snr: -9.5),
    ]);
    expect(neighboursCsv(evil, DateTime.utc(2026)).split('\r\n')[1], 'dd00,"\'=HYPERLINK(""x"")",-9.5,,,,');
    expect(neighboursCsvName('PL-KRA Wegrzce 2🔋', DateTime(2026, 12, 14, 9, 5)),
        'neighbours_PL-KRA_Wegrzce_2_20261214-0905.csv');
    expect(neighboursCsvName('🔋', DateTime(2026, 1, 2, 3, 4)), 'neighbours_repeater_20260102-0304.csv');
  });

  testWidgets('the details lead to the contact with that prefix', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await openRow(tester, 'beef0123');
    expect(find.byKey(const Key('neighbour-contact')), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // closes the sheet
    await tester.pumpAndSettle();
    await openRow(tester, 'c0ffee00');
    expect(find.byKey(const Key('neighbour-contact')), findsNothing);
  });

  testWidgets('the map: who has a position, a tap leads to the details', (tester) async {
    final b = NbBackend();
    await pumpPage(tester, b, MemoryCliStore(), page());
    await tester.tap(find.byKey(const Key('neighbours-map')));
    await tester.pumpAndSettle();
    expect(find.byType(NeighboursMapPage), findsOneWidget);
    final note = tester.widget<Text>(find.byKey(const Key('neighbours-map-note'))).data!;
    // The repeater (CliBackend's contact) has no position.
    expect(note, '${l10n.neighboursOnMap(1, 2)}\n${l10n.neighboursMapNoCenter}');
    await tester.tap(find.byKey(const Key('neighbour-marker-beef0123')));
    await tester.pumpAndSettle();
    expect(find.byType(NeighboursMapPage), findsNothing);
    expect(find.byKey(const Key('neighbour-remove')), findsOneWidget);
  });

  test('neighbourContact: only one contact with the prefix', () {
    const n = RepeaterNeighbour(prefix: 'ab12');
    final a = Contact(publicKey: 'ab12${'0' * 60}', name: 'A', type: NodeType.repeater);
    final b = Contact(publicKey: 'ab12${'1' * 60}', name: 'B', type: NodeType.repeater);
    expect(neighbourContact([a], n), a);
    expect(neighbourContact([a, b], n), isNull);
    expect(neighbourContact([a], const RepeaterNeighbour(prefix: '')), isNull);
  });

  test('the result as the server sends it', () {
    final r = RepeaterNeighbours.of({
      'total': 4,
      'fetched': 1,
      'neighbours': [
        {'prefix': 'ABCD0123', 'name': '  ', 'lat': null, 'lon': null, 'snr': 3, 'secs_ago': 12.0},
      ],
    });
    expect(r.total, 4);
    expect(r.fetched, 1);
    final n = r.neighbours.single;
    expect(n.prefix, 'abcd0123');
    expect(n.name, isNull);
    expect(n.snr, 3.0);
    expect(n.secsAgo, 12);
    expect(n.hasPosition, isFalse);
    final o = RepeaterOutcome.of({'all': true, 'outcome': 'applied', 'message': 'OK'});
    expect(o.applied, isTrue);
    expect(RepeaterOutcome.of(null).outcome, 'failed');
  });

  group('RemoteBackend neighbours', () {
    late FakeManage manage;
    late RemoteBackend backend;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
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

    test('the list', () async {
      manage.script['repeater.neighbours'] = [
        (id) => opJson(id, 'repeater.neighbours', 'succeeded', result: {
              'total': 1,
              'fetched': 1,
              'neighbours': [
                {'prefix': 'beef0123', 'name': 'Beef', 'lat': 50.0, 'lon': 19.9, 'snr': 6.5, 'secs_ago': 30},
              ],
            }),
      ];
      final r = await (await backend.repeaterNeighbours(rptKey)).result;
      sent(manage, 'repeater.neighbours', {'public_key': rptKey});
      expect(r.neighbours.single.name, 'Beef');
      expect(r.neighbours.single.hasPosition, isTrue);
    });

    test('one prefix, or all, never both; no empty prefix', () async {
      manage.script['repeater.neighbour_remove'] = [
        (id) => opJson(id, 'repeater.neighbour_remove', 'succeeded',
            result: {'all': false, 'outcome': 'applied', 'message': 'OK'}),
      ];
      final one = await (await backend.removeRepeaterNeighbour(rptKey, 'BEEF0123')).result;
      sent(manage, 'repeater.neighbour_remove', {'public_key': rptKey, 'prefix': 'beef0123'});
      expect(one.applied, isTrue);
      manage.script['repeater.neighbour_remove'] = [
        (id) => opJson(id, 'repeater.neighbour_remove', 'succeeded',
            result: {'all': true, 'outcome': 'refused', 'message': 'Err'}),
      ];
      final all = await (await backend.removeAllRepeaterNeighbours(rptKey)).result;
      sent(manage, 'repeater.neighbour_remove', {'public_key': rptKey, 'all': true});
      expect(all.applied, isFalse);
      expect(all.message, 'Err');
      final before = manage.started.length;
      for (final bad in ['', '  ', 'abc', 'zz00']) {
        expect(() => backend.removeRepeaterNeighbour(rptKey, bad), throwsArgumentError);
      }
      expect(manage.started.length, before);
    });

    test('no reply to a removal may have been done', () async {
      manage.script['repeater.neighbour_remove'] = [
        (id) => opJson(id, 'repeater.neighbour_remove', 'failed', errorType: 'RadioTimeout'),
      ];
      final op = await backend.removeRepeaterNeighbour(rptKey, 'beef');
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.maybeDone, 'maybeDone', isTrue)));
    });

    test('discover is the repeater action', () async {
      manage.script['repeater.action'] = [
        (id) => opJson(id, 'repeater.action', 'succeeded',
            result: {'action': 'discover_neighbours', 'outcome': 'applied', 'message': 'OK'}),
      ];
      final o = await (await backend.discoverRepeaterNeighbours(rptKey)).result;
      sent(manage, 'repeater.action', {'public_key': rptKey, 'action': 'discover_neighbours'});
      expect(o.applied, isTrue);
    });
  });
}

void sent(FakeManage m, String kind, Map<String, Object?> params) {
  expect(m.started.last.$1, kind);
  expect(m.started.last.$2, params);
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}
