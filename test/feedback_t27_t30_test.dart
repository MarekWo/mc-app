// T27-T30 (2026-12-22): a DM to a contact off the radio, the repeater
// screen's buttons, "Keep path", contact cleanup.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/contacts/cleanup_nightly_page.dart';
import 'package:mc_app/features/contacts/cleanup_page.dart';
import 'package:mc_app/features/contacts/contacts_page.dart';
import 'package:mc_app/features/contacts/paths_page.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/outbox.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend, app;
import 'outbox_test.dart' show FakeWrites;
import 'stage45_test.dart' as s45;
import 'support/fake_server.dart' show FakeSyncSource, httpError;

const bobKey = 'b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0';
final en = AppLocalizationsEn();

/// A failed DM to Bob.
class FailedDmBackend extends FakeBackend {
  FailedDmBackend(this.error, {this.onDevice = false, super.myRole, this.pushFails})
      : super(
          conversation: const ConversationSummary(
              id: 'd:$bobKey', kind: ConversationKind.direct, name: 'Bob', unreadCount: 0, attentionCount: 0, muted: false, favorite: false),
        );
  final String error;
  final bool onDevice;
  final Object? pushFails;
  final calls = <String>[];

  @override
  Stream<Contact?> watchContact(String publicKey) =>
      Stream.value(Contact(publicKey: bobKey, name: 'Bob', type: NodeType.chat, onDevice: onDevice));
  @override
  Stream<List<OutgoingMessage>> watchOutgoing(String conversationId) => Stream.value([
        OutgoingMessage(
            clientId: 'x', conversationId: conversationId, text: 'hi', createdAt: 0, state: OutgoingState.failed, error: error),
      ]);
  @override
  Future<void> pushToRadio(String publicKey) async {
    calls.add('push');
    final f = pushFails;
    if (f != null) throw f;
  }

  @override
  Future<void> retryOutgoing(String clientId) async => calls.add('retry $clientId');
}

/// Bob's path; [keep] as the server has it.
class KeepBackend extends FakeBackend {
  KeepBackend({super.myRole, this.keep = false});
  bool keep;
  final writes = <bool>[];
  final _changes = StreamController<void>.broadcast();
  Contact get _bob => Contact(
      publicKey: bobKey, name: 'Bob', type: NodeType.chat, onDevice: true, path: 'a1', hashSize: 1, noAutoFlood: keep);
  @override
  Stream<Contact?> watchContact(String publicKey) async* {
    yield _bob;
    yield* _changes.stream.map((_) => _bob);
  }

  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => const [];
  @override
  Future<void> setKeepPath(String publicKey, bool on) async {
    writes.add(on);
    keep = on;
    _changes.add(null);
  }
}

String cKey(int i) => i.toRadixString(16).padLeft(64, '0');

/// A server with contacts to clean up; nothing real is ever deleted.
class CleanupBackend extends FakeBackend {
  CleanupBackend({this.count = 3, super.myRole, this.features = const {Cap.contactsCleanup}, this.searchFails});
  final int count;
  final Set<Cap> features;
  final Object? searchFails;
  final searches = <(CleanupScope, Map<String, Object?>)>[];
  final deletes = <(CleanupScope, List<String>)>[];
  final progress = StreamController<OpProgress>.broadcast();
  Completer<CleanupResult> done = Completer();
  int cancels = 0;

  @override
  Future<Capabilities> loadCapabilities() async => Capabilities(features);
  @override
  Future<WebUiSupport> webUiSupport() async => const WebUiSupport(signOn: true, embed: true);
  @override
  Future<List<PendingContact>> pendingContacts() async => const [];

  final pushes = <List<String>>[];
  RadioDetails? details;
  @override
  Future<RadioDetails?> radioDetails() async => details;
  @override
  Future<MeshOp<CleanupResult>> pushContacts(List<String> publicKeys) async {
    pushes.add(publicKeys);
    return MeshOp(id: 'p', result: Future.value(CleanupResult(deleted: publicKeys.length)), cancellable: true, cancel: () async {});
  }

