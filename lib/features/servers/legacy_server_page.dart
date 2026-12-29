import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app_providers.dart';
import '../../core/net/http.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../webui/web_ui_page.dart';
import 'server_config.dart';

/// A 2.x server: it has no /api/v1. Offers its web UI in the app (the
/// fallback of ADR-005 point 3) and to keep it in the server list for that.
/// Pops with the saved server's id when it was kept.
class LegacyServerPage extends ConsumerWidget {
  const LegacyServerPage({super.key, required this.endpoint, this.version, this.replace});

  final Endpoint endpoint;
  final String? version;
  final ServerConfig? replace;

  String get _host => Uri.parse(endpoint.baseUrl).host;

  void _open(BuildContext context) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => WebUiPage(
          baseUrl: endpoint.baseUrl,
          title: _host,
          proxyUser: endpoint.proxyUser,
          proxyPassword: endpoint.proxyPassword,
        ),
      ));

  Future<void> _keep(BuildContext context, WidgetRef ref) async {
    final server = ServerConfig(
      id: replace?.id ?? const Uuid().v4(),
      name: replace?.name ?? _host,
      baseUrl: endpoint.baseUrl,
      proxyUser: endpoint.proxyUser,
      webOnly: true,
      legacyVersion: version,
      lastRadio: replace?.lastRadio,
    );
    await ref.read(sessionsProvider).close(server.id);
    await ref.read(configProvider.notifier).putServer(
          server,
          ServerSecrets(proxyPassword: endpoint.proxyPassword),
        );
    if (context.mounted) Navigator.of(context).pop(server.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.legacyTitle)),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(24)), children: [
        const Icon(Icons.system_update, size: 48),
        const SizedBox(height: 16),
        SelectableText(l10n.legacyBody(endpoint.baseUrl, version ?? '2.x')),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _open(context),
          icon: const Icon(Icons.public),
          label: Text(l10n.legacyOpenWebUi),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _keep(context, ref),
          child: Text(l10n.legacySave),
        ),
      ]),
    );
  }
}
