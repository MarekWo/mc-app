// Testing week 2026-12 (T9): the contact path editor picks hops by name or
// on the map, like the trace page.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/contacts/path_editor.dart';
import 'package:mc_app/features/contacts/paths_page.dart';
import 'package:mc_app/features/radio/hop_picker.dart';
import 'package:mc_app/features/radio/probe_pages.dart';
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend;

final hillKey = 'a1b2c3${'0' * 58}';
final valleyKey = 'c4d5e6${'1' * 58}';
final aliceKey = 'b' * 64;
final roomKey = 'd' * 64;
final targetKey = 'ee${'2' * 62}';

class PathsBackend extends FakeBackend {
  PathsBackend({super.myRole, int? radioHashSize = 2}) : _radioHashSize = radioHashSize {
    contacts.addAll([
      Contact(publicKey: hillKey, name: 'Hill', type: NodeType.repeater, onDevice: true),
      Contact(publicKey: valleyKey, name: 'Valley', type: NodeType.repeater, onDevice: true),
      Contact(publicKey: aliceKey, name: 'Alice', type: NodeType.chat, onDevice: true),
      Contact(publicKey: roomKey, name: 'Club', type: NodeType.room, onDevice: true, path: 'a1', hashSize: 1),
      Contact(publicKey: targetKey, name: 'Target rpt', type: NodeType.repeater, onDevice: true, path: '', hashSize: 1),
    ]);
  }
  final int? _radioHashSize;
  final writes = <String>[];

  @override
  Stream<Contact?> watchContact(String publicKey) =>
      Stream.value(contacts.where((c) => c.publicKey == publicKey).firstOrNull);
  @override
  Future<RadioDetails?> radioDetails() async => RadioDetails(hashSize: _radioHashSize);
  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => const [];
  @override
  Future<void> setPath(String publicKey, String path, int hashSize) async =>
      writes.add('set ${publicKey.substring(0, 2)} "$path" $hashSize');
  @override
  Future<void> addSavedPath(String publicKey, String path, int hashSize, {String? label, bool primary = false}) async =>
      writes.add('save ${publicKey.substring(0, 2)} "$path" $hashSize');
}

final l10n = AppLocalizationsEn();
late Directory dir;

