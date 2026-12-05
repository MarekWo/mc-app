import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// A 2.x server: it has no /api/v1. (The full web UI view, ADR-005 point 3,
/// comes with 4.3.)
class LegacyServerPage extends StatelessWidget {
  const LegacyServerPage({super.key, required this.address, this.version});

  final String address;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.legacyTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.system_update, size: 48),
          const SizedBox(height: 16),
          SelectableText(l10n.legacyBody(address, version ?? '2.x')),
        ]),
      ),
    );
  }
}
