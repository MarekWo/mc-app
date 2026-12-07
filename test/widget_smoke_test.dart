import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/features/servers/add_server_page.dart';
import 'package:mc_app/features/servers/demo.dart';
import 'package:mc_app/l10n/app_localizations.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('add-server screen builds with text fields ($locale)', (tester) async {
      await tester.pumpWidget(ProviderScope(
        // No network in tests: the demo server is "not reachable".
        overrides: [demoProbeProvider.overrideWith((ref) async => null)],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: McApp.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AddServerPage(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsWidgets);
      expect(find.byType(AppBar), findsOneWidget);
    });
  }
}