  CleanupNightly nightly = cleanupNightlyOf(const {
    'enabled': false, 'hour': 3, 'scope': 'cache', 'filters': {'types': [2]}, 'paused': true, 'timezone': 'Europe/Warsaw',
  });
  final nightlyWrites = <Map<String, Object?>>[];
  @override
  Future<CleanupNightly> cleanupNightly() async => nightly;
  @override
  Future<CleanupNightly> setCleanupNightly(
      {required bool enabled, required int hour, required CleanupScope scope, required CleanupFilters filters}) async {
    nightlyWrites.add({'enabled': enabled, 'hour': hour, 'scope': scope.name, 'filters': filters.toJson()});
    return nightly = CleanupNightly(enabled: enabled, hour: hour, scope: scope, filters: filters);
  }

  @override
  Future<CleanupPreview> previewCleanup(CleanupScope scope, CleanupFilters filters) async {
    searches.add((scope, filters.toJson()));
    final f = searchFails;
    if (f != null) throw f;
    return CleanupPreview(
      scope: scope,
      contacts: [
        for (var i = 1; i <= count; i++)
          CleanupContact(
              publicKey: cKey(i),
              name: 'Node $i',
              type: i == 1 ? NodeType.repeater : NodeType.chat,
              distanceKm: 312.4,
              lastSeen: 1700000000,
              reasons: const ['not_heard_days', 'same_name'],
              newerKey: 'abcdef0123',
              newerLastSeen: 1700000000),
      ],
      keptBack: 4,
      keptReasons: const {'protected': 3, 'my_repeater': 1, 'room': 0},
    );
  }

