// The "Radio" tab: the own radio, repeaters and the mesh tools.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../webui/web_tools_page.dart';
import 'discover_page.dart';
import 'op_runner.dart';
import 'probe_pages.dart';
import 'radio_page.dart';
import 'radio_providers.dart';
import 'repeaters_page.dart';

class RadioTab extends ConsumerWidget {
  const RadioTab({super.key, required this.serverId});
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final role = ref.watch(roleProvider(serverId)).value;
    final owner = role == DeviceRole.owner;
    final details = owner ? ref.watch(radioDetailsProvider(serverId)) : null;
    final stats = owner ? ref.watch(radioStatsProvider(serverId)).value : null;
    final server = ref.watch(configProvider).value?.server(serverId);
    void push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    final r = details?.value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabRadio)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(radioDetailsProvider(serverId));
          ref.invalidate(radioStatsProvider(serverId));
        },
        child: ListView(children: [
          if (role == DeviceRole.viewer)
            Padding(padding: const EdgeInsets.all(16), child: Text(l10n.radioViewerHint)),
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: Icon(Icons.router, color: r?.connected == true ? Theme.of(context).colorScheme.primary : null),
              title: Text(r?.name ?? (details?.isLoading == true ? '…' : l10n.radioTitle)),
              subtitle: Text(r == null
                  ? (details?.hasError == true ? actionErrorTextShort(l10n) : '')
                  : [
                      r.connected ? l10n.radioConnected : l10n.radioNotConnectedShort,
                      if (stats?.batteryMv != null) voltsText(stats!.batteryMv),
                      if (r.params != null) r.params!.label,
                    ].join(' · ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: owner ? () => push(RadioPage(serverId: serverId)) : null,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cell_tower),
            title: Text(l10n.repeatersTitle),
            subtitle: Text(l10n.repeatersSubtitle),
            enabled: owner,
            onTap: () => push(RepeatersPage(serverId: serverId)),
          ),
          ListTile(
            leading: const Icon(Icons.route),
            title: Text(l10n.traceTitle),
            subtitle: Text(l10n.traceSubtitle),
            enabled: owner,
            onTap: () => push(TracePage(serverId: serverId)),
          ),
          ListTile(
            leading: const Icon(Icons.radar),
            title: Text(l10n.discoverTitle),
            subtitle: Text(l10n.discoverSubtitle),
            enabled: owner,
            onTap: () => push(DiscoverPage(serverId: serverId)),
          ),
          const Divider(),
          if (server != null)
            ListTile(
              leading: const Icon(Icons.public),
              title: Text((ref.watch(webUiSupportProvider(serverId)).value?.hybrid ?? false)
                  ? l10n.webToolsTitle
                  : l10n.openWebUi),
              subtitle: Text(l10n.radioWebUiHint),
              onTap: () => openWebTools(context, ref, serverId),
            ),
        ]),
      ),
    );
  }
}

String actionErrorTextShort(AppLocalizations l10n) => l10n.radioLoadFailed;
