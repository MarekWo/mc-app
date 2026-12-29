// WebView migration part 1 (testing week T10): the native repeater console.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/radio/repeater_console.dart';
import 'package:mc_app/features/radio/repeater_console_page.dart';
import 'package:mc_app/features/radio/repeaters_page.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend;
import 'outbox_test.dart' show FakeWrites;
import 'stage45_test.dart' show FakeManage, opJson;
import 'support/fake_server.dart';

final rptKey = 'a1b2c3${'0' * 58}';
final l10n = AppLocalizationsEn();

class CliBackend extends FakeBackend {
  CliBackend() {
    contacts.add(Contact(publicKey: rptKey, name: 'Hill', type: NodeType.repeater, onDevice: true));
  }

  /// (command, confirm_name) as sent.
  final sent = <(String, String?)>[];

  /// The answer of the next command; null: the reply echoes the command.
  Completer<RepeaterCliReply>? next;
  Object? fail;

  @override
  Stream<Contact?> watchContact(String publicKey) =>
      Stream.value(contacts.where((c) => c.publicKey == publicKey).firstOrNull);
  @override
  Future<List<RepeaterInfo>> repeaters() async =>
      [RepeaterInfo(publicKey: rptKey, name: 'Hill', listed: true, loggedIn: true, isAdmin: true)];
  @override
  Future<WebUiSupport> webUiSupport() async => const WebUiSupport(signOn: true, embed: true);

  @override
  Future<MeshOp<RepeaterCliReply>> repeaterCli(String publicKey, String command, {String? confirmName}) async {
    sent.add((command, confirmName));
    final f = fail;
    final c = next;
    next = null;
    final Future<RepeaterCliReply> result = f != null
        ? Future.error(f)
        : c != null
            ? c.future
            : Future.value(RepeaterCliReply(reply: 'ok: $command', elapsedMs: 1200));
    return MeshOp(id: 'op1', result: result, cancellable: false, cancel: () async {});
  }
}

class MemoryCliStore implements CliMemoryStore {
  final data = <String, CliMemory>{};
  @override
  Future<CliMemory> load(String serverId, String publicKey) async => data['$serverId|$publicKey'] ?? const CliMemory();
  @override
  Future<void> save(String serverId, String publicKey, CliMemory memory) async => data['$serverId|$publicKey'] = memory;
  List<String>? favorites;
  @override
  Future<List<String>?> loadFavorites() async => favorites;
  @override
  Future<void> saveFavorites(List<String>? list) async => favorites = list;
}

late Directory dir;

Future<ProviderContainer> pumpPage(WidgetTester tester, MeshBackend b, CliMemoryStore store, Widget home) async {
  final container = ProviderContainer(overrides: [
    appDirProvider.overrideWith((ref) async => dir),
    secretStoreProvider.overrideWithValue(MemorySecretStore()),
    wrapperOffersProvider.overrideWith((ref) async => const <WrapperServer>[]),
    backendProvider.overrideWith((ref, id) async => b),
    cliMemoryStoreProvider.overrideWithValue(store),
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

/// A page with a button that opens the console.
Widget launcher() => Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => console())),
          child: const Text('open'),
        ),
      ),
    );

Future<void> closeConsole(WidgetTester tester) async {
  await tester.pageBack();
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openConsole(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  // The file store reads for real; a command waiting spins: no settling.
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  }
  await tester.pump();
}

Widget console() => RepeaterConsolePage(serverId: 's1', publicKey: rptKey, name: 'Hill');

