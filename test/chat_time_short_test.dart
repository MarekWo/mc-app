import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/features/conversations/message_actions.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/app.dart';

void main() {
  for (final (lang, date) in const [('pl', '27.12.2026'), ('en', '12/27/2026')]) {
    testWidgets('$lang: the date stands with a time that is not of today (B10)', (t) async {
      late BuildContext context;
      await t.pumpWidget(MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (c) {
          context = c;
          return const SizedBox();
        }),
      ));
      await t.pumpAndSettle();
      String at(DateTime d) => chatTimeShort(context, d.millisecondsSinceEpoch ~/ 1000, now: DateTime(2026, 12, 28, 0, 5));
      expect(at(DateTime(2026, 12, 28, 0, 1)), isNot(contains('2026')));
      // Minutes ago, but yesterday.
      expect(at(DateTime(2026, 12, 27, 23, 59, 58)), allOf(startsWith(date), contains('59:58')));
      expect(at(DateTime(2025, 12, 28, 0, 1)), contains('2025'));
    });
  }
}
