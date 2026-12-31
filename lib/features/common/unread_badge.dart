import 'package:material_ui/material_ui.dart';

/// A number of unread messages. [quiet]: none of them asks for attention, or the
/// source is muted. The text colour is set too: that of [Badge] is meant for its
/// red, and was dark red here in the dark theme (B22).
class UnreadBadge extends StatelessWidget {
  const UnreadBadge(this.text, {super.key, required this.quiet, this.semanticsLabel});
  final String text;
  final bool quiet;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Badge(
      label: Text(text, semanticsLabel: semanticsLabel),
      backgroundColor: quiet ? scheme.outline : scheme.primary,
      textColor: quiet ? scheme.surface : scheme.onPrimary,
    );
  }
}
