// T17 (testing week, 2026-12-15): the repeater page shows its tools by the
// login role, as the firmware answers them (simple_repeater 1.19): every
// login gets status, telemetry and neighbours; only an admin gets the
// console, settings and regions. A session the node forgot says so.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/common/ui_helpers.dart';
import 'package:mc_app/features/radio/repeater_neighbours_page.dart';
import 'package:mc_app/features/radio/repeater_regions_page.dart';
import 'package:mc_app/features/radio/probe_pages.dart' show InfoSectionRows;
import 'package:mc_app/features/radio/repeaters_page.dart';

import 'repeater_console_test.dart' show CliBackend, MemoryCliStore, l10n, pumpPage, rptKey;
import 'repeater_console_test.dart' as console show dir;
import 'repeater_neighbours_test.dart' show menuItems;

const timeout = ActionFailed('RadioTimeout');

class RoleBackend extends CliBackend {
  RoleBackend(this.info);

  /// Null: the repeater is not in the server's list and its session is not known.
  final RepeaterInfo? info;
  Object? statusFails;
  Object? clockFails;
  Object? telemetryFails;
  Object? neighboursFails;
  Object? ownerFails;
  int statusAsked = 0;
  Set<Cap> features = const {};
  final ownerAsked = <bool>[];
  bool tooOld = false;
  final actions = <RepeaterAction>[];
  RepeaterOutcome actionOutcome = const RepeaterOutcome(outcome: 'applied', message: 'OK');
  int regionsAnonAsked = 0;
  int regionsTreeAsked = 0;
  Object? regionsAnonFails;
  List<String> regionNames = const ['*', 'pl-kra'];

  @override
  Future<MeshOp<RepeaterOutcome>> repeaterAction(String publicKey, RepeaterAction action, {String? confirmName}) async {
    actions.add(action);
    return _op(Future.value(actionOutcome));
  }

  @override
  Future<MeshOp<RepeaterRegionNames>> repeaterRegionsAnonymous(String publicKey) async {
    regionsAnonAsked++;
    final f = regionsAnonFails;
    return _op(f != null ? Future.error(f) : Future.value(RepeaterRegionNames(regions: regionNames, repeaterTime: 1)));
  }

  @override
  Future<MeshOp<RepeaterRegions>> repeaterRegions(String publicKey) async {
    regionsTreeAsked++;
    return _op(Future.value(const RepeaterRegions(entries: [RepeaterRegion(name: '*', isRoot: true)])));
  }

  @override
  Future<Capabilities> loadCapabilities() async =>
      Capabilities({...features, Cap.repeaterNeighbours, Cap.repeaterConsole, Cap.repeaterAdmin});

  @override
  Future<MeshOp<RepeaterOwnerInfo>> repeaterOwnerInfo(String publicKey, {bool withVersion = false}) async {
    ownerAsked.add(withVersion);
    final f = ownerFails;
    return _op(f != null
        ? Future.error(f)
        : Future.value(RepeaterOwnerInfo(
            name: 'Hill',
            owner: 'Marek',
            firmwareVersion: withVersion && !tooOld ? 'v1.19.0' : null,
            versionAsked: withVersion,
            versionTooOld: withVersion && tooOld)));
  }

  @override
  Future<List<RepeaterInfo>> repeaters() async => [?info];

  MeshOp<T> _op<T>(Future<T> f) => MeshOp(id: 'op', result: f, cancellable: false, cancel: () async {});

  @override
  Future<MeshOp<RepeaterStatus>> repeaterStatus(String publicKey) async {
    statusAsked++;
    final f = statusFails;
    return _op(f != null ? Future.error(f) : Future.value(const RepeaterStatus({'battery_mv': 4100})));
  }

  @override
  Future<MeshOp<List<LppValue>>> repeaterTelemetry(String publicKey) async {
    final f = telemetryFails;
    return _op(f != null ? Future.error(f) : Future.value(const <LppValue>[]));
  }

  @override
  Future<MeshOp<RepeaterClock>> repeaterClock(String publicKey) async {
    final f = clockFails;
    return _op(f != null ? Future.error(f) : Future.value(const RepeaterClock(repeaterTime: 1, serverTime: 1, offset: 0)));
  }

  @override
  Future<MeshOp<RepeaterNeighbours>> repeaterNeighbours(String publicKey) async {
    final f = neighboursFails;
    return _op(f != null
        ? Future.error(f)
        : Future.value(const RepeaterNeighbours(total: 0, fetched: 0, neighbours: [])));
  }
}

