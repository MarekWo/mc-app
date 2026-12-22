// The web UI's screens mc-app does not have natively (stage 4.10): each
// opens signed in, at its place, in the app's look. Server administration
// is for the owner only; viewers see what the server lets them see.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import 'open_web_ui.dart';
import 'web_links.dart';

/// The server menu's "Web UI": this list where the server offers the
/// hybrid screens, else the whole web UI as before.
Future<void> openWebTools(BuildContext context, WidgetRef ref, String serverId) async {
  final support = await ref.read(webUiSupportProvider(serverId).future);
  if (!context.mounted) return;
  if (support.hybrid) {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WebToolsPage(serverId: serverId)));
  } else {
    final server = ref.read(configProvider).value?.server(serverId);
    if (server != null) await openWebUi(context, ref, server);
  }
}

/// Picks a day and opens its archive ([channel]: a channel's slot).
Future<void> openArchive(BuildContext context, WidgetRef ref, String serverId, {int? channel, String? title}) async {
  final now = DateTime.now();
  final day = await showDatePicker(
    context: context,
    initialDate: now.subtract(const Duration(days: 1)),
    firstDate: DateTime(2020),
    lastDate: now,
  );
  if (day == null || !context.mounted) return;
  await openWebLink(
    context,
    ref,
    serverId,
    WebLink.archive(day, channel: channel),
    title: title ?? AppLocalizations.of(context).webArchive,
  );
}

class WebToolsPage extends ConsumerWidget {
  const WebToolsPage({super.key, required this.serverId});
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    // Revision 10: these two are native screens in the Radio tab.
    final features = ref.watch(serverFeaturesProvider(serverId)).value ?? const <String>{};
    final nativeAnalyzers = features.contains(analyzersWriteFeature);
    final nativeObserver = features.contains(observerFeature);
    // T30: in the Contacts menu.
    final nativeCleanup = owner && features.contains(contactsCleanupFeature);
    Widget header(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(t.toUpperCase(), style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
    );
    Widget tile(IconData icon, String title, String subtitle, WebLink link) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: () => openWebLink(context, ref, serverId, link, title: title),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.webToolsTitle)),
      body: ListView(
        children: [
          tile(Icons.analytics_outlined, l10n.webPathAnalyzer, l10n.webPathAnalyzerHint, WebLink.analyzer()),
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(l10n.webArchive),
            subtitle: Text(l10n.webArchiveHint),
            onTap: () => openArchive(context, ref, serverId),
          ),
          if (!nativeCleanup)
            tile(
              Icons.cleaning_services_outlined,
              l10n.webContactCleanup,
              l10n.webContactCleanupHint,
              WebLink.contactCleanup,
            ),
          if (!nativeAnalyzers)
            tile(Icons.link, l10n.webAnalyzerTemplates, l10n.webAnalyzerTemplatesHint, WebLink.analyzerTemplates),
          if (owner) ...[
            header(l10n.webServerSection),
            if (!nativeObserver) tile(Icons.cloud_upload_outlined, l10n.webObserver, l10n.webObserverHint, WebLink.observer),
            tile(Icons.troubleshoot, l10n.webDiagnostics, l10n.webDiagnosticsHint, WebLink.diagnostics),
            tile(Icons.receipt_long_outlined, l10n.webSystemLog, l10n.webSystemLogHint, WebLink.systemLog),
            tile(Icons.terminal, l10n.webConsole, l10n.webConsoleHint, WebLink.console),
            tile(Icons.backup_outlined, l10n.webBackups, l10n.webBackupsHint, WebLink.backups),
            tile(Icons.system_update_alt, l10n.webUpdater, l10n.webUpdaterHint, WebLink.updater),
          ],
          const Divider(),
          tile(Icons.public, l10n.openWebUi, l10n.webFullHint, WebLink.home),
        ],
      ),
    );
  }
}