Future<void> pumpPage(WidgetTester tester, MeshBackend b, Widget home) async {
  final container = ProviderContainer(overrides: [
    appDirProvider.overrideWith((ref) async => dir),
    secretStoreProvider.overrideWithValue(MemorySecretStore()),
    wrapperOffersProvider.overrideWith((ref) async => const <WrapperServer>[]),
    backendProvider.overrideWith((ref, id) async => b),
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

Future<void> openEditor(WidgetTester tester, PathsBackend b, String key, {bool saved = false}) async {
  await pumpPage(tester, b, PathsPage(serverId: 's1', publicKey: key));
  if (saved) {
    await tester.tap(find.byTooltip(l10n.addSavedPath));
  } else {
    await tester.tap(find.widgetWithText(OutlinedButton, l10n.setPath));
  }
  await tester.pumpAndSettle();
  expect(find.byType(PathEditorDialog), findsOneWidget);
}

Future<void> pickByName(WidgetTester tester, String name) async {
  await tester.tap(find.widgetWithText(OutlinedButton, l10n.hopAddSearch));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

String pathText(WidgetTester tester) =>
    tester.widget<TextField>(find.descendant(of: find.byType(PathEditorDialog), matching: find.byType(TextField)).first)
        .controller!
        .text;

Future<void> save(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, l10n.save));
  await tester.pumpAndSettle();
}

bool enabled(WidgetTester tester, String label) =>
    tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, label)).onPressed != null;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('flutter_foreground_task/methods'), (_) async => null);

  setUp(() => dir = Directory.systemTemp.createTempSync('mcapp_paths'));
  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows: a handle may still be open.
    }
  });

  group('path rules', () {
    test('typed hops: separated ones keep their size, bare hex is cut', () {
      expect(pathEditorHops('ee6ccf', 1), ['ee', '6c', 'cf']);
      expect(pathEditorHops('ee6ccf', 3), ['ee6ccf']);
      expect(pathEditorHops('EE, 6c > cf', 1), ['ee', '6c', 'cf']);
      expect(pathEditorHops('a1,b2', 2), isNull);
      expect(pathEditorHops('a1b', 1), isNull);
      expect(pathEditorHops('zz', 1), isNull);
      expect(pathEditorHops('', 1), isEmpty);
      expect(pathEditorHops('aa' * 63, 1), hasLength(63));
      expect(pathEditorHops('aa' * 64, 1), isNull);
      expect(pathEditorHops('aabbcc' * 22, 3), isNull);
      expect([maxPathHops(1), maxPathHops(2), maxPathHops(3)], [63, 32, 21]);
    });

    test('a new size cuts hops, widens them from the picked or the only matching key', () {
      expect(resizePathHops(['a1b2', 'c4d5'], 1), ['a1', 'c4']);
      expect(resizePathHops(['a1', 'c4'], 3, keys: [hillKey, valleyKey]), ['a1b2c3', 'c4d5e6']);
      final all = [
        Contact(publicKey: hillKey, name: 'Hill', type: NodeType.repeater),
        Contact(publicKey: valleyKey, name: 'Valley', type: NodeType.repeater),
        Contact(publicKey: 'a1ff${'3' * 60}', name: 'Other', type: NodeType.repeater),
      ];
      expect(resizePathHops(['c4'], 2, contacts: all), ['c4d5']);
      // a1 is Hill or Other: not widened.
      expect(resizePathHops(['a1', 'c4'], 2, contacts: all), isNull);
      expect(resizePathHops(['a1b2', 'c4'], 2, keys: [null, valleyKey], contacts: all), ['a1b2', 'c4d5']);
    });
  });

  group('T9 path editor', () {
    for (final (name, key) in [('companion', aliceKey), ('room', roomKey), ('repeater', targetKey)]) {
      testWidgets('picks hops by name for a $name', (tester) async {
        final b = PathsBackend();
        await openEditor(tester, b, key);
        // A flood companion takes the radio's 2 bytes; the others their own 1 byte.
        final size = key == aliceKey ? 2 : 1;
        final w = 2 * size;
        final typed = pathText(tester);
        await pickByName(tester, 'Hill');
        await pickByName(tester, 'Valley');
        final expected = [if (typed.isNotEmpty) typed, hillKey.substring(0, w), valleyKey.substring(0, w)];
        expect(pathText(tester), expected.join(','));
        expect(find.text('${valleyKey.substring(0, w)} · Valley'), findsOneWidget);
        await save(tester);
        expect(b.writes, ['set ${key.substring(0, 2)} "${expected.join()}" $size']);
      });
    }

    testWidgets('the contact itself is not offered as a hop', (tester) async {
      await openEditor(tester, PathsBackend(), targetKey);
      await tester.tap(find.widgetWithText(OutlinedButton, l10n.hopAddSearch));
      await tester.pumpAndSettle();
      expect(find.text('Hill'), findsOneWidget);
      expect(find.text('Target rpt'), findsNothing);
    });

    testWidgets('a typed path gets the picked hop; a chip removes its hop', (tester) async {
      await openEditor(tester, PathsBackend(), aliceKey);
      await tester.enterText(find.byType(TextField).first, 'ab12');
      await tester.pumpAndSettle();
      await pickByName(tester, 'Valley');
      expect(pathText(tester), 'ab12,c4d5');
      await tester.tap(find.descendant(of: find.widgetWithText(InputChip, 'ab12 · ${l10n.traceUnknownNode}'),
          matching: find.byIcon(Icons.clear)).first);
      await tester.pumpAndSettle();
      expect(pathText(tester), 'c4d5');
    });

    testWidgets('a bad path cannot get picks; an empty one is direct', (tester) async {
      final b = PathsBackend();
      await openEditor(tester, b, roomKey);
      expect(pathText(tester), 'a1');
      await tester.enterText(find.byType(TextField).first, 'a1b');
      await tester.pumpAndSettle();
      expect(find.text(l10n.errBadPath), findsOneWidget);
      expect(enabled(tester, l10n.hopAddSearch), isFalse);
      expect(enabled(tester, l10n.hopAddMap), isFalse);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      expect(find.text(l10n.pathInputHint), findsOneWidget);
      await save(tester);
      expect(b.writes, ['set dd "" 1']);
    });

    testWidgets('a saved path must have hops', (tester) async {
      final b = PathsBackend();
      await openEditor(tester, b, aliceKey, saved: true);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, l10n.save)).onPressed, isNull);
      await pickByName(tester, 'Hill');
      await save(tester);
      expect(b.writes, ['save bb "a1b2" 2']);
    });

    testWidgets('a full path takes no more hops', (tester) async {
      await openEditor(tester, PathsBackend(), aliceKey);
      await tester.enterText(find.byType(TextField).first, List.filled(32, 'abcd').join(','));
      await tester.pumpAndSettle();
      expect(find.text(l10n.pathMaxHops(32)), findsOneWidget);
      expect(enabled(tester, l10n.hopAddSearch), isFalse);
      expect(enabled(tester, l10n.hopAddMap), isFalse);
    });

    testWidgets('a new hash size re-cuts the picked hops; an unknown hop is left to fix', (tester) async {
      final b = PathsBackend();
      await openEditor(tester, b, aliceKey);
      await pickByName(tester, 'Hill');
      await pickByName(tester, 'Valley');
      await tester.tap(find.text(l10n.hashSizeBytes(3)));
      await tester.pumpAndSettle();
      expect(pathText(tester), 'a1b2c3,c4d5e6');
      await tester.tap(find.text(l10n.hashSizeBytes(1)));
      await tester.pumpAndSettle();
      expect(pathText(tester), 'a1,c4');
      await tester.tap(find.text(l10n.hashSizeBytes(2)));
      await tester.pumpAndSettle();
      expect(pathText(tester), 'a1b2,c4d5');
      // Typed by hand at 1 B: 77 is nobody's key, so 2 B keeps the hops, flagged.
      await tester.tap(find.text(l10n.hashSizeBytes(1)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '77c4d5');
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.hashSizeBytes(2)));
      await tester.pumpAndSettle();
      expect(pathText(tester), '77,c4,d5');
      expect(find.text(l10n.errBadPath), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, l10n.save)).onPressed, isNull);
    });

    testWidgets('the map picker adds the repeater tapped there', (tester) async {
      await openEditor(tester, PathsBackend(), aliceKey);
      await tester.tap(find.widgetWithText(OutlinedButton, l10n.hopAddMap));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final picker = find.byType(RepeaterMapPicker);
      expect(picker, findsOneWidget);
      expect(tester.widget<RepeaterMapPicker>(picker).all.map((c) => c.name), isNot(contains('Alice')));
      final valley = tester.widget<RepeaterMapPicker>(picker).all.firstWhere((c) => c.name == 'Valley');
      Navigator.of(tester.element(picker)).pop(valley);
      await tester.pumpAndSettle();
      expect(find.byType(PathEditorDialog), findsOneWidget);
      expect(pathText(tester), 'c4d5');
    });

    testWidgets('a viewer gets no editor', (tester) async {
      await pumpPage(tester, PathsBackend(myRole: DeviceRole.viewer), PathsPage(serverId: 's1', publicKey: aliceKey));
      expect(find.widgetWithText(OutlinedButton, l10n.setPath), findsNothing);
    });
  });

  testWidgets('the trace page still picks hops at its own width', (tester) async {
    final b = PathsBackend(radioHashSize: 3);
    await pumpPage(tester, b, const TracePage(serverId: 's1'));
    await pickByName(tester, 'Hill');
    // A trace takes 1, 2, 4 or 8 bytes: the radio's 3 are cut to 2.
    expect(find.text('a1b2 · Hill'), findsOneWidget);
  });
}
