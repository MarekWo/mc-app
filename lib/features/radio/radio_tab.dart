// The "Radio" tab: the own radio, repeaters and the mesh tools.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../direct/ui/library_page.dart';
import '../notifications/notify_profiles_page.dart';
import 'regions_page.dart';
import '../webui/open_web_ui.dart';
import '../webui/web_links.dart';
import '../webui/web_tools_page.dart';
import 'analyzers_page.dart';
import 'discover_page.dart';
import 'message_settings_page.dart';
import 'observer_page.dart';
import 'op_runner.dart';
import 'packet_log_page.dart';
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
    // Revision 10 servers have them natively; older ones in the web UI.
    final caps = ref.watch(capabilitiesProvider(serverId)).value ?? Capabilities.unknown;
    final hybrid = ref.watch(webUiSupportProvider(serverId)).value?.hybrid ?? false;
    final nativeObserver = caps.has(Cap.observer);
    final nativeAnalyzers = caps.has(Cap.analyzersWrite);
    // What a radio of the phone's own cannot do yet is not listed.
    final now = capabilitiesNow(ref, serverId);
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
          if (!now.lacks(Cap.repeaters))
            ListTile(
              leading: const Icon(Icons.cell_tower),
              title: Text(l10n.repeatersTitle),
              subtitle: Text(l10n.repeatersSubtitle),
              enabled: owner,
              onTap: () => push(RepeatersPage(serverId: serverId)),
            ),
          if (!now.lacks(Cap.probes))
            ListTile(
              leading: const Icon(Icons.route),
              title: Text(l10n.traceTitle),
              subtitle: Text(l10n.traceSubtitle),
              enabled: owner,
              onTap: () => push(TracePage(serverId: serverId)),
            ),
          if (!now.lacks(Cap.probes))
            ListTile(
              leading: const Icon(Icons.radar),
              title: Text(l10n.discoverTitle),
              subtitle: Text(l10n.discoverSubtitle),
              enabled: owner,
              onTap: () => push(DiscoverPage(serverId: serverId)),
            ),
          if (now.has(Cap.packetLog))
            ListTile(
              leading: const Icon(Icons.graphic_eq),
              title: Text(l10n.packetsTitle),
              subtitle: Text(l10n.packetsSubtitle),
              onTap: () => push(PacketLogPage(deviceId: serverId)),
            ),
          // DM retries (T24), today in the web UI's Settings > Messages.
          if (!now.lacks(Cap.dmRetrySettings))
            ListTile(
              leading: const Icon(Icons.forward_to_inbox_outlined),
              title: Text(l10n.messageSettingsTitle),
              subtitle: Text(isRadioNow(ref, serverId) ? l10n.messageSettingsSubtitleRadio : l10n.messageSettingsSubtitle),
              enabled: owner,
              onTap: () => push(MessageSettingsPage(serverId: serverId)),
            ),
          if (nativeObserver || hybrid)
            ListTile(
              leading: const Icon(Icons.cloud_upload_outlined),
              title: Text(l10n.observerTitle),
              subtitle: Text(l10n.observerSubtitle),
              enabled: owner,
              onTap: () => nativeObserver
                  ? push(ObserverPage(serverId: serverId))
                  : openWebLink(context, ref, serverId, WebLink.observer, title: l10n.observerTitle),
            ),
          if (nativeAnalyzers || hybrid)
            ListTile(
              leading: const Icon(Icons.analytics_outlined),
              title: Text(l10n.analyzersTitle),
              subtitle: Text(l10n.analyzersSubtitle),
              onTap: () => nativeAnalyzers
                  ? push(AnalyzersPage(serverId: serverId))
                  : openWebLink(context, ref, serverId, WebLink.analyzerTemplates, title: l10n.analyzersTitle),
            ),
          // Settings the phone keeps for its own radios, together.
          if (isRadioNow(ref, serverId)) ...[
            ListTile(
              leading: const Icon(Icons.filter_alt_outlined),
              title: Text(l10n.notifyProfilesTitle),
              subtitle: Text(l10n.notifyProfilesSubtitle),
              onTap: () => push(NotifyProfilesPage(serverId: serverId)),
            ),
            ListTile(
              leading: const Icon(Icons.public),
              title: Text(l10n.libraryRegions),
              subtitle: Text(l10n.regionsSubtitle),
              onTap: () => push(RegionsPage(deviceId: serverId)),
            ),
          ],
          // Nothing to take from without a paired server.
          if (isRadioNow(ref, serverId) && (ref.watch(configProvider).value?.servers.isNotEmpty ?? false))
            ListTile(
              leading: const Icon(Icons.cloud_download_outlined),
              title: Text(l10n.libraryTitle),
              subtitle: Text(l10n.librarySubtitle),
              onTap: () => push(LibraryPage(deviceId: serverId)),
            ),
          if (server != null) const Divider(),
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
