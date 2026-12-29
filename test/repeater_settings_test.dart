// WebView migration part 3 (testing week T13): the native repeater settings.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/radio/repeater_console.dart';
import 'package:mc_app/features/radio/repeater_settings.dart';
import 'package:mc_app/features/radio/repeater_settings_page.dart';
import 'package:mc_app/features/radio/repeaters_page.dart';
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'outbox_test.dart' show FakeWrites;
import 'repeater_console_test.dart' show CliBackend, MemoryCliStore, rptKey;
import 'stage45_test.dart' show FakeManage, opJson;
import 'support/fake_server.dart';

final l10n = AppLocalizationsEn();

/// What the node holds, as `get <field>` answers it.
const nodeValues = {
  'name': 'Hill',
  'lat': '50.061000',
  'lon': '19.937000',
  'owner.info': 'Marek|mesh@example.org',
  'guest.password': 'guest1',
  'radio': '869.525,250.00,11,5',
  'tx': '22',
  'radio.rxgain': '869.525,250.00,11,5', // the old fall-through: not this field's
  'advert.interval': '120',
  'flood.advert.interval': '12',
  'flood.max': '64',
  'flood.max.unscoped': '64',
  'flood.max.advert': '8',
  'repeat': 'on',
  'allow.read.only': 'off',
  'multi.acks': '0',
  'loop.detect': 'moderate',
  'dutycycle': '70.0%',
  'path.hash.mode': '1',
  'rxdelay': '0',
  'txdelay': '0.5',
  'direct.txdelay': '0.2',
  'int.thresh': '0',
  'agc.reset.interval': '0',
};

class SetBackend extends CliBackend {
  SetBackend({this.admin = true});
  final bool admin;

  final reads = <List<String>>[];
  final writes = <Map<String, String>>[];
  final actions = <(RepeaterAction, String?)>[];

  /// Fields that get no answer.
  final silent = <String>{};

  /// The status of a written field; default applied.
  String Function(String field) writeStatus = (_) => 'applied';
  RepeaterOutcome outcome = const RepeaterOutcome(outcome: 'applied', message: 'OK');

  /// A read that waits for the test, with the steps it reports.
  Completer<Map<String, RepeaterSettingRead>>? hold;
  final steps = StreamController<OpProgress>.broadcast();
  int cancels = 0;

  @override
  Future<List<RepeaterInfo>> repeaters() async =>
      [RepeaterInfo(publicKey: rptKey, name: 'Hill', listed: true, loggedIn: true, isAdmin: admin)];

  MeshOp<T> _op<T>(Future<T> f) => MeshOp(id: 'op', result: f, cancellable: true, cancel: () async {});

  @override
  Future<MeshOp<Map<String, RepeaterSettingRead>>> readRepeaterSettings(String publicKey, List<String> fields) async {
    reads.add(fields);
    final h = hold;
    if (h != null) {
      return MeshOp(
          id: 'held', result: h.future, cancellable: true, cancel: () async => cancels++, progress: steps.stream);
    }
    return _op(Future.value({
      for (final f in fields)
        f: silent.contains(f)
            ? const RepeaterSettingRead(status: 'failed', error: 'radio_timeout')
            : f == 'cad'
                ? const RepeaterSettingRead(status: 'unsupported')
                : RepeaterSettingRead(status: 'value', value: nodeValues[f]),
    }));
  }

  @override
  Future<MeshOp<RepeaterSettingsWritten>> writeRepeaterSettings(String publicKey, Map<String, String> values) async {
    writes.add(values);
    return _op(Future.value(RepeaterSettingsWritten(
      fields: {
        for (final f in values.keys)
          f: RepeaterSettingWritten(
              status: writeStatus(f), error: writeStatus(f) == 'failed' ? 'refused' : null, message: 'Error: range'),
      },
      savedPassword: values.containsKey('password') ? 'updated' : null,
    )));
  }

  @override
  Future<MeshOp<RepeaterOutcome>> repeaterAction(String publicKey, RepeaterAction action, {String? confirmName}) async {
    actions.add((action, confirmName));
    return _op(Future.value(outcome));
  }
}