RepeaterInfo listed({bool loggedIn = true, bool admin = false, int? permissions}) => RepeaterInfo(
    publicKey: rptKey, name: 'Hill', listed: true, loggedIn: loggedIn, isAdmin: admin, permissions: permissions);

/// A tall screen: every tile of the page is built.
void tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<RoleBackend> open(WidgetTester tester, RepeaterInfo? info, {Set<Cap> features = const {}}) async {
  tall(tester);
  final b = RoleBackend(info)..features = features;
  await pumpPage(tester, b, MemoryCliStore(), RepeaterPage(serverId: 's1', publicKey: rptKey, name: 'Hill'));
  return b;
}

ListTile tile(WidgetTester tester, String key) => tester.widget<ListTile>(find.byKey(Key(key)));

Finder inTile(String key, Finder f) => find.descendant(of: find.byKey(Key(key)), matching: f);

String sessionHint(WidgetTester tester) => tester.widget<InfoHint>(find.byKey(const Key('repeater-session-info'))).message;

/// The tool's button (status, telemetry, clock) by its label.
bool buttonOn(WidgetTester tester, String label) => tester
    .widget<FilledButton>(find.ancestor(of: find.text(label), matching: find.byWidgetPredicate((w) => w is FilledButton)))
    .onPressed != null;

const adminTools = [
  'repeater-settings',
  'repeater-console',
  'repeater-regions',
  'repeater-advert',
  'repeater-flood-advert',
];

