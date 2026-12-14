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
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend;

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
}

late Directory dir;

Future<void> pumpPage(WidgetTester tester, MeshBackend b, CliMemoryStore store, Widget home) async {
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
}

Widget console() => RepeaterConsolePage(serverId: 's1', publicKey: rptKey, name: 'Hill');

Future<void> send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('cli-input')), text);
  await tester.tap(find.byKey(const Key('cli-send')));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async => dir = await Directory.systemTemp.createTemp('mc_cli_test'));
  tearDownAll(() async => dir.delete(recursive: true));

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
      final m = const CliMemory().remember('ver').withTranscript([CliEntry(command: 'ver', at: DateTime(2026, 12, 14), reply: 'v1.18')]);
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
    expect(find.text(l10n.repeaterInWebSection.toUpperCase()), findsOneWidget);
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
    await tester.tap(find.byTooltip(l10n.consoleHistory));
    await tester.pumpAndSettle();
    final items = find.descendant(of: find.byType(BottomSheet), matching: find.byType(ListTile));
    expect(tester.widget<ListTile>(items.at(1)).title, isA<Text>().having((t) => t.data, 'data', 'ver'));
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Custom.CMD  a  B')));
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
    expect(b.sent.single, ('poweroff', 'hill'));

    // Cancelled: nothing goes out.
    await send(tester, 'set freq 869.525');
    await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
    await tester.pumpAndSettle();
    expect(b.sent.length, 1);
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
    expect(find.textContaining('n3w', skipOffstage: false), findsOneWidget); // the fake's echo reply only
    final m = store.data['s1|$rptKey']!;
    expect(m.history, isEmpty);
    expect(m.transcript.single.command, 'password ••••');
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
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.consoleClearHistory));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, l10n.clear));
    await tester.pumpAndSettle();
    expect(store.data['s1|$rptKey']!.history, isEmpty);
    expect(find.text('ok: ver'), findsOneWidget);

    await send(tester, 'clock');
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.consoleClearOutput));
    await tester.pumpAndSettle();
    expect(find.text('ok: clock'), findsNothing);
    expect(store.data['s1|$rptKey']!.transcript, isEmpty);
    expect(store.data['s1|$rptKey']!.history, ['clock']);
  });
}