class MemorySettingsStore implements SettingsMemoryStore {
  final data = <String, Map<String, Object?>>{};
  @override
  Future<Map<String, SettingState>> load(String serverId, String publicKey) async =>
      settingsFromJson(data['$serverId|$publicKey']);
  @override
  Future<void> save(String serverId, String publicKey, Map<String, SettingState> fields) async =>
      data['$serverId|$publicKey'] = settingsToJson(fields);
}

late Directory dir;

Future<ProviderContainer> pump(WidgetTester tester, MeshBackend b, Widget home, {SettingsMemoryStore? store}) async {
  final container = ProviderContainer(overrides: [
    appDirProvider.overrideWith((ref) async => dir),
    secretStoreProvider.overrideWithValue(MemorySecretStore()),
    wrapperOffersProvider.overrideWith((ref) async => const <WrapperServer>[]),
    backendProvider.overrideWith((ref, id) async => b),
    cliMemoryStoreProvider.overrideWithValue(MemoryCliStore()),
    settingsMemoryStoreProvider.overrideWithValue(store ?? MemorySettingsStore()),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: McApp.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  ));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await tester.pumpAndSettle();
  return container;
}

Widget page() => RepeaterSettingsPage(serverId: 's1', publicKey: rptKey, name: 'Hill');