Future<void> send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('cli-input')), text);
  await tester.tap(find.byKey(const Key('cli-send')));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async => dir = await Directory.systemTemp.createTemp('mc_cli_test'));
  tearDownAll(() async {
    try {
      await dir.delete(recursive: true);
    } catch (_) {
      // Windows: a file still open
    }
  });

  group('rules of repeater.cli', () {
    test('commands the node may not come back from need the name', () {
      for (final c in ['poweroff', '  Shutdown', 'erase', 'start ota', 'AB|set  FREQ 869.5', 'set radio 869,250,11,5',
        'set prv.key 00', 'tempradio 869 250 11 5 10', 'clkreboot']) {
        expect(cliNeedsName(c), isTrue, reason: c);
      }
      for (final c in ['ver', 'get freq', 'set freqx', 'set name Hill', 'reboot', 'set af 9', 'clock']) {
        expect(cliNeedsName(c), isFalse, reason: c);
      }
    });

    test('secrets are masked', () {
      expect(cliMasked('password s3cret'), 'password ••••');
      expect(cliMasked('SET guest.password abc'), 'set guest.password ••••');
      expect(cliMasked('set prv.key 0011'), 'set prv.key ••••');
      expect(cliMasked('get guest.password'), isNull);
      expect(cliMasked('ver'), isNull);
      expect(cliMasked('set ro.password abc'), 'set ro.password ••••');
      expect(cliReplyMasked('password s3cret', 'password now: s3cret'), 'password now: ••••');
      // The firmware cuts it, and a late one may come to another command.
      expect(cliReplyMasked('password abcdefghijklmnopqrst', 'password now: abcdefghijklmno'), 'password now: ••••');
      expect(cliReplyMasked('ver', 'ab|password now: s3cret'), 'ab|password now: ••••');
      expect(cliReplyMasked('ver', 'v1.19.0'), 'v1.19.0');
      expect(cliReplyMasked('ab| set  guest.password my pw', 'OK my pw'), 'OK ••••');
      expect([for (final c in ['region load', 'ab|REGION  load x', 'region', 'region save']) cliRefused(c)],
          [true, true, false, false]);
    });

    test('the history has no repeats and keeps the newest', () {
      var m = const CliMemory();
      for (var i = 0; i < maxCliHistory + 5; i++) {
        m = m.remember('cmd $i');
      }
      m = m.remember('cmd 10');
      expect(m.history.length, maxCliHistory);
      expect(m.history.last, 'cmd 10');
      expect(m.history.where((c) => c == 'cmd 10').length, 1);
      expect(m.history.contains('cmd 0'), isFalse);
    });

    test('the file store keeps each repeater, and forgets a cleared one', () async {
      final s = FileCliMemoryStore(() async => dir);
      final m = const CliMemory().remember('ver').withTranscript([CliEntry(id: 1, command: 'ver', at: DateTime(2026, 12, 14), reply: 'v1.18')]);
      await s.save('s9', rptKey, m);
      await s.save('s9', 'f' * 64, const CliMemory().remember('clock'));
      final back = await FileCliMemoryStore(() async => dir).load('s9', rptKey.toUpperCase());
      expect(back.history, ['ver']);
      expect(back.transcript.single.reply, 'v1.18');
      await s.save('s9', rptKey, const CliMemory());
      expect((await s.load('s9', rptKey)).history, isEmpty);
      expect((await s.load('s9', 'f' * 64)).history, ['clock']);
      expect(File('${dir.path}/data_s9_repeater_console.json').existsSync(), isTrue);
    });
  });

  testWidgets('the repeater page opens the native console, not the web pane', (tester) async {
    final b = CliBackend();
    await pumpPage(tester, b, MemoryCliStore(), RepeaterPage(serverId: 's1', publicKey: rptKey, name: 'Hill'));
    final tile = find.byKey(const Key('repeater-console'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(RepeaterConsolePage), findsOneWidget);
  });

  testWidgets('a command goes out as typed; reply, history and transcript are kept', (tester) async {
    final b = CliBackend();
    final store = MemoryCliStore();
    await pumpPage(tester, b, store, console());
    // The tool's name over the repeater's: a long name cannot cut it off.
    final bar = find.byType(AppBar);
    expect(find.descendant(of: bar, matching: find.text(l10n.consoleTitle)), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('Hill')), findsOneWidget);
    await send(tester, '  Custom.CMD  a  B ');
    expect(b.sent.single, ('Custom.CMD  a  B', null));
    expect(find.text('> Custom.CMD  a  B'), findsOneWidget);
    expect(find.text('ok: Custom.CMD  a  B'), findsOneWidget);
    expect(find.textContaining(l10n.consoleElapsed('1.2')), findsOneWidget);
    final m = store.data['s1|$rptKey']!;
    expect(m.history, ['Custom.CMD  a  B']);
    expect(m.transcript.single.reply, 'ok: Custom.CMD  a  B');

    // Reopened: the old transcript faded above a line, the history picker.
    await tester.pumpWidget(const SizedBox());
    await pumpPage(tester, b, store, console());
    expect(find.text('ok: Custom.CMD  a  B'), findsOneWidget);
    await send(tester, 'ver');
    expect(find.byType(Divider), findsOneWidget);
    await tester.tap(find.byKey(const Key('cli-history')));
    await tester.pumpAndSettle();
    // Newest first.
    final items = find.byType(PopupMenuItem<String>);
    expect(tester.widget<PopupMenuItem<String>>(items.at(0)).value, 'ver');
    expect(tester.widget<PopupMenuItem<String>>(items.at(1)).value, 'Custom.CMD  a  B');
    await tester.tap(items.at(1));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const Key('cli-input'))).controller!.text, 'Custom.CMD  a  B');
  });

  testWidgets('send waits for the reply: one command at a time', (tester) async {
    final b = CliBackend()..next = Completer();
    final c = b.next!;
    await pumpPage(tester, b, MemoryCliStore(), console());
    await tester.enterText(find.byKey(const Key('cli-input')), 'clock');
    await tester.tap(find.byKey(const Key('cli-send')));
    await tester.pump();
    await tester.pump();
    expect(find.text(l10n.consoleWaiting), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const Key('cli-send'))).onPressed, isNull);
    expect(tester.widget<TextField>(find.byKey(const Key('cli-input'))).enabled, isFalse);
    c.complete(const RepeaterCliReply(reply: '12:00 - 14/12/2026 UTC'));
    await tester.pumpAndSettle();
    expect(find.text('12:00 - 14/12/2026 UTC'), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const Key('cli-send'))).onPressed, isNotNull);
    expect(b.sent.length, 1);
  });

  testWidgets('a lock-out command asks for the name and sends it along', (tester) async {
    final b = CliBackend();
    await pumpPage(tester, b, MemoryCliStore(), console());
    await send(tester, 'poweroff');
    expect(find.text(l10n.consoleConfirmTitle), findsOneWidget);
    FilledButton sendButton() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, l10n.send));
    expect(sendButton().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('cli-confirm-name')), 'Hil');
    await tester.pump();
    expect(sendButton().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('cli-confirm-name')), ' hill ');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, l10n.send));
    await tester.pumpAndSettle();
    expect(b.sent.single, ('poweroff', 'Hill')); // the name itself, not what was typed

    // Cancelled: nothing goes out.
    await send(tester, 'set freq 869.525');
    await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
    await tester.pumpAndSettle();
    expect(b.sent.length, 1);
  });

  for (final (command, body) in [
    ('tempradio 869 250 11 5 10', l10n.consoleTempRadioBody('Hill')),
    ('clkreboot', l10n.consoleClockRebootBody('Hill')),
  ]) {
    testWidgets('$command asks with a button, and says what it does (B11)', (tester) async {
      final b = CliBackend();
      await pumpPage(tester, b, MemoryCliStore(), console());
      await send(tester, command);
      expect(find.text(body), findsOneWidget);
      expect(find.byKey(const Key('cli-confirm-name')), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, l10n.send));
      await tester.pumpAndSettle();
      expect(b.sent.single, (command, 'Hill'));
    });
  }

  testWidgets('a name of symbols: letters are enough, without any a button (B11)', (tester) async {
    final b = CliBackend();
    b.contacts[0] = Contact(publicKey: rptKey, name: '☀️ Góra-1 ⁵🌐', type: NodeType.repeater, onDevice: true);
    await pumpPage(tester, b, MemoryCliStore(), console());
    await send(tester, 'poweroff');
    expect(find.text(l10n.confirmNameLenient), findsOneWidget);
    await tester.enterText(find.byKey(const Key('cli-confirm-name')), 'góra1');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, l10n.send));
    await tester.pumpAndSettle();
    expect(b.sent.single, ('poweroff', '☀️ Góra-1 ⁵🌐'));
  });

  testWidgets('a name without letters and digits gets a button (B11)', (tester) async {
    final b = CliBackend();
    b.contacts[0] = Contact(publicKey: rptKey, name: '☀️🌳', type: NodeType.repeater, onDevice: true);
    await pumpPage(tester, b, MemoryCliStore(), console());
    await send(tester, 'erase');
    expect(find.text(l10n.consoleRiskBody('☀️🌳')), findsOneWidget);
    expect(b.sent, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, l10n.send));
    await tester.pumpAndSettle();
    expect(b.sent.single, ('erase', '☀️🌳'));
  });

  testWidgets('start ota asks with a button only; the name goes along by itself (B11)', (tester) async {
    final b = CliBackend();
    await pumpPage(tester, b, MemoryCliStore(), console());
    await send(tester, 'start ota');
    expect(find.text(l10n.consoleOtaBody('Hill')), findsOneWidget);
    expect(find.byKey(const Key('cli-confirm-name')), findsNothing);
    await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
    await tester.pumpAndSettle();
    expect(b.sent, isEmpty);
    await send(tester, 'AB|Start  OTA');
    await tester.tap(find.widgetWithText(FilledButton, l10n.consoleOtaStart));
    await tester.pumpAndSettle();
    expect(b.sent.single, ('AB|Start  OTA', 'Hill'));
  });

  testWidgets('no reply: it may have been done; a refusal shows the server words', (tester) async {
    final b = CliBackend()..fail = const ActionFailed('RadioTimeout', maybeDone: true);
    await pumpPage(tester, b, MemoryCliStore(), console());
    await send(tester, 'set af 9');
    expect(find.text('${l10n.opNoReply} ${l10n.maybeDone}'), findsOneWidget);
    b.fail = const ActionFailed('invalid_request', message: 'region load swallows every command that follows it');
    await send(tester, 'region load');
    expect(find.textContaining('region load swallows'), findsOneWidget);
  });

  testWidgets('a password is not kept in the history and shown masked', (tester) async {
    final b = CliBackend();
    final store = MemoryCliStore();
    await pumpPage(tester, b, store, console());
    await send(tester, 'password n3w');
    expect(b.sent.single.$1, 'password n3w');
    expect(find.text('> password ••••'), findsOneWidget);
    expect(find.textContaining('n3w', skipOffstage: false), findsNothing); // also not in the echo of the node
    final m = store.data['s1|$rptKey']!;
    expect(m.history, isEmpty);
    expect(m.transcript.single.command, 'password ••••');
    expect(m.transcript.single.reply, isNot(contains('n3w')));
  });

  testWidgets('too long a command is not sent', (tester) async {
    final b = CliBackend();
    await pumpPage(tester, b, MemoryCliStore(), console());
    await send(tester, 'ż' * 81); // 162 bytes
    expect(b.sent, isEmpty);
    expect(find.text(l10n.consoleTooLong(maxCliBytes)), findsOneWidget);
  });

  testWidgets('clearing the history keeps the window; clearing the window keeps the history', (tester) async {
    final b = CliBackend();
    final store = MemoryCliStore();
    await pumpPage(tester, b, store, console());
    await send(tester, 'ver');
    await tester.tap(find.byKey(const Key('cli-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.consoleClearHistory));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, l10n.clear));
    await tester.pumpAndSettle();
    expect(store.data['s1|$rptKey']!.history, isEmpty);
    expect(find.text('ok: ver'), findsOneWidget);

    await send(tester, 'clock');
    await tester.tap(find.byKey(const Key('cli-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.consoleClearOutput));
    await tester.pumpAndSettle();
    expect(find.text('ok: clock'), findsNothing);
    expect(store.data['s1|$rptKey']!.transcript, isEmpty);
    expect(store.data['s1|$rptKey']!.history, ['clock']);
  });

  testWidgets('a reply that comes after the page closed is kept and shown again', (tester) async {
    final b = CliBackend()..next = Completer();
    final c = b.next!;
    final store = FileCliMemoryStore(() async => dir);
    await pumpPage(tester, b, store, launcher());
    await openConsole(tester);
    await tester.enterText(find.byKey(const Key('cli-input')), 'get radio');
    await tester.tap(find.byKey(const Key('cli-send')));
    await tester.pump();
    await closeConsole(tester);
    expect(find.byType(RepeaterConsolePage), findsNothing);

    // Opened again while it waits: the command is still waiting.
    await openConsole(tester);
    expect(find.text(l10n.consoleWaiting), findsOneWidget);
    await closeConsole(tester);

    await tester.runAsync(() async {
      c.complete(const RepeaterCliReply(reply: '869.525,62.5,7,5'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await openConsole(tester);
    expect(find.text('869.525,62.5,7,5'), findsOneWidget);
    expect(find.text(l10n.consoleWaiting), findsNothing);

    // On the phone too: a fresh start reads it from the file.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    final back = await tester.runAsync(() => FileCliMemoryStore(() async => dir).load('s1', rptKey));
    expect(back!.transcript.last.reply, '869.525,62.5,7,5');
    expect(back.history.last, 'get radio');
  });

  testWidgets('a masked command puts back only its words', (tester) async {
    final b = CliBackend();
    await pumpPage(tester, b, MemoryCliStore(), console());
    await send(tester, 'set guest.password abc');
    await tester.tap(find.text('> set guest.password ••••'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('cli-input'))).controller!.text, 'set guest.password ');
  });

  testWidgets('favourite commands: add, remove, reorder, defaults; the chips follow', (tester) async {
    final b = CliBackend();
    final store = MemoryCliStore();
    await pumpPage(tester, b, store, console());
    expect(find.widgetWithText(ActionChip, 'ver'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('cli-input')), 'get owner.info');
    await tester.tap(find.byKey(const Key('cli-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.consoleFavorites));
    await tester.pumpAndSettle();
    // What was in the field is offered.
    expect(tester.widget<TextField>(find.byKey(const Key('cli-fav-input'))).controller!.text, 'get owner.info');
    await tester.tap(find.byKey(const Key('cli-fav-add')));
    await tester.pumpAndSettle();
    expect(store.favorites, [...defaultCliFavorites, 'get owner.info']);
    // Twice: refused.
    await tester.enterText(find.byKey(const Key('cli-fav-input')), 'ver');
    await tester.tap(find.byKey(const Key('cli-fav-add')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.consoleFavoriteNotAdded(maxCliFavorites)), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'clock'), matching: find.byTooltip(l10n.consoleFavoriteRemove)));
    await tester.pumpAndSettle();
    expect(store.favorites!.contains('clock'), isFalse);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, 'clock'), findsNothing);
    await tester.enterText(find.byKey(const Key('cli-input')), '');
    await tester.drag(find.byType(ListView).last, const Offset(-800, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'get owner.info'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('cli-input'))).controller!.text, 'get owner.info');
  });

  test('favourites: move and reset; the file store keeps them', () async {
    final s = FileCliMemoryStore(() async => dir);
    final container = ProviderContainer(overrides: [cliMemoryStoreProvider.overrideWithValue(s)]);
    addTearDown(container.dispose);
    final n = container.read(cliFavoritesProvider.notifier);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    n.move(0, 2);
    expect(container.read(cliFavoritesProvider).take(3), ['clock', 'get name', 'ver']);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((await FileCliMemoryStore(() async => dir).loadFavorites())!.take(3), ['clock', 'get name', 'ver']);
    n.reset();
    expect(container.read(cliFavoritesProvider), defaultCliFavorites);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(await FileCliMemoryStore(() async => dir).loadFavorites(), isNull);
  });

  group('RemoteBackend.repeaterCli', () {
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

    test('the command goes as given, the name only when given', () async {
      manage.script['repeater.cli'] = [
        (id) => opJson(id, 'repeater.cli', 'succeeded', result: {'reply': 'v1.18.0', 'elapsed_ms': 2300}),
      ];
      final r = await (await backend.repeaterCli(rptKey, 'MyFw.Cmd  x')).result;
      expect(r.reply, 'v1.18.0');
      expect(r.elapsedMs, 2300);
      expect(manage.started.last.$1, 'repeater.cli');
      expect(manage.started.last.$2, {'public_key': rptKey, 'command': 'MyFw.Cmd  x'});
      await (await backend.repeaterCli(rptKey, 'poweroff', confirmName: 'Hill')).result;
      expect(manage.started.last.$2['confirm_name'], 'Hill');
    });

    test('no reply may have been done', () async {
      manage.script['repeater.cli'] = [(id) => opJson(id, 'repeater.cli', 'failed', errorType: 'RadioTimeout')];
      final op = await backend.repeaterCli(rptKey, 'set af 9');
      await expectLater(op.result, throwsA(isA<ActionFailed>().having((e) => e.maybeDone, 'maybeDone', isTrue)));
    });

    test("a refusal keeps the server's words", () async {
      final refusing = _RefusingManage();
      final b2 = RemoteBackend(
        serverId: 's2',
        dataDir: Directory.systemTemp,
        source: FakeSyncSource(),
        writes: FakeWrites(),
        sink: _Sink(),
        manage: refusing,
        lastRadio: 'aa11',
        openDb: (_, _, _) => DataDb.memory(),
      );
      await b2.start();
      addTearDown(b2.dispose);
      await expectLater(
        b2.repeaterCli(rptKey, 'region load'),
        throwsA(isA<ActionFailed>()
            .having((e) => e.code, 'code', 'invalid_request')
            .having((e) => e.message, 'message', startsWith('region load swallows'))),
      );
    });
  });
}

class _RefusingManage extends FakeManage {
  @override
  Future<v1.OperationWithResult> startOperation(String kind, Map<String, Object?> params, String? radio) async =>
      throw httpError(400, {
        'error': {'code': 'invalid_request', 'message': 'region load swallows every command that follows it: use regions.edit'},
      });
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}
