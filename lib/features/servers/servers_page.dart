import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../l10n/app_localizations.dart';
import '../common/status_colors.dart';
import '../direct/radio_phone.dart' show serviceLinksProvider;
import '../direct/ui/device_actions.dart';
import '../direct/ui/device_section.dart';
import '../home/server_home_page.dart';
import '../settings/settings_page.dart';
import '../webui/open_web_ui.dart';
import 'add_server_page.dart';
import 'rename_server.dart';
import 'server_config.dart';
import 'wrapper_import.dart';

class ServersPage extends ConsumerWidget {
  const ServersPage({super.key});

  static Future<void> addServer(BuildContext context,
      {ServerConfig? replace, WrapperServer? prefill}) async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => AddServerPage(replace: replace, prefill: prefill)),
    );
    if (id != null && context.mounted) {
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ServerHomePage(serverId: id),
      ));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(configProvider);
    final links = ref.watch(serviceLinksProvider).value;
    final offers = ref.watch(wrapperOffersProvider).value ?? const <WrapperServer>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      bottomNavigationBar: StartButtons(onServer: () => addServer(context), onDevice: () => addDevice(context, ref)),
      body: config.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (cfg) => ListView(children: [
          if (offers.isNotEmpty) _WrapperOffer(offers: offers),
          if (cfg.servers.isEmpty && cfg.devices.isEmpty && offers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(l10n.startEmpty, textAlign: TextAlign.center),
            ),
          if (cfg.servers.isNotEmpty) StartSectionHeader(l10n.serversTitle),
          for (final s in cfg.servers)
            ListTile(
              leading: Icon(s.webOnly
                  ? Icons.public
                  : s.authRevoked
                      ? Icons.link_off
                      : Icons.dns),
              title: StartTileTitle(s.name,
                  muted: s.muted, attention: s.active && !s.webOnly ? ref.watch(attentionProvider(s.id)) : 0),
              contentPadding: startTilePadding,
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text([
                  Uri.parse(s.baseUrl).host,
                  if (s.webOnly) l10n.legacyServerSubtitle(s.legacyVersion ?? '2.x'),
                  if (s.demo) l10n.demoBadge,
                  if (s.role == 'viewer') l10n.roleViewer,
                ].join(' · ')),
                // Known only while the background service keeps the link; one
                // that ended for good (WsState) is not "connecting".
                if (links?[s.id] case final state?
                    when cfg.notificationsEnabled && s.active && !const {'replaced', 'stopped', 'authRevoked'}.contains(state))
                  state == 'live'
                      ? LinkLine(text: l10n.statusLive, dot: statusGreen)
                      : LinkLine(text: l10n.statusConnecting, dot: statusAmber),
              ]),
              trailing: PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'rename') renameServer(context, ref, s);
                  if (v == 'mute') ref.read(configProvider.notifier).setMuted(s.id, !s.muted);
                },
                itemBuilder: (_) => [
                  for (final (v, icon, text) in [
                    // An old server has no alerts to mute.
                    if (!s.webOnly) muteEntry(l10n, s.muted),
                    ('rename', Icons.edit_outlined, l10n.renameServer),
                  ])
                    PopupMenuItem(
                      value: v,
                      child: ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(text)),
                    ),
                ],
              ),
              onLongPress: () => renameServer(context, ref, s),
              onTap: () {
                if (s.webOnly) {
                  openWebUi(context, ref, s);
                } else if (s.authRevoked) {
                  addServer(context, replace: s);
                } else {
                  Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => ServerHomePage(serverId: s.id),
                  ));
                }
              },
            ),
          if (cfg.devices.isNotEmpty) ...[
            StartSectionHeader(l10n.devicesSection),
            for (final d in cfg.devices) DeviceTile(key: ValueKey(d.id), device: d),
          ],
        ]),
      ),
    );
  }
}

/// The old WebView app's saved addresses, offered for pairing.
class _WrapperOffer extends ConsumerWidget {
  const _WrapperOffer({required this.offers});
  final List<WrapperServer> offers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ListTile(
            title: Text(l10n.wrapperImportTitle, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(l10n.wrapperImportBody),
          ),
          for (final o in offers)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(Uri.parse(o.baseUrl).host),
              subtitle: Text([
                o.baseUrl,
                if (o.proxyUser != null) l10n.wrapperImportProxy,
              ].join(' · ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await ServersPage.addServer(context, prefill: o);
                ref.invalidate(wrapperOffersProvider);
              },
            ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: () => ref.read(configProvider.notifier).finishWrapperImport(),
                child: Text(l10n.wrapperImportDismiss),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
