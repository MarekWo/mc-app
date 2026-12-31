// B22: the number in a badge can be read in both themes.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/features/common/unread_badge.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    for (final quiet in [false, true]) {
      testWidgets('${brightness.name}, ${quiet ? 'grey' : 'coloured'}', (t) async {
        await t.pumpWidget(MaterialApp(
          theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: brightness)),
          home: Scaffold(body: UnreadBadge('17', quiet: quiet)),
        ));
        final style = DefaultTextStyle.of(t.element(find.text('17'))).style;
        final scheme = Theme.of(t.element(find.text('17'))).colorScheme;
        expect(t.widget<Badge>(find.byType(Badge)).backgroundColor, quiet ? scheme.outline : scheme.primary);
        expect(style.color, quiet ? scheme.surface : scheme.onPrimary);
        expect(contrast(style.color!, quiet ? scheme.outline : scheme.primary), greaterThan(4));
      });
    }
  }
}
