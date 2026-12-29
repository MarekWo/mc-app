// B5: a password typed for a repeater or a room is there again after a login
// that failed, also when the page was left; forgotten once a login works.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/radio/repeater_console.dart';
import 'package:mc_app/features/radio/repeaters_page.dart';
import 'package:mc_app/features/rooms/rooms_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';

import 'repeater_console_test.dart' show CliBackend, MemoryCliStore, l10n;

final node = 'ab' * 32, radioId = 'cd' * 32;

class _Backend extends CliBackend {
  bool hasPassword = false, answers = false;
  final logins = <(String?, bool)>[];

  void _try(String? password, bool save) {
    logins.add((password, save));
    if (!answers) throw const ActionFailed('RadioTimeout');
  }

  @override
  Future<List<RoomInfo>> rooms() async =>
      [RoomInfo(publicKey: node, name: 'Hill', conversationId: 'd:$node', canPost: false, hasPassword: hasPassword)];
  @override
  Future<bool> loginRoom(String publicKey, String? password, {bool save = false}) async {
    _try(password, save);
    return true;
  }

  @override
  Future<List<RepeaterInfo>> repeaters() async =>
      [RepeaterInfo(publicKey: node, name: 'Hill', listed: true, sessionKnown: true, hasPassword: hasPassword)];
  @override
  Future<RepeaterLogin> loginRepeater(String publicKey, String? password, {bool save = false}) async {
    _try(password, save);
    return const RepeaterLogin(role: 'guest', permissions: 0, nodeTime: 1000);
  }
}

class _Config extends ConfigNotifier {
  @override
  Future<AppConfig> build() async =>
      AppConfig(devices: [DeviceConfig(publicKey: radioId, name: 'Me', addresses: const [TcpAddress('h', 1)], connect: true)]);
}

void main() {
  for (final (mode, id) in [('server', 's1'), ('radio', radioId)]) {
    for (final what in const ['repeater', 'room']) {
      Future<void> open(WidgetTester t) async {
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
      }

      Future<void> start(WidgetTester t, _Backend b) async {
        t.view.physicalSize = const Size(1080, 4000);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(ProviderScope(
          overrides: [
            backendProvider.overrideWith((ref, id) async => b),
            configProvider.overrideWith(_Config.new),
            cliMemoryStoreProvider.overrideWithValue(MemoryCliStore()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: McApp.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer(builder: (context, ref, _) {
              ref.watch(configProvider);
              return Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) =>
                          what == 'room' ? RoomsPage(serverId: id) : RepeaterPage(serverId: id, publicKey: node, name: 'Hill'))),
                  child: const Text('open'),
                ),
              );
            }),
          ),
        ));
        await t.pumpAndSettle();
        await open(t);
      }

      final inDialog = find.byType(AlertDialog);
      Finder within(Finder f) => find.descendant(of: inDialog, matching: f);
      Future<void> dialog(WidgetTester t) async {
        await t.tap(find.text(l10n.login).first);
        await t.pumpAndSettle();
        expect(inDialog, findsOneWidget);
      }

      Future<void> send(WidgetTester t) async {
        await t.tap(within(find.widgetWithText(FilledButton, l10n.login)));
        await t.pumpAndSettle();
      }

      TextField field(WidgetTester t) => t.widget(within(find.byType(TextField)));
      final saveText = id == radioId ? l10n.savePasswordOnPhone : l10n.savePasswordOnServer;
      bool? saves(WidgetTester t) => t.widget<CheckboxListTile>(within(find.widgetWithText(CheckboxListTile, saveText))).value;

      testWidgets('$mode, $what: typed once, kept over failed tries, forgotten once in', (t) async {
        final b = _Backend();
        await start(t, b);
        await dialog(t);
        expect(field(t).controller!.text, '');
        await t.enterText(within(find.byType(TextField)), 'secret');
        await t.pump();
        await t.tap(within(find.text(saveText)));
        await t.pump();
        await send(t);

        // The page left in between.
        await t.pageBack();
        await t.pumpAndSettle();
        await open(t);
        await dialog(t);
        expect((field(t).controller!.text, field(t).obscureText, saves(t)), ('secret', true, true));
        b.answers = true;
        await send(t);
        expect(b.logins, [('secret', true), ('secret', true)]);

        await t.pageBack();
        await t.pumpAndSettle();
        b.answers = false;
        await open(t);
        await dialog(t);
        expect((field(t).controller!.text, saves(t)), ('', false));
      });

      testWidgets('$mode, $what: beside a saved password, as in the last try', (t) async {
        final b = _Backend()..hasPassword = true;
        await start(t, b);
        await dialog(t);
        expect(within(find.byType(TextField)), findsNothing);
        final useSaved = within(find.text(id == radioId ? l10n.useSavedPasswordRadio : l10n.useSavedPassword));
        await t.tap(useSaved);
        await t.pumpAndSettle();
        await t.enterText(within(find.byType(TextField)), 'other');
        await t.pump();
        await send(t);
        await dialog(t);
        expect(field(t).controller!.text, 'other');
        await t.tap(useSaved);
        await t.pumpAndSettle();
        await send(t);
        await dialog(t);
        expect(within(find.byType(TextField)), findsNothing);
        expect(b.logins, [('other', false), (null, false)]);
      });

      if (what == 'room') continue;
      testWidgets('$mode, repeater: the last try once more without the dialog', (t) async {
        final b = _Backend();
        final again = find.byKey(const Key('repeater-login-retry'));
        await start(t, b);
        expect(again, findsNothing);
        await dialog(t);
        await t.enterText(within(find.byType(TextField)), 'secret');
        await t.pump();
        await t.tap(within(find.text(saveText)));
        await t.pump();
        await send(t);
        await t.tap(again);
        await t.pumpAndSettle();
        expect(inDialog, findsNothing);
        expect(find.textContaining(l10n.opFailedTimes(2)), findsOneWidget);
        b.answers = true;
        await t.tap(again);
        await t.pumpAndSettle();
        expect(b.logins, List.filled(3, ('secret', true)));
        expect(again, findsNothing);
      });
    }
  }
}
