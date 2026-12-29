// T15 (testing week, 2026-12-15): the app's own language setting.
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/app_language.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/settings/settings_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';

/// The system's per-app language as MainActivity answers it; null: no such
/// setting (before Android 13).
class FakeSystemLanguage {
  FakeSystemLanguage(this.value);
  String? value;
  final sets = <String>[];

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('mc_app/language'), (call) async {
      switch (call.method) {
        case 'get':
          return value;
        case 'set':
          final v = call.arguments as String;
          sets.add(v);
          value = v;
          return null;
      }
      return null;
    });
  }
}

Future<ProviderContainer> container(Directory dir) async {
  final c = ProviderContainer(overrides: [appDirProvider.overrideWith((ref) async => dir)]);
  addTearDown(c.dispose);
  await c.read(configProvider.future);
  return c;
}

/// The settings page in an app whose locale follows the setting, as McApp's.
class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(configProvider.select((c) => c.value?.language ?? 'system'));
    return MaterialApp(
      locale: appLocaleOf(language),
      localizationsDelegates: McApp.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SettingsPage(),
    );
  }
}

/// The config is written to a real file: lets that finish.
Future<void> settle(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 50 && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('lang'));
  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('mc_app/language'), null));

  test('kept in the config; anything unknown is the system', () {
    expect(const AppConfig().language, 'system');
    final c = AppConfig.fromJson(const AppConfig(language: 'pl', systemLanguage: 'pl').toJson());
    expect(c.language, 'pl');
    expect(c.systemLanguage, 'pl');
    expect(AppConfig.fromJson(const {'language': 'de'}).language, 'system');
    expect(AppConfig.fromJson(const {}).systemLanguage, isNull);
  });

  test('locales: the UI follows the phone for system; the service resolves it', () {
    expect(appLocaleOf('system'), isNull);
    expect(appLocaleOf('en'), const Locale('en'));
    expect(serviceLocaleOf('pl', systemLocale: 'en_US'), const Locale('pl'));
    expect(serviceLocaleOf('system', systemLocale: 'pl_PL'), const Locale('pl'));
    expect(serviceLocaleOf('system', systemLocale: 'de_DE'), const Locale('en'));
  });

  testWidgets('the setting changes the language at once and is written to the system', (tester) async {
    final sys = FakeSystemLanguage('')..install();
    final c = await tester.runAsync(() => container(dir));
    await tester.pumpWidget(UncontrolledProviderScope(container: c!, child: const _App()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Polski').last);
    await settle(tester, () => c.read(configProvider).value!.systemLanguage == 'pl');
    expect(find.text('Język'), findsOneWidget);
    expect(sys.sets, ['pl']);
    expect(c.read(configProvider).value!.systemLanguage, 'pl');
    final saved = await tester.runAsync(() => ConfigStore(dir).load());
    expect(saved!.language, 'pl');

    await tester.tap(find.byKey(const Key('language-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await settle(tester, () => c.read(configProvider).value!.systemLanguage == 'en');
    expect(find.text('Language'), findsOneWidget);
    expect(sys.sets, ['pl', 'en']);
  });

  testWidgets('T16: the settings show titles; their hints sit behind (i)', (tester) async {
    FakeSystemLanguage('').install();
    final c = await tester.runAsync(() => container(dir));
    await tester.pumpWidget(UncontrolledProviderScope(container: c!, child: const _App()));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsPage)));
    for (final (key, hint) in [
      ('notifications', l10n.notificationsSwitchSubtitle),
      ('image-previews', l10n.imagePreviewsSubtitle),
    ]) {
      expect(find.text(hint), findsNothing);
      await tester.tap(find.byKey(Key('hint-$key')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(hint), findsOneWidget);
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('hint-diagnostic')), findsOneWidget);
    // A tap on the (i) is not a tap on the switch.
    expect(c.read(configProvider).value!.notificationsEnabled, isFalse);
  });

  for (final language in const ['pl', 'en']) {
    for (final scale in const [1.0, 1.6]) {
      testWidgets('B4: the battery setting fits a narrow phone ($language, text $scale)', (tester) async {
        FakeSystemLanguage(language).install();
        tester.view.physicalSize = const Size(360, 1600);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final c = await tester.runAsync(() async {
          final c = await container(dir);
          await c.read(configProvider.notifier).setLanguage(language);
          return c;
        });
        await tester.pumpWidget(UncontrolledProviderScope(container: c!, child: const _App()));
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(tester.element(find.byType(SettingsPage)));
        expect(tester.takeException(), isNull);
        // Not broken inside a word (the test font is about twice as wide as the phone's).
        final p = tester.renderObject<RenderParagraph>(
            find.descendant(of: find.text(l10n.batteryScaleTitle), matching: find.byType(RichText)));
        expect(p.size.width, greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)));
      });
    }
  }

  test('no system setting (before Android 13): only the app changes', () async {
    final sys = FakeSystemLanguage(null)..install();
    final c = await container(dir);
    await c.read(configProvider.notifier).setLanguage('en');
    await c.read(configProvider.notifier).syncSystemLanguage();
    expect(sys.sets, isEmpty);
    expect(c.read(configProvider).value!.language, 'en');
    expect(c.read(configProvider).value!.systemLanguage, isNull);
  });

  test('first sync: a system choice is kept while the app is on its default', () async {
    final sys = FakeSystemLanguage('pl')..install();
    final c = await container(dir);
    await c.read(configProvider.notifier).syncSystemLanguage();
    expect(c.read(configProvider).value!.language, 'pl');
    expect(c.read(configProvider).value!.systemLanguage, 'pl');
    expect(sys.sets, isEmpty);
  });

  test('sync: the system choice made meanwhile wins; else the app writes its own', () async {
    final sys = FakeSystemLanguage('')..install();
    final c = await container(dir);
    final n = c.read(configProvider.notifier);
    // First run with a choice made before Android 13: written to the system.
    await ConfigStore(dir).save(const AppConfig(language: 'pl'));
    c.invalidate(configProvider);
    await c.read(configProvider.future);
    await n.syncSystemLanguage();
    expect(sys.sets, ['pl']);
    expect(c.read(configProvider).value!.systemLanguage, 'pl');
    // Nothing changed: nothing written.
    await n.syncSystemLanguage();
    expect(sys.sets, ['pl']);
    // Changed in the system settings to English, then back to its default.
    sys.value = 'en-GB';
    await n.syncSystemLanguage();
    expect(c.read(configProvider).value!.language, 'en');
    sys.value = '';
    await n.syncSystemLanguage();
    expect(c.read(configProvider).value!.language, 'system');
    expect(sys.sets, ['pl']); // the system's choices are not written back
  });
}