/// Brings [f] on screen, above or below.
Future<void> show(WidgetTester tester, Finder f, {bool running = false}) async {
  if (f.evaluate().isEmpty) {
    running ? await toTopRunning(tester) : await toTop(tester);
    if (f.evaluate().isEmpty) await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(f);
  if (running) {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  } else {
    await tester.pumpAndSettle();
  }
}

Future<void> toTop(WidgetTester tester) async {
  await tester.drag(find.byType(ListView), const Offset(0, 5000));
  await tester.pumpAndSettle();
}

/// [toTop] while something animates for good (a progress bar).
Future<void> toTopRunning(WidgetTester tester) async {
  await tester.drag(find.byType(ListView), const Offset(0, 5000));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await show(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> readAll(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('settings-read-all')));
  await tester.pumpAndSettle();
}

/// Opens a field's editor, types [text] (the second password field too).
Future<void> editField(WidgetTester tester, String key, String text) async {
  await tapKey(tester, 'setting-$key');
  await tester.enterText(find.byKey(const Key('setting-editor')), text);
  if (key == 'password') await tester.enterText(find.byKey(const Key('setting-editor-again')), text);
  await tester.pumpAndSettle();
}

bool okEnabled(WidgetTester tester, String key) => tester.widget<FilledButton>(find.byKey(Key(key))).onPressed != null;

Finder inRow(String key, Finder f) => find.descendant(of: find.byKey(Key('setting-$key')), matching: f);

void main() {
  setUpAll(() async => dir = await Directory.systemTemp.createTemp('rs'));

  testWidgets('the repeater page opens the native settings, the web tile is gone', (tester) async {
    final b = SetBackend();
    await pump(tester, b, RepeaterPage(serverId: 's1', publicKey: rptKey, name: 'Hill'));
    final tile = find.byKey(const Key('repeater-settings'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(RepeaterSettingsPage), findsOneWidget);
    expect(b.reads, isEmpty); // nothing read on opening
  });

  testWidgets('nothing is read on opening; remembered values say they are old', (tester) async {
    final store = MemorySettingsStore()
      ..data['s1|$rptKey'] = {
        'tx': {'v': '20', 't': DateTime(2026, 12, 1, 10).millisecondsSinceEpoch},
        'guest.password': {'v': 'leak', 't': 1}, // never kept, never taken
      };
    final b = SetBackend();
    await pump(tester, b, page(), store: store);
    expect(b.reads, isEmpty);
    expect(inRow('name', find.text(l10n.rsNotRead)), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-tx')));
    expect(inRow('tx', find.text('20')), findsOneWidget);
    expect(inRow('tx', find.textContaining('From an earlier read')), findsOneWidget);
    expect(find.text('leak'), findsNothing);
  });

  testWidgets('read all: every field but the admin password, values as the node writes them', (tester) async {
    final store = MemorySettingsStore();
    final b = SetBackend();
    await pump(tester, b, page(), store: store);
    await readAll(tester);
    expect(b.reads.single, isNot(contains('password')));
    expect(b.reads.single.length, settingSpecs.length - 1);
    expect(inRow('name', find.text('Hill')), findsOneWidget);
    expect(inRow('owner.info', find.text('Marek\nmesh@example.org')), findsOneWidget);
    // The guest password is masked until shown.
    expect(find.text('guest1'), findsNothing);
    await show(tester, find.byKey(const Key('setting-radio')));
    expect(inRow('radio', find.text('869.525 MHz · 250.00 kHz · SF 11 · CR 5')), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-radio.rxgain')));
    // An on/off field that answers the radio's parameters does not have it.
    expect(inRow('radio.rxgain', find.text(l10n.rsUnsupported)), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-dutycycle')));
    expect(inRow('dutycycle', find.text('70.0 %')), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-cad')));
    expect(inRow('cad', find.text(l10n.rsUnsupported)), findsOneWidget);
    // Kept on the phone without the guest password.
    final kept = store.data['s1|$rptKey']!;
    expect(kept['tx'], containsPair('v', '22'));
    expect(kept.containsKey('guest.password'), isFalse);
    expect(kept['cad'], containsPair('u', 1));
  });

  testWidgets('fields that got no answer: marked, and read again in one tap', (tester) async {
    final b = SetBackend()..silent.addAll(['tx', 'flood.max']);
    await pump(tester, b, page());
    await readAll(tester);
    expect(find.text(l10n.rsReadFailedSome(2)), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-tx')));
    expect(inRow('tx', find.text(l10n.rsNotRead)), findsOneWidget);
    expect(inRow('tx', find.text(l10n.rsReadNoReply)), findsOneWidget);
    b.silent.clear();
    await toTop(tester);
    await tester.tap(find.byKey(const Key('settings-read-failed')));
    await tester.pumpAndSettle();
    expect(b.reads.last, ['tx', 'flood.max']);
    expect(find.text(l10n.rsReadFailedSome(2)), findsNothing);
  });

  testWidgets('a group reads its own fields; one field alone', (tester) async {
    final b = SetBackend();
    await pump(tester, b, page());
    await tapKey(tester, 'read-group-radio');
    expect(b.reads.last, ['radio', 'tx', 'radio.rxgain']);
    await tapKey(tester, 'read-name');
    expect(b.reads.last, ['name']);
  });

  testWidgets('only known values are editable; a number out of range is refused', (tester) async {
    final b = SetBackend();
    await pump(tester, b, page());
    // Not read: tapping does nothing.
    await tapKey(tester, 'setting-tx');
    expect(find.byKey(const Key('setting-editor')), findsNothing);
    await readAll(tester);
    // Outside the web pane's range: a warning, the node decides.
    await editField(tester, 'tx', '31');
    expect(find.text(l10n.rsWarnUnusual(l10n.rsErrRange('0', '30'))), findsOneWidget);
    expect(okEnabled(tester, 'setting-editor-ok'), isTrue);
    await tester.enterText(find.byKey(const Key('setting-editor')), '20.5');
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsWarnUnusual(l10n.rsErrInteger)), findsOneWidget);
    // No number at all: refused.
    await tester.enterText(find.byKey(const Key('setting-editor')), '2x');
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsErrNumber), findsOneWidget);
    expect(okEnabled(tester, 'setting-editor-ok'), isFalse);
    await tester.enterText(find.byKey(const Key('setting-editor')), '20');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    expect(inRow('tx', find.text('22 → 20')), findsOneWidget);
    expect(find.text(l10n.rsApply(1)), findsOneWidget);
    // Undo drops it.
    await tester.tap(find.byKey(const Key('undo-tx')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-apply')), findsNothing);
  });

  testWidgets('write: only the changed fields, asked first, the outcome per field', (tester) async {
    final b = SetBackend()..writeStatus = (f) => f == 'flood.max' ? 'failed' : 'applied';
    await pump(tester, b, page());
    await readAll(tester);
    await editField(tester, 'tx', '20');
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    await editField(tester, 'flood.max', '32');
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switch-allow.read.only')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-apply')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsApplyTitle(3)), findsOneWidget);
    // Cancelled: nothing sent.
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(b.writes, isEmpty);
    await tester.tap(find.byKey(const Key('settings-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply-confirm')));
    await tester.pumpAndSettle();
    expect(b.writes.single, {'tx': '20', 'allow.read.only': 'on', 'flood.max': '32'});
    // The saved-password note and the outcomes are not shown on the next visit.
    await show(tester, find.byKey(const Key('setting-tx')));
    expect(inRow('tx', find.text('20')), findsOneWidget);
    expect(inRow('tx', find.text(l10n.rsWritten)), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-flood.max')));
    // The refused one keeps its change for another try.
    expect(inRow('flood.max', find.text('64 → 32')), findsOneWidget);
    expect(inRow('flood.max', find.text(l10n.rsWriteRefused('Error: range'))), findsOneWidget);
    expect(find.text(l10n.rsApply(1)), findsOneWidget);
  });

  testWidgets('a decimal comma is a point', (tester) async {
    final b = SetBackend();
    await pump(tester, b, page());
    await readAll(tester);
    await editField(tester, 'txdelay', '0,75');
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    expect(inRow('txdelay', find.text('0.5 → 0.75')), findsOneWidget);
  });

  testWidgets('a read that runs: steps, cancel, still running when the page is opened again', (tester) async {
    final b = SetBackend()..hold = Completer();
    Future<void> frames() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await pump(
        tester,
        b,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page())),
              child: const Text('open'),
            ),
          ),
        ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await show(tester, find.byKey(const Key('read-group-radio')));
    await tester.tap(find.byKey(const Key('read-group-radio')));
    await frames();
    await toTopRunning(tester);
    expect(find.textContaining(l10n.rsReading(3)), findsOneWidget);
    Finder spinner(String key) => inRow(key, find.byType(CircularProgressIndicator));
    await show(tester, find.byKey(const Key('setting-radio')), running: true);
    expect(spinner('radio'), findsOneWidget);
    expect(spinner('tx'), findsOneWidget);
    b.steps.add(const OpProgress(field: 'radio', status: 'value', done: 1, total: 3));
    await frames();
    expect(spinner('radio'), findsNothing);
    expect(spinner('tx'), findsOneWidget);
    await toTopRunning(tester);
    expect(find.textContaining(l10n.rsReadingStep(1, 3, l10n.rsRadio)), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-cancel')));
    await frames();
    expect(b.cancels, 1);
    // Away and back: still running.
    await tester.pageBack();
    await frames();
    await frames();
    expect(find.byType(RepeaterSettingsPage), findsNothing);
    await tester.tap(find.text('open'));
    await frames();
    expect(find.byKey(const Key('settings-busy')), findsOneWidget);
    // The server stops before the next field: the rest come back cancelled.
    b.hold!.complete({
      'radio': RepeaterSettingRead(status: 'value', value: nodeValues['radio']),
      'tx': const RepeaterSettingRead(status: 'failed', error: 'cancelled'),
      'radio.rxgain': const RepeaterSettingRead(status: 'failed', error: 'cancelled'),
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-busy')), findsNothing);
    expect(find.text(l10n.rsReadFailedSome(2)), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-tx')));
    expect(inRow('tx', find.text(l10n.rsReadCancelled)), findsOneWidget);
    await show(tester, find.byKey(const Key('setting-radio')));
    expect(inRow('radio', find.text('869.525 MHz · 250.00 kHz · SF 11 · CR 5')), findsOneWidget);
    b.hold = null;
    await toTop(tester);
    await tester.tap(find.byKey(const Key('settings-read-failed')));
    await tester.pumpAndSettle();
    expect(b.reads.last, ['tx', 'radio.rxgain']);
  });

  testWidgets('reading a field answers a write that failed', (tester) async {
    final b = SetBackend()..writeStatus = (_) => 'failed';
    final c = await pump(tester, b, page());
    final n = c.read(repeaterSettingsProvider(('s1', rptKey)).notifier);
    RepeaterSettingWritten? written() => c.read(repeaterSettingsProvider(('s1', rptKey))).field('tx').written;
    await n.write({'tx': '5'});
    expect(written()!.done, isFalse);
    await n.read(['tx']);
    expect(written(), isNull);
    b.writeStatus = (_) => 'applied';
    await n.write({'tx': '5'});
    await n.read(['tx']);
    expect(written()!.done, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('outcomes of a write are not shown again on the next visit', (tester) async {
    final b = SetBackend();
    final c = await pump(tester, b, page());
    await editField(tester, 'password', 'secret1');
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply-understood')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply-confirm')));
    await tester.pumpAndSettle();
    await toTop(tester);
    expect(find.text(l10n.rsSavedPasswordUpdated), findsOneWidget);
    c.read(repeaterSettingsProvider(('s1', rptKey)).notifier).forgetOutcomes();
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsSavedPasswordUpdated), findsNothing);
    expect(find.text(l10n.rsWritten), findsNothing);
  });

  testWidgets('the radio: the repeater name must be typed', (tester) async {
    final b = SetBackend();
    await pump(tester, b, page());
    await readAll(tester);
    await tapKey(tester, 'setting-radio');
    await tester.enterText(find.byKey(const Key('radio-part-2')), '13');
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsErrRadio), findsOneWidget);
    expect(okEnabled(tester, 'setting-editor-ok'), isFalse);
    await tester.enterText(find.byKey(const Key('radio-part-2')), '10');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-apply')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsApplyRadioWarning), findsOneWidget);
    expect(okEnabled(tester, 'apply-confirm'), isFalse);
    await tester.enterText(find.byKey(const Key('apply-confirm-name')), 'Hil');
    await tester.pumpAndSettle();
    expect(okEnabled(tester, 'apply-confirm'), isFalse);
    await tester.enterText(find.byKey(const Key('apply-confirm-name')), 'hill ');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply-confirm')));
    await tester.pumpAndSettle();
    expect(b.writes.single, {'radio': '869.525,250.00,10,5'});
  });

  testWidgets('the admin password: typed twice, masked, an explicit yes, the saved one follows', (tester) async {
    final b = SetBackend();
    await pump(tester, b, page());
    // Write-only: editable without a read.
    await editField(tester, 'password', 'n3w pass');
    // Typed differently the second time: refused.
    await tester.enterText(find.byKey(const Key('setting-editor-again')), 'n3w pas');
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsErrMismatch), findsOneWidget);
    expect(okEnabled(tester, 'setting-editor-ok'), isFalse);
    // Too long: refused.
    await tester.enterText(find.byKey(const Key('setting-editor')), 'x' * 16);
    await tester.enterText(find.byKey(const Key('setting-editor-again')), 'x' * 16);
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsErrLong(15)), findsOneWidget);
    await tester.enterText(find.byKey(const Key('setting-editor')), 'n3w pass');
    await tester.enterText(find.byKey(const Key('setting-editor-again')), 'n3w pass');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    expect(find.text('n3w pass'), findsNothing);
    await tester.tap(find.byKey(const Key('settings-apply')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsApplyPasswordWarning), findsOneWidget);
    expect(find.textContaining('n3w pass'), findsNothing);
    expect(okEnabled(tester, 'apply-confirm'), isFalse);
    await tester.tap(find.byKey(const Key('apply-understood')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply-confirm')));
    await tester.pumpAndSettle();
    expect(b.writes.single, {'password': 'n3w pass'});
    await toTop(tester);
    expect(find.text(l10n.rsSavedPasswordUpdated), findsOneWidget);
    expect(find.text('n3w pass'), findsNothing);
  });

  testWidgets('a change that needs a reboot offers it; reboot asks first', (tester) async {
    final b = SetBackend()
      ..writeStatus = ((_) => 'reboot_required')
      ..outcome = const RepeaterOutcome(outcome: 'sent');
    await pump(tester, b, page());
    await readAll(tester);
    await editField(tester, 'flood.max.advert', '6');
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apply-confirm')));
    await tester.pumpAndSettle();
    await toTop(tester);
    expect(find.text(l10n.rsRebootNeeded), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byKey(const Key('settings-reboot-banner')), matching: find.text(l10n.rsActRebootButton)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsRebootTitle('Hill')), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.rsActRebootButton)));
    await tester.pumpAndSettle();
    expect(b.actions.single, (RepeaterAction.reboot, null));
    expect(find.text(l10n.rsRebootSent), findsOneWidget);
    expect(find.text(l10n.rsRebootNeeded), findsNothing);
  });

  testWidgets('power off: only with the name typed, sent as confirm_name', (tester) async {
    final b = SetBackend()..outcome = const RepeaterOutcome(outcome: 'sent');
    await pump(tester, b, page());
    await tester.tap(find.byKey(const Key('settings-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.rsActPoweroff));
    await tester.pumpAndSettle();
    expect(okEnabled(tester, 'confirm-name-ok'), isFalse);
    await tester.enterText(find.byKey(const Key('confirm-name')), 'HILL');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-name-ok')));
    await tester.pumpAndSettle();
    expect(b.actions.single, (RepeaterAction.poweroff, 'Hill'));
    expect(find.text(l10n.rsPoweroffSent), findsOneWidget);
  });

  testWidgets('power off: a name without letters and digits gets a button (B11)', (tester) async {
    final b = SetBackend()..outcome = const RepeaterOutcome(outcome: 'sent');
    await pump(tester, b, RepeaterSettingsPage(serverId: 's1', publicKey: rptKey, name: '☀️'));
    await tester.tap(find.byKey(const Key('settings-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.rsActPoweroff));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('confirm-name')), findsNothing);
    expect(b.actions, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, l10n.rsActPoweroffButton));
    await tester.pumpAndSettle();
    expect(b.actions.single, (RepeaterAction.poweroff, '☀️'));
  });

  testWidgets('a zero-hop advert goes at once, a flood one is asked first', (tester) async {
    final b = SetBackend();
    await pump(tester, b, page());
    await tester.tap(find.byKey(const Key('settings-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.rsActZerohop));
    await tester.pumpAndSettle();
    expect(b.actions.single, (RepeaterAction.zerohopAdvert, null));
    await tester.tap(find.byKey(const Key('settings-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.rsActFlood));
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsActFloodBody), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(b.actions.length, 1);
  });

  testWidgets('a guest session: nothing to read or change', (tester) async {
    final b = SetBackend(admin: false);
    await pump(tester, b, page());
    expect(find.text(l10n.rsAdminOnly), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const Key('settings-read-all'))).onPressed, isNull);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    final b = SetBackend();
    await pump(
        tester,
        b,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page())),
              child: const Text('open'),
            ),
          ),
        ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await readAll(tester);
    await editField(tester, 'tx', '20');
    await tester.tap(find.byKey(const Key('setting-editor-ok')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(l10n.rsLeaveTitle), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text(l10n.discard)));
    await tester.pumpAndSettle();
    expect(find.byType(RepeaterSettingsPage), findsNothing);
    expect(b.writes, isEmpty);
  });

  group('values and checks', () {
    SettingSpec s(String k) => settingSpecs[k]!;

    test('as the node writes them', () {
      expect(settingFromWire(s('dutycycle'), '70.0%'), '70.0');
      expect(settingFromWire(s('repeat'), ' ON '), 'on');
      expect(settingFromWire(s('radio.rxgain'), '869.5,250,11,5'), isNull);
      expect(settingFromWire(s('multi.acks'), '1'), '1');
      expect(settingFromWire(s('radio'), '869.525, 250.00 ,11,5'), '869.525,250.00,11,5');
      expect(settingFromWire(s('owner.info'), ' a | b ||'), 'a|b');
      expect(multilineToWire(' line 1 \n\nline 3\n\n'), 'line 1||line 3');
    });

    test('what the server refuses', () {
      expect(settingError(s('name'), ''), 'empty');
      expect(settingError(s('name'), 'ą' * 16), 'long'); // 32 bytes
      expect(settingError(s('name'), 'ą' * 15), isNull);
      expect(settingError(s('owner.info'), ''), isNull);
      expect(settingError(s('guest.password'), ' abc'), 'blank');
      expect(settingError(s('guest.password'), 'a' * 16), 'long');
      expect(settingError(s('guest.password'), 'a\tb'), 'control');
      expect(settingError(s('agc.reset.interval'), '6'), isNull);
      expect(settingWarning(s('agc.reset.interval'), '6'), 'step');
      expect(settingWarning(s('agc.reset.interval'), '8'), isNull);
      expect(settingWarning(s('tx'), '31'), 'range');
      expect(settingWarning(s('lat'), '91'), isNull); // refused instead
      expect(numberText(' 0,5 '), '0.5');
      expect(settingError(s('lat'), '91'), 'range');
      expect(settingError(s('lat'), 'nan'), 'number');
      expect(settingError(s('txdelay'), '0.75'), isNull);
      expect(settingError(s('radio'), '869.525,250,11,5'), isNull);
      expect(settingError(s('radio'), '869.525,250,11'), 'radio');
      expect(settingError(s('radio'), '100,250,11,5'), 'radio');
      expect(settingError(s('owner.info'), 'x' * 150), 'long');
    });

    test('never a password in the file', () {
      final j = settingsToJson({
        'guest.password': SettingState(value: 'g', at: DateTime(2026)),
        'password': SettingState(value: 'p', at: DateTime(2026)),
        'tx': SettingState(value: '20', at: DateTime(2026)),
      });
      expect(j.keys, ['tx']);
      expect(settingsFromJson({'guest.password': {'v': 'g', 't': 1}, 'bogus': {'v': '1'}}), isEmpty);
    });

    test('the file per server', () async {
      final store = FileSettingsMemoryStore(() async => dir);
      await store.save('s9', rptKey, {'tx': SettingState(value: '20', at: DateTime(2026))});
      expect((await store.load('s9', rptKey))['tx']?.value, '20');
      expect(File('${dir.path}/data_s9_repeater_settings.json').existsSync(), isTrue);
    });
  });

  group('RemoteBackend settings', () {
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

    test('read: the fields asked for, never the admin password; progress from the socket', () async {
      manage.script['repeater.settings.read'] = [
        (id) => opJson(id, 'repeater.settings.read', 'running'),
        (id) => opJson(id, 'repeater.settings.read', 'succeeded', result: {
              'fields': {
                'tx': {'status': 'value', 'value': '22', 'error': null},
                'cad': {'status': 'unsupported', 'value': null, 'error': null},
              },
            }),
      ];
      final op = await backend.readRepeaterSettings(rptKey, ['tx', 'cad']);
      expect(manage.started.last.$1, 'repeater.settings.read');
      expect(manage.started.last.$2, {'public_key': rptKey, 'fields': ['tx', 'cad']});
      final steps = <OpProgress>[];
      final sub = op.progress.listen(steps.add);
      backend.operationProgress({'id': 'other', 'info': {'field': 'x'}});
      backend.operationProgress({
        'id': op.id,
        'info': {'field': 'tx', 'status': 'value', 'done': 1, 'total': 2},
      });
      final r = await op.result;
      await sub.cancel();
      expect(steps.single.field, 'tx');
      expect(steps.single.done, 1);
      expect(r['tx']!.value, '22');
      expect(r['cad']!.status, 'unsupported');
      expect(() => backend.readRepeaterSettings(rptKey, ['password']), throwsArgumentError);
    });

    test('write: the values as given; may have been done without a reply', () async {
      manage.script['repeater.settings.write'] = [
        (id) => opJson(id, 'repeater.settings.write', 'succeeded', result: {
              'fields': {
                'tx': {'status': 'applied', 'error': null, 'message': null},
                'password': {'status': 'failed', 'error': 'radio_timeout', 'message': null},
              },
              'saved_password': null,
              'room_password': null,
              'warning': null,
            }),
      ];
      final r = await (await backend.writeRepeaterSettings(rptKey, {'tx': '20', 'password': 'pw'})).result;
      expect(manage.started.last.$2, {
        'public_key': rptKey,
        'values': {'tx': '20', 'password': 'pw'},
      });
      expect(r.fields['tx']!.done, isTrue);
      expect(r.fields['password']!.error, 'radio_timeout');
      manage.script['repeater.settings.write'] = [
        (id) => opJson(id, 'repeater.settings.write', 'failed', errorType: 'RadioTimeout'),
      ];
      final op = await backend.writeRepeaterSettings(rptKey, {'tx': '20'});
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.maybeDone, 'maybeDone', isTrue)));
    });

    test('an action, with the name for power off', () async {
      manage.script['repeater.action'] = [
        (id) => opJson(id, 'repeater.action', 'succeeded',
            result: {'action': 'poweroff', 'outcome': 'sent', 'message': null}),
      ];
      final o = await (await backend.repeaterAction(rptKey, RepeaterAction.poweroff, confirmName: 'Hill')).result;
      expect(manage.started.last.$2, {'public_key': rptKey, 'action': 'poweroff', 'confirm_name': 'Hill'});
      expect(o.outcome, 'sent');
    });
  });
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}