  @override
  Future<MeshOp<CleanupResult>> cleanupContacts(CleanupScope scope, List<String> publicKeys) async {
    deletes.add((scope, publicKeys));
    return MeshOp(id: 'op1', result: done.future, cancellable: true, progress: progress.stream, cancel: () async => cancels++);
  }
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

/// Answers POST /contacts/cleanup with an operation of the stage 4.5 script.
class CleanupManage extends s45.FakeManage {
  (String, List<String>)? asked;
  @override
  Future<v1.OperationWithResult> startCleanup(String scope, List<String> keys, String? radio) {
    asked = (scope, keys);
    return startOperation('contacts.cleanup', const {}, radio);
  }
}

void main() {
  group('T30: RemoteBackend', () {
    late CleanupManage m;
    late RemoteBackend b;
    setUp(() async {
      m = CleanupManage();
      b = RemoteBackend(
        serverId: 's1',
        dataDir: Directory.systemTemp,
        source: FakeSyncSource(),
        writes: FakeWrites(),
        manage: m,
        sink: _Sink(),
        lastRadio: 'aa11',
        openDb: (_, _, _) => DataDb.memory(),
      );
      await b.start();
    });
    tearDown(() => b.dispose());

    Map<String, dynamic> step(String id, String state) => {
          ...s45.opJson(id, 'contacts.cleanup', state),
          'progress': {'phase': 'delete', 'done': 5, 'total': 9, 'deleted': 4, 'failed': 1},
        };

    test('progress comes with the polls; a cancelled one ends with its counts', () async {
      m.script['contacts.cleanup'] = [(id) => step(id, 'running'), (id) => step(id, 'cancelled')];
      final op = await b.cleanupContacts(CleanupScope.cache, [cKey(1)]);
      final seen = op.progress.first;
      final r = await op.result;
      expect(m.asked!.$1, 'cache');
      expect(m.asked!.$2, [cKey(1)]);
      expect(((await seen).phase, (await seen).deleted), ('delete', 4));
      expect((r.cancelled, r.deleted, r.failed), (true, 4, 1));
    });

    test('an operation that failed (no backup): an error, not a result', () async {
      m.script['contacts.cleanup'] = [(id) => s45.opJson(id, 'contacts.cleanup', 'failed', errorType: 'OSError')];
      final op = await b.cleanupContacts(CleanupScope.device, [cKey(1)]);
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'OSError')));
    });
  });


  group('T30: contact cleanup', () {
    Future<CleanupBackend> open(WidgetTester t, CleanupBackend b, {String? scope}) async {
      t.view.physicalSize = const Size(1200, 3000);
      addTearDown(t.view.reset);
      await t.pumpWidget(app(const ContactCleanupPage(serverId: 's'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      if (scope != null) await t.tap(find.text(scope));
      return b;
    }

    Finder field(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

    Future<void> search(WidgetTester t) async {
      await t.enterText(field('cleanup-days'), '180');
      await t.pump();
      await t.tap(find.byKey(const Key('cleanup-search')));
      await t.pumpAndSettle();
    }

    FilledButton button(WidgetTester t, String key) => t.widget<FilledButton>(find.byKey(Key(key)));

    testWidgets('no filter, no search; the filters go out as the API names them', (t) async {
      final b = await open(t, CleanupBackend(), scope: en.cleanupScopeCache);
      expect(button(t, 'cleanup-search').onPressed, isNull);
      await t.enterText(field('cleanup-days'), '0');
      await t.pump();
      expect(button(t, 'cleanup-search').onPressed, isNull);
      await t.enterText(field('cleanup-km'), '12,5');
      await t.pump();
      // Far away and without a position exclude each other.
      expect(t.widget<SwitchListTile>(find.byKey(const Key('cleanup-no-position'))).onChanged, isNull);
      await t.tap(find.widgetWithText(FilterChip, en.typeRepeater));
      await t.tap(find.byKey(const Key('cleanup-same-name')));
      await search(t);
      expect(b.searches.single.$1, CleanupScope.cache);
      expect(b.searches.single.$2,
          {'types': [2], 'not_heard_days': 180, 'farther_than_km': 12.5, 'same_name': true});
    });

    testWidgets('preview: reasons, distance, what was kept and why', (t) async {
      await open(t, CleanupBackend());
      await search(t);
      expect(find.text('Node 1'), findsOneWidget);
      expect(find.textContaining('312 km'), findsNWidgets(3));
      expect(find.textContaining('${en.cleanupReasonSilent}, newer one: abcdef01'), findsNWidgets(3));
      expect(find.text(en.cleanupKept(4)), findsOneWidget);
      expect(find.text('protected: 3 · My Repeaters: 1'), findsOneWidget);
    });

    testWidgets('exactly the ticked ones are deleted, after the warning; progress, result', (t) async {
      final b = await open(t, CleanupBackend(), scope: en.cleanupScopeCache);
      await search(t);
      expect(find.text(en.cleanupSelected(3, 3)), findsOneWidget);
      await t.tap(find.text('Node 2'));
      await t.pump();
      await t.tap(find.byKey(const Key('cleanup-delete')));
      await t.pumpAndSettle();
      expect(find.text(en.cleanupConfirmTitle(2)), findsOneWidget);
      expect(find.textContaining(en.cleanupConfirmCache), findsOneWidget);
      expect(find.textContaining(en.cleanupConfirmRepeaters(1)), findsOneWidget);
      // Cancelled first: nothing happens.
      await t.tap(find.text(en.cancel));
      await t.pumpAndSettle();
      expect(b.deletes, isEmpty);
      await t.tap(find.byKey(const Key('cleanup-delete')));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, en.delete));
      await t.pump();
      await t.pump();
      expect(b.deletes.single.$1, CleanupScope.cache);
      expect(b.deletes.single.$2, [cKey(1), cKey(3)]);
      expect(find.text(en.cleanupBackup), findsOneWidget);
      b.progress.add(const OpProgress(phase: 'delete', done: 1, total: 2, deleted: 1, failed: 0));
      await t.pump();
      await t.pump();
      expect(find.text(en.cleanupProgress(1, 2)), findsOneWidget);
      b.done.complete(CleanupResult(
          deleted: 1, failed: 1, failures: [CleanupFailure(publicKey: cKey(3), name: 'Node 3', outcome: 'on_device')]));
      await t.pumpAndSettle();
      expect(find.text(en.cleanupDone(1)), findsOneWidget);
      expect(find.text(en.cleanupOutOnRadio), findsOneWidget);
      await t.tap(find.byKey(const Key('cleanup-close')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('cleanup-search')), findsOneWidget);
    });

    testWidgets('deleted from the radio: forgotten too, and the warning says so (B18)', (t) async {
      final b = await open(t, CleanupBackend());
      await search(t);
      await t.tap(find.byKey(const Key('cleanup-delete')));
      await t.pumpAndSettle();
      expect(find.textContaining(en.cleanupConfirmAll), findsOneWidget);
      expect(find.textContaining(en.cleanupConfirmRepeaters(1)), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, en.delete));
      await t.pump();
      await t.pump();
      expect(b.deletes.single.$1, CleanupScope.all);
    });

    testWidgets('moved from the radio to the memory (B18)', (t) async {
      final b = await open(t, CleanupBackend());
      await search(t);
      await t.tap(find.byKey(const Key('cleanup-move')));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, en.cleanupMove));
      await t.pump();
      await t.pump();
      expect(b.deletes.single.$1, CleanupScope.device);
      expect(find.text(en.cleanupBackup), findsOneWidget);
      b.done.complete(const CleanupResult(deleted: 3));
      await t.pumpAndSettle();
      expect(find.text(en.cleanupDoneCache(3)), findsOneWidget);
    });

    testWidgets('from the memory onto the radio, when there is room (B18)', (t) async {
      final b = await open(t, CleanupBackend(), scope: en.cleanupScopeCache);
      await search(t);
      final move = find.byKey(const Key('cleanup-move'));
      b.details = const RadioDetails(connected: true, contactsUsed: 98, contactsMax: 100);
      await t.tap(move);
      await t.pumpAndSettle();
      expect(find.text(en.cleanupNoRoom(2, 3)), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      b.details = const RadioDetails(connected: true, contactsUsed: 90, contactsMax: 100);
      await t.tap(move);
      await t.pumpAndSettle();
      expect(find.textContaining(en.cleanupFreePlaces(10)), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, en.cleanupPush));
      await t.pumpAndSettle();
      expect(b.pushes.single, [cKey(1), cKey(2), cKey(3)]);
      expect(b.deletes, isEmpty);
      expect(find.text(en.cleanupDonePush(3)), findsOneWidget);
    });

    testWidgets('both places: only to delete (B18)', (t) async {
      await open(t, CleanupBackend(), scope: en.cleanupScopeBoth);
      await search(t);
      expect(find.byKey(const Key('cleanup-move')), findsNothing);
      expect(find.byKey(const Key('cleanup-delete')), findsOneWidget);
    });

    testWidgets('off the radio only: no warning about hashes', (t) async {
      await open(t, CleanupBackend());
      await search(t);
      await t.tap(find.byKey(const Key('cleanup-move')));
      await t.pumpAndSettle();
      expect(find.textContaining(en.cleanupConfirmDevice), findsOneWidget);
      expect(find.textContaining('hash'), findsNothing);
    });

    testWidgets('cancel: asked once, what went stays gone', (t) async {
      final b = await open(t, CleanupBackend());
      await search(t);
      await t.tap(find.byKey(const Key('cleanup-delete')));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, en.delete));
      await t.pump();
      await t.pump();
      await t.tap(find.byKey(const Key('cleanup-cancel')));
      await t.pump();
      expect(t.widget<OutlinedButton>(find.byKey(const Key('cleanup-cancel'))).onPressed, isNull);
      expect(b.cancels, 1);
      b.done.complete(const CleanupResult(deleted: 2, cancelled: true));
      await t.pumpAndSettle();
      expect(find.text(en.cleanupCancelled(2)), findsOneWidget);
    });

    testWidgets('6000 contacts: only the rows on screen are built; none, all', (t) async {
      await open(t, CleanupBackend(count: 6000));
      await search(t);
      expect(find.byType(Checkbox).evaluate().length, lessThan(100));
      await t.tap(find.byKey(const Key('cleanup-none')));
      await t.pump();
      expect(find.text(en.cleanupSelected(0, 6000)), findsOneWidget);
      expect(button(t, 'cleanup-delete').onPressed, isNull);
      await t.tap(find.byKey(const Key('cleanup-all')));
      await t.pump();
      expect(find.text(en.cleanupDelete(6000)), findsOneWidget);
    });

    testWidgets('the radio has no position: said in words', (t) async {
      await open(t, CleanupBackend(searchFails: const ActionFailed('own_position_unknown')));
      await search(t);
      expect(find.text(en.cleanupNoOwnPosition), findsOneWidget);
    });

    testWidgets('back from the list returns to the filters, kept', (t) async {
      await open(t, CleanupBackend());
      await search(t);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(t.widget<TextField>(field('cleanup-days')).controller!.text, '180');
    });

    testWidgets('a narrow phone, Polish, larger text: nothing overflows', (t) async {
      t.view
        ..physicalSize = const Size(360, 700)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final b = CleanupBackend();
      await t.pumpWidget(ProviderScope(
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
        child: MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: McApp.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (c, child) =>
              MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)), child: child!),
          home: const ContactCleanupPage(serverId: 's'),
        ),
      ));
      await t.pumpAndSettle();
      expect(find.text('Oba'), findsOneWidget);
      await search(t);
      expect(find.text('Zaznaczone: 3 z 3'), findsOneWidget);
      await t.tap(find.byKey(const Key('cleanup-delete')));
      await t.pumpAndSettle();
      expect(find.text('Usunąć 3 kontakty?'), findsOneWidget);
    });

    testWidgets('nightly: paused by the upgrade; on only with an age, after a confirmation', (t) async {
      final b = CleanupBackend(features: const {Cap.contactsCleanup, Cap.cleanupNightly});
      await open(t, b);
      await t.tap(find.byKey(const Key('cleanup-nightly')));
      await t.pumpAndSettle();
      expect(find.byType(CleanupNightlyPage), findsOneWidget);
      expect(find.byKey(const Key('nightly-paused')), findsOneWidget);
      expect(find.text('Europe/Warsaw'), findsOneWidget);
      await t.tap(find.descendant(of: find.byKey(const Key('nightly-on')), matching: find.byType(Switch)));
      await t.pump();
      expect(find.text(en.cleanupNightlyNeedsDays), findsOneWidget);
      expect(button(t, 'nightly-save').onPressed, isNull);
      await t.enterText(field('cleanup-days'), '365');
      await t.pump();
      await t.tap(find.byKey(const Key('nightly-save')));
      await t.pumpAndSettle();
      expect(b.nightlyWrites, isEmpty);
      expect(find.textContaining(en.cleanupNightlyConfirmBody('03:00')), findsOneWidget);
      await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(en.save)));
      await t.pumpAndSettle();
      expect(b.nightlyWrites, [
        {'enabled': true, 'hour': 3, 'scope': 'cache', 'filters': {'types': [2], 'not_heard_days': 365}},
      ]);
      expect(find.byKey(const Key('nightly-paused')), findsNothing);
      expect(b.searches, isEmpty);
    });

    testWidgets('the Contacts menu opens it where the server has it, else offers the web page', (t) async {
      for (final (b, native) in [
        (CleanupBackend(), true),
        (CleanupBackend(features: const {}), false),
      ]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(app(const ContactsPage(serverId: 's'),
            overrides: [backendProvider.overrideWith((ref, id) async => b)]));
        await t.pumpAndSettle();
        await t.tap(find.byWidgetPredicate((w) => w is PopupMenuButton<String>));
        await t.pumpAndSettle();
        expect(find.text(en.webContactCleanup), findsOneWidget);
        if (native) {
          await t.tap(find.text(en.webContactCleanup));
          await t.pumpAndSettle();
          expect(find.byType(ContactCleanupPage), findsOneWidget);
        }
      }
    });

    test('a reason of a newer server: a neutral text', () {
      expect(cleanupOutcomeText(en, 'something_new'), en.cleanupKeptOther);
      expect(cleanupOutcomeText(en, 'protected'), en.cleanupKeptProtected);
      expect(cleanupOutcomeText(en, 'favourite'), en.cleanupKeptFavourite);
      expect(cleanupOutcomeText(en, 'own_paths'), en.cleanupKeptOwnPaths);
    });

    test('the answers of the contract', () {
      final p = cleanupPreviewOf(CleanupScope.cache, {
        'scope': 'cache',
        'contacts': [
          {
            'public_key': cKey(1), 'name': 'A', 'type': 2, 'on_device': false, 'ignored': false,
            'first_seen': 1, 'last_seen': null, 'distance_km': 312, 'reasons': ['same_name'],
            'newer': {'public_key': cKey(2), 'last_seen': 9},
          },
        ],
        'total': 1,
        'kept_back': {'total': 12, 'reasons': {'protected': 3, 'blocked': 0}},
      });
      final c = p.contacts.single;
      expect((c.type, c.distanceKm, c.lastSeen, c.newerKey, c.newerLastSeen), (NodeType.repeater, 312.0, null, cKey(2), 9));
      expect((p.keptBack, p.keptReasons['protected']), (12, 3));
      final r = cleanupResultOf({
        'deleted': 860, 'failed': 1, 'outcomes': {'deleted': 860}, 'backup': 'x.db',
        'failures': [{'public_key': cKey(1), 'name': 'A', 'outcome': 'on_device'}],
      });
      expect((r.deleted, r.failed, r.backup, r.failures.single.outcome, r.cancelled), (860, 1, 'x.db', 'on_device', false));
    });
  });


  group('T29: "Keep path" in the Paths screen', () {
    Future<void> open(WidgetTester t, KeepBackend b) async {
      await t.pumpWidget(app(const PathsPage(serverId: 's', publicKey: bobKey),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
    }

    testWidgets('an owner switches it on and off', (t) async {
      final b = KeepBackend();
      await open(t, b);
      bool on() => t.widget<SwitchListTile>(find.byKey(const Key('keep-path'))).value;
      expect(on(), isFalse);
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(on(), isTrue);
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(b.writes, [true, false]);
    });

    testWidgets('a viewer sees only the lock', (t) async {
      await open(t, KeepBackend(myRole: DeviceRole.viewer, keep: true));
      expect(find.byKey(const Key('keep-path')), findsNothing);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });
  });


  group('T27: a DM to a contact that is not on the radio', () {
    Future<FailedDmBackend> open(WidgetTester t, FailedDmBackend b) async {
      await t.pumpWidget(app(const MessagesPage(serverId: 's', conversationId: 'd:$bobKey'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      return b;
    }

    for (final code in ['not_on_device', 'not_found']) {
      testWidgets('$code: says so; put on the radio, then sent again', (t) async {
        final b = await open(t, FailedDmBackend(code));
        expect(find.textContaining(en.outNotOnRadio), findsOneWidget);
        expect(find.textContaining(code), findsNothing);
        await t.tap(find.text('hi'));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('outgoing-push')));
        await t.pumpAndSettle();
        expect(b.calls, ['push', 'retry x']);
      });
    }

    testWidgets('no room on the radio: nothing is sent again', (t) async {
      final b = await open(t, FailedDmBackend('not_on_device', pushFails: const ActionFailed('contacts_full')));
      await t.tap(find.text('hi'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('outgoing-push')));
      await t.pumpAndSettle();
      expect(b.calls, ['push']);
      expect(find.text(en.errContactsFull), findsOneWidget);
    });

    testWidgets('on the radio again, or a viewer: only "Send again"', (t) async {
      for (final b in [
        FailedDmBackend('not_on_device', onDevice: true),
        FailedDmBackend('not_on_device', myRole: DeviceRole.viewer),
      ]) {
        await t.pumpWidget(const SizedBox());
        await open(t, b);
        await t.tap(find.text('hi'));
        await t.pumpAndSettle();
        expect(find.byKey(const Key('outgoing-push')), findsNothing);
        expect(find.text(en.sendAgain), findsOneWidget);
      }
    });

    test('the other codes in words', () {
      String reason(String conv, String? code) => outgoingReason(
          en,
          OutgoingMessage(clientId: 'x', conversationId: conv, text: '', createdAt: 0, state: OutgoingState.failed, error: code),
          null);
      expect(reason('c:1', 'not_found'), en.outChannelUnknown);
      expect(reason('d:$bobKey', 'not_found'), en.outContactUnknown);
      expect(reason('d:$bobKey', 'recipient_unknown'), en.outNotOnRadio);
      expect(reason('c:1', 'radio_timeout'), en.outRadioTimeout);
      expect(reason('c:1', 'odd_code'), 'odd_code');
    });

    test('409 not_on_device: surely not sent', () {
      expect(classifySendError(httpError(409, {'error': {'code': 'not_on_device', 'message': 'x'}})), SendVerdict.failed);
    });
  });
}
