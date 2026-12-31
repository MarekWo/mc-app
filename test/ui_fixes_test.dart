// beta.9 feedback: server names, the "newest messages" button, the repeater
// count in own bubbles, the theme selector on a narrow phone.
import 'dart:async';
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/chat_bubble.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_app/features/servers/servers_page.dart';
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/features/settings/settings_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';

import 'chat_widgets_test.dart' show FakeBackend, chMsg;

/// Messages that can grow while the page is open.
class LiveBackend extends FakeBackend {
  LiveBackend({required List<ChatMessage> messages, super.conversation}) : _list = messages;
  List<ChatMessage> _list;
  final _ctl = StreamController<List<ChatMessage>>.broadcast();

  void add(ChatMessage m) {
    _list = [..._list, m];
    _ctl.add(_list);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) async* {
    yield _list;
    yield* _ctl.stream;
  }
}

Widget app(Widget home, {List overrides = const [], Locale locale = const Locale('en')}) => ProviderScope(
      overrides: [...overrides],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

/// File I/O completes only in the real zone: alternate real time and frames
/// until [done].
Future<void> settleIo(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  group('server names', () {
    test('the generic name gives way to the host', () {
      expect(serverDisplayName('mc-webui', 'https://mc-home.example.net'), 'mc-home');
      expect(serverDisplayName('mc-webui', 'https://demo-mc-webui.marwoj.net/prefix'), 'demo-mc-webui');
      expect(serverDisplayName('', 'http://192.168.1.20:5000'), '192.168.1.20');
      expect(serverDisplayName('mc-webui', 'http://localhost:5000'), 'localhost');
      expect(serverDisplayName('Club radio', 'https://x.example.net'), 'Club radio');
    });

    test('a saved generic name reads as the host; a chosen one stays', () {
      ServerConfig load(String name) => ServerConfig.fromJson({
            'id': 'a',
            'name': name,
            'baseUrl': 'https://mc-marwoj.marwoj.net',
          });
      expect(load('mc-webui').name, 'mc-marwoj');
      expect(load('Home').name, 'Home');
      expect(load('Home').toJson()['name'], 'Home');
    });
  });

  testWidgets('a server is renamed from the list; the name is saved', (tester) async {
    final dir = Directory.systemTemp.createTempSync('mcapp_rename');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows: a handle may still be open; the temp folder is cleaned later.
      }
    });
    final container = ProviderContainer(overrides: [
      conversationsProvider.overrideWith((ref, id) => Stream.value(const [])),
      appDirProvider.overrideWith((ref) async => dir),
      secretStoreProvider.overrideWithValue(MemorySecretStore()),
      wrapperOffersProvider.overrideWith((ref) async => const <WrapperServer>[]),
    ]);
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await container.read(configProvider.future);
      for (final (id, url) in [('a', 'https://mc-marwoj.marwoj.net'), ('b', 'https://demo-mc-webui.marwoj.net')]) {
        await container.read(configProvider.notifier).putServer(
            ServerConfig(id: id, name: serverDisplayName('mc-webui', url), baseUrl: url), const ServerSecrets());
      }
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ServersPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('mc-marwoj'), findsOneWidget);
    expect(find.text('demo-mc-webui'), findsOneWidget);

    await tester.longPress(find.text('mc-marwoj'));
    await tester.pumpAndSettle();
    expect(find.text('Rename server'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  Home  ');
    await tester.tap(find.text('Save'));
    await settleIo(tester, () => find.text('Home').evaluate().isNotEmpty);
    expect(find.text('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final saved = await tester.runAsync(() => ConfigStore(dir).load());
    expect(saved!.server('a')!.name, 'Home');

    // Empty: back to the name from the address.
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename server'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text('Save'));
    await settleIo(tester, () => find.text('mc-marwoj').evaluate().isNotEmpty);
    expect(find.text('mc-marwoj'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // disposeLater
    await tester.pumpWidget(const SizedBox());
  });

  group('newest messages button', () {
    const conv = ConversationSummary(
      id: 'c:pub',
      kind: ConversationKind.channel,
      name: 'Public',
      unreadCount: 0,
      attentionCount: 0,
      muted: false,
      favorite: false,
      readTs: 100000,
    );

    testWidgets('shows when scrolled up, counts what came meanwhile, jumps back', (tester) async {
      final b = LiveBackend(
        conversation: conv,
        messages: [for (var i = 1; i <= 60; i++) chMsg(i, 'message $i', ts: 1000 + i)],
      );
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      final button = find.byType(JumpToLatestButton);
      double scale() => tester.widget<AnimatedScale>(
          find.ancestor(of: button, matching: find.byType(AnimatedScale))).scale;
      expect(scale(), 0);

      // At the bottom a new message is simply there: no button.
      b.add(chMsg(61, 'message 61', ts: 2000));
      await tester.pumpAndSettle();
      expect(scale(), 0);

      await tester.drag(find.byType(ListView), const Offset(0, 1500));
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(tester.widget<JumpToLatestButton>(button).unseen, 0);

      b.add(chMsg(62, 'message 62', ts: 2001));
      b.add(chMsg(63, 'mine', ts: 2002, own: true));
      b.add(chMsg(64, 'message 64', ts: 2003));
      await tester.pumpAndSettle();
      // Two incoming; the own one does not count.
      expect(tester.widget<JumpToLatestButton>(button).unseen, 2);
      expect(find.text('2'), findsOneWidget);

      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('message 64', findRichText: true), findsOneWidget);
      expect(scale(), 0);

      // Up again: what was seen is not counted twice.
      await tester.drag(find.byType(ListView), const Offset(0, 1500));
      await tester.pumpAndSettle();
      expect(tester.widget<JumpToLatestButton>(button).unseen, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 6));
    });

    testWidgets('opened at the "New messages" line: the unread below are counted', (tester) async {
      final b = LiveBackend(
        conversation: const ConversationSummary(
          id: 'c:pub',
          kind: ConversationKind.channel,
          name: 'Public',
          unreadCount: 20,
          attentionCount: 0,
          muted: false,
          favorite: false,
          readTs: 1040,
        ),
        messages: [for (var i = 1; i <= 60; i++) chMsg(i, 'message $i', ts: 1000 + i)],
      );
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.text('NEW MESSAGES'), findsOneWidget);
      final button = tester.widget<JumpToLatestButton>(find.byType(JumpToLatestButton));
      expect(button.onPressed, isNotNull);
      expect(button.unseen, 20);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 6));
    });
  });

  testWidgets('own bubble: the repeater count sits at the right edge', (tester) async {
    final b = FakeBackend();
    await tester.pumpWidget(app(
      Scaffold(
        body: MessageBubble(
          serverId: 's',
          m: chMsg(2, 'a fairly long own message to make the bubble wide', own: true, echoes: 2),
          kind: ConversationKind.channel,
          onTap: () {},
        ),
      ),
      overrides: [backendProvider.overrideWith((ref, id) async => b)],
    ));
    await tester.pumpAndSettle();
    final badge = tester.getRect(find.byIcon(Icons.wifi_tethering));
    final text = tester.getRect(find.text('a fairly long own message to make the bubble wide', findRichText: true));
    expect(badge.left, greaterThan(text.center.dx));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });

  for (final locale in const [Locale('pl'), Locale('en')]) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('theme selector fits at 320 dp (${locale.languageCode}, text x$scale)', (tester) async {
        tester.view.physicalSize = const Size(320 * 3, 640 * 3);
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        String? picked;
        await tester.pumpWidget(app(
          Scaffold(
            body: ListView(children: [
              ListTile(
                leading: const Icon(Icons.brightness_6),
                title: const Text('Theme'),
                trailing: ThemeSelector(value: 'system', onChanged: (v) => picked = v),
              ),
            ]),
          ),
          locale: locale,
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final l10n = AppLocalizations.of(tester.element(find.byType(ThemeSelector)));
        // The chosen one on one line, unscaled, inside the screen.
        final shown = find.text(l10n.themeSystem).hitTestable();
        expect(tester.renderObject<RenderParagraph>(shown).didExceedMaxLines, isFalse);
        expect(tester.getRect(shown).right, lessThanOrEqualTo(320));
        expect(tester.getRect(shown).width, tester.getSize(shown).width);

        await tester.tap(find.byType(ThemeSelector));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.themeDark).last);
        await tester.pumpAndSettle();
        expect(picked, 'dark');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