Future<void> tapStatus(WidgetTester tester) async {
  final b = find.ancestor(
      of: find.text(l10n.repeaterRequestStatus),
      matching: find.byWidgetPredicate((w) => w is FilledButton));
  await tester.tap(b.first);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async => console.dir = await Directory.systemTemp.createTemp('roles'));

  testWidgets('admin: every tool, no role help in the bubble', (tester) async {
    await open(tester, listed(admin: true, permissions: 3));
    expect(inTile('repeater-session', find.text(l10n.roleAdminShort)), findsOneWidget);
    for (final k in [...adminTools, 'repeater-neighbours']) {
      expect(tile(tester, k).enabled, isTrue, reason: k);
    }
    expect(find.text(l10n.errAdminRequired), findsNothing);
    expect(sessionHint(tester), isNot(contains(l10n.repeaterRoleGuestHelp)));
    expect(buttonOn(tester, l10n.repeaterRequestStatus), isTrue);
  });

  testWidgets('guest: status, telemetry, clock and neighbours; the admin tools say why not', (tester) async {
    await open(tester, listed(permissions: 0));
    expect(inTile('repeater-session', find.text(l10n.roleGuestShort)), findsOneWidget);
    expect(sessionHint(tester), contains(l10n.repeaterLoggedIn(l10n.repeaterRoleGuest)));
    expect(sessionHint(tester), contains(l10n.repeaterRoleGuestHelp));
    for (final label in [l10n.repeaterRequestStatus, l10n.telemetryRequest, l10n.clockRead]) {
      expect(buttonOn(tester, label), isTrue, reason: label);
    }
    expect(tile(tester, 'repeater-neighbours').enabled, isTrue);
    for (final k in adminTools) {
      expect(tile(tester, k).enabled, isFalse, reason: k);
      expect(inTile(k, find.text(l10n.errAdminRequired)), findsOneWidget, reason: k);
      expect(find.byKey(Key('$k-info')), findsOneWidget, reason: k);
    }
    // The (i) of a disabled tool opens; the tool does not.
    final info = find.byKey(const Key('repeater-console-info'));
    await tester.scrollUntilVisible(info, 200);
    await tester.pumpAndSettle();
    await tester.tap(info);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.repeaterAdminToolHint), findsOneWidget);
    expect(find.byType(RepeaterNeighboursPage), findsNothing);
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
  });

  testWidgets('guest: the neighbours open without remove', (tester) async {
    await open(tester, listed(permissions: 0));
    final t = find.byKey(const Key('repeater-neighbours'));
    await tester.scrollUntilVisible(t, 200);
    await tester.pumpAndSettle();
    await tester.tap(t);
    await tester.pumpAndSettle();
    expect(find.byType(RepeaterNeighboursPage), findsOneWidget);
    // Export only: no remove all, no discover.
    expect(await menuItems(tester), [l10n.neighboursExport]);
  });

  testWidgets('read only: its own label and help, still no admin tools', (tester) async {
    await open(tester, listed(permissions: 1));
    expect(inTile('repeater-session', find.text(l10n.roleReadOnlyShort)), findsOneWidget);
    expect(sessionHint(tester), contains(l10n.repeaterRoleReadHelp));
    for (final k in adminTools) {
      expect(tile(tester, k).enabled, isFalse, reason: k);
    }
    expect(tile(tester, 'repeater-neighbours').enabled, isTrue);
  });

  testWidgets('an old firmware (no ACL byte) and no admin: a guest', (tester) async {
    await open(tester, listed());
    expect(inTile('repeater-session', find.text(l10n.roleGuestShort)), findsOneWidget);
    expect(tile(tester, 'repeater-console').enabled, isFalse);
  });

  testWidgets('not logged in: the login, and why each tool waits', (tester) async {
    await open(tester, listed(loggedIn: false));
    expect(inTile('repeater-session', find.text(l10n.roomNotLoggedIn)), findsOneWidget);
    expect(sessionHint(tester), contains(l10n.repeaterNotLoggedInHelp));
    expect(find.widgetWithText(FilledButton, l10n.login), findsOneWidget);
    expect(buttonOn(tester, l10n.repeaterRequestStatus), isFalse);
    expect(find.text(l10n.repeaterLoginFirst), findsWidgets);
    expect(tile(tester, 'repeater-neighbours').enabled, isFalse);
    expect(inTile('repeater-neighbours', find.text(l10n.repeaterLoginFirst)), findsOneWidget);
    for (final k in adminTools) {
      expect(tile(tester, k).enabled, isFalse, reason: k);
    }
  });

  testWidgets('a session not known (not in the list, old server): everything stays open', (tester) async {
    await open(tester, null);
    expect(inTile('repeater-session', find.text(l10n.repeaterSessionUnknownShort)), findsOneWidget);
    for (final k in [...adminTools, 'repeater-neighbours']) {
      expect(tile(tester, k).enabled, isTrue, reason: k);
    }
    expect(buttonOn(tester, l10n.repeaterRequestStatus), isTrue);
  });

  testWidgets('unlisted, session known from /repeaters/sessions: gated by it', (tester) async {
    await open(tester,
        RepeaterInfo(publicKey: rptKey, name: 'Hill', loggedIn: true, permissions: 0, sessionKnown: true));
    expect(inTile('repeater-session', find.text(l10n.roleGuestShort)), findsOneWidget);
    expect(tile(tester, 'repeater-console').enabled, isFalse);
  });

  testWidgets('no reply twice on a logged-in session: log in again', (tester) async {
    final b = await open(tester, listed(permissions: 0));
    b.statusFails = timeout;
    await tapStatus(tester);
    expect(find.text(l10n.opNoReply), findsOneWidget);
    expect(find.byKey(const Key('repeater-relogin')), findsNothing); // one lost reply is common
    await tapStatus(tester);
    expect(b.statusAsked, 2);
    expect(find.byKey(const Key('repeater-relogin-hint')), findsOneWidget);
    expect(find.text(l10n.repeaterNoReplyRelogin), findsOneWidget);
    await tester.tap(find.byKey(const Key('repeater-relogin')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget); // the login dialog
    expect(find.text(l10n.repeaterPasswordHint), findsOneWidget);
  });

  testWidgets('T28: after a failure every button keeps its name', (tester) async {
    final b = await open(tester, listed(admin: true, permissions: 3));
    b
      ..statusFails = timeout
      ..telemetryFails = timeout
      ..ownerFails = timeout
      ..clockFails = timeout;
    for (final label in [l10n.repeaterRequestStatus, l10n.telemetryRequest, l10n.rpOwnerRequest, l10n.clockRead]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(buttonOn(tester, label), isTrue, reason: label);
    }
    expect(find.text(l10n.opNoReply), findsNWidgets(4));
    expect(find.text(l10n.opTryAgain), findsNothing);
  });

  testWidgets('a refusal is not a lost session', (tester) async {
    final b = await open(tester, listed(permissions: 0));
    b.statusFails = const ActionFailed('admin_required');
    await tapStatus(tester);
    await tapStatus(tester);
    expect(find.byKey(const Key('repeater-relogin')), findsNothing);
  });

  testWidgets('the clock is anonymous on air: its timeouts do not ask for a login', (tester) async {
    final b = await open(tester, listed(permissions: 0));
    b.clockFails = timeout;
    for (var i = 0; i < 2; i++) {
      final btn = find.ancestor(
          of: find.text(l10n.clockRead),
          matching: find.byWidgetPredicate((w) => w is FilledButton));
      await tester.tap(btn.first);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining(l10n.opNoReply), findsOneWidget);
    expect(find.byKey(const Key('repeater-relogin')), findsNothing);
  });

  testWidgets('the neighbours page: no reply twice says the login may be gone', (tester) async {
    final b = RoleBackend(listed(permissions: 0))..neighboursFails = timeout;
    await pumpPage(tester, b, MemoryCliStore(),
        RepeaterNeighboursPage(serverId: 's1', publicKey: rptKey, name: 'Hill', isAdmin: false));
    expect(find.byKey(const Key('neighbours-relogin-hint')), findsNothing);
    await tester.tap(find.text(l10n.opTryAgain));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('neighbours-relogin-hint')), findsOneWidget);
  });

  group('owner and version', () {
    Future<void> ask(WidgetTester tester, [String? label]) async {
      final btn = find.ancestor(
          of: find.text(label ?? l10n.rpOwnerRequest), matching: find.byWidgetPredicate((w) => w is FilledButton));
      await tester.tap(btn.first);
      await tester.pumpAndSettle();
    }

    testWidgets('a server without owner_info: the anonymous request, even before a login; no version', (tester) async {
      final b = await open(tester, listed(loggedIn: false));
      expect(buttonOn(tester, l10n.rpOwnerRequest), isTrue);
      await ask(tester);
      expect(b.ownerAsked, [false]);
      expect(find.text('Marek'), findsOneWidget);
      expect(find.text(l10n.rpOwnerVersionNeedsServer), findsOneWidget);
    });

    testWidgets('anonymous, no reply: why (direct route, few answers), no login prompt', (tester) async {
      final b = await open(tester, listed(permissions: 0));
      b.ownerFails = timeout;
      await ask(tester);
      await ask(tester);
      expect(find.text(l10n.rpOwnerAnonNoReply), findsOneWidget);
      expect(find.byKey(const Key('repeater-relogin')), findsNothing);
    });

    testWidgets('a server with owner_info: a guest gets the version', (tester) async {
      final b = await open(tester, listed(permissions: 0), features: {Cap.repeaterOwnerInfo});
      await ask(tester);
      expect(b.ownerAsked, [true]);
      expect(find.text('v1.19.0'), findsOneWidget);
      expect(find.text(l10n.rpOwnerVersionNeedsServer), findsNothing);
    });

    testWidgets('a server with owner_info, not logged in: the anonymous request (no version)', (tester) async {
      final b = await open(tester, listed(loggedIn: false), features: {Cap.repeaterOwnerInfo});
      expect(buttonOn(tester, l10n.rpOwnerRequest), isTrue);
      await ask(tester);
      expect(b.ownerAsked, [false]);
      expect(find.text('Marek'), findsOneWidget);
      expect(find.text(l10n.rpOwnerVersionLogin), findsOneWidget);
    });
  });

  testWidgets('a long value wraps instead of overflowing (narrow phone)', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 300,
          child: InfoSectionRows(rows: [('Firmware', 'niedostępne: serwer jeszcze nie umie o nią zapytać', null)]),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('Firmware')).height, lessThan(30)); // the label stays on one line
  });

  testWidgets('a server without repeater.clock.anonymous: no clock before a login', (tester) async {
    await open(tester, listed(loggedIn: false));
    expect(buttonOn(tester, l10n.clockRead), isFalse);
  });

  testWidgets('clock anonymous on this server: open without a login', (tester) async {
    await open(tester, listed(loggedIn: false), features: {Cap.repeaterClockAnonymous});
    expect(buttonOn(tester, l10n.clockRead), isTrue);
    expect(buttonOn(tester, l10n.repeaterRequestStatus), isFalse);
  });

  testWidgets('owner info of a repeater too old for the version says so', (tester) async {
    final b = await open(tester, listed(permissions: 0), features: {Cap.repeaterOwnerInfo});
    b.tooOld = true;
    final btn = find.ancestor(of: find.text(l10n.rpOwnerRequest), matching: find.byWidgetPredicate((w) => w is FilledButton));
    await tester.tap(btn.first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.rpOwnerVersionTooOld), findsOneWidget);
  });

  group('T19 adverts', () {
    Future<void> tapTile(WidgetTester tester, String key) async {
      final t = find.byKey(Key(key));
      await tester.scrollUntilVisible(t, 200);
      await tester.pumpAndSettle();
      await tester.tap(t);
      await tester.pumpAndSettle();
    }

    testWidgets('admin: zero-hop advert at once, the outcome in a snack bar', (tester) async {
      final b = await open(tester, listed(admin: true, permissions: 3));
      await tapTile(tester, 'repeater-advert');
      expect(b.actions, [RepeaterAction.zerohopAdvert]);
      expect(find.text(l10n.rpAdvertSent), findsOneWidget);
    });

    testWidgets('admin: flood advert asks first', (tester) async {
      final b = await open(tester, listed(admin: true, permissions: 3));
      await tapTile(tester, 'repeater-flood-advert');
      expect(find.text(l10n.rsActFloodBody), findsOneWidget);
      await tester.tap(find.text(l10n.rsActSend));
      await tester.pumpAndSettle();
      expect(b.actions, [RepeaterAction.floodAdvert]);
      expect(find.text(l10n.rpFloodAdvertSent), findsOneWidget);
    });

    testWidgets('a refusal is said as the repeater said it', (tester) async {
      final b = await open(tester, listed(admin: true, permissions: 3));
      b.actionOutcome = const RepeaterOutcome(outcome: 'refused', message: 'Err');
      await tapTile(tester, 'repeater-advert');
      expect(find.text(l10n.repeaterOutcomeRefused('Err')), findsOneWidget);
    });

    testWidgets('guest: greyed out, nothing sent', (tester) async {
      final b = await open(tester, listed(permissions: 0));
      await tapTile(tester, 'repeater-advert');
      expect(b.actions, isEmpty);
    });
  });

  group('T19 regions below admin', () {
    Future<void> openRegions(WidgetTester tester) async {
      final t = find.byKey(const Key('repeater-regions'));
      await tester.scrollUntilVisible(t, 200);
      await tester.pumpAndSettle();
      await tester.tap(t);
      await tester.pumpAndSettle();
    }

    testWidgets('guest, server with the feature: the flat list of names', (tester) async {
      final b = await open(tester, listed(permissions: 0), features: {Cap.repeaterRegionsAnonymous});
      expect(tile(tester, 'repeater-regions').enabled, isTrue);
      expect(inTile('repeater-regions', find.text(l10n.rgAnonHint)), findsOneWidget);
      await openRegions(tester);
      expect(find.byType(RepeaterRegionNamesPage), findsOneWidget);
      expect(b.regionsAnonAsked, 1);
      expect(b.regionsTreeAsked, 0);
      expect(find.text(l10n.rgWildcard), findsOneWidget);
      expect(find.text('pl-kra'), findsOneWidget);
      expect(find.byKey(const Key('regions-anon-info')), findsOneWidget);
    });

    testWidgets('not logged in, with the feature: open too', (tester) async {
      final b = await open(tester, listed(loggedIn: false), features: {Cap.repeaterRegionsAnonymous});
      await openRegions(tester);
      expect(b.regionsAnonAsked, 1);
    });

    testWidgets('read only, no reply: why, no login prompt; an empty list says so', (tester) async {
      final b = await open(tester, listed(permissions: 1), features: {Cap.repeaterRegionsAnonymous});
      b.regionsAnonFails = timeout;
      await openRegions(tester);
      expect(find.text(l10n.rpOwnerAnonNoReply), findsOneWidget);
      b
        ..regionsAnonFails = null
        ..regionNames = const [];
      await tester.tap(find.text(l10n.opTryAgain));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('regions-anon-none')), findsOneWidget);
    });

    testWidgets('guest, server without the feature: greyed out as before', (tester) async {
      await open(tester, listed(permissions: 0));
      expect(tile(tester, 'repeater-regions').enabled, isFalse);
      expect(find.byKey(const Key('repeater-regions-info')), findsOneWidget);
    });

    testWidgets('admin with the feature: the tree to edit', (tester) async {
      final b = await open(tester, listed(admin: true, permissions: 3), features: {Cap.repeaterRegionsAnonymous});
      await openRegions(tester);
      expect(find.byType(RepeaterRegionsPage), findsOneWidget);
      expect(b.regionsTreeAsked, 1);
      expect(b.regionsAnonAsked, 0);
    });

    testWidgets('session not known, with the feature: the tree, as before', (tester) async {
      final b = await open(tester, null, features: {Cap.repeaterRegionsAnonymous});
      await openRegions(tester);
      expect(find.byType(RepeaterRegionsPage), findsOneWidget);
      expect(b.regionsAnonAsked, 0);
    });
  });
}
