import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../l10n/app_localizations.dart';
import '../direct/direct_mode.dart';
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
    // Servers and radios side by side; without direct mode the servers alone.
    final direct = directModeBuilt && (config.value?.directMode ?? false);
    final links = direct ? ref.watch(serviceLinksProvider).value : null;
    final offers = ref.watch(wrapperOffersProvider).value ?? const <WrapperServer>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(direct ? l10n.appTitle : l10n.serversTitle),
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
      floatingActionButton: direct
          ? null
          : FloatingActionButton.extended(
              onPressed: () => addServer(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addServer),
            ),
      bottomNavigationBar:
          direct ? StartButtons(onServer: () => addServer(context), onDevice: () => addDevice(context, ref)) : null,
      body: config.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (cfg) => ListView(children: [
          if (offers.isNotEmpty) _WrapperOffer(offers: offers),
          if (direct && cfg.servers.isEmpty && cfg.devices.isEmpty && offers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(l10n.startEmpty, textAlign: TextAlign.center),
            ),
          if (direct && cfg.servers.isNotEmpty) StartSectionHeader(l10n.serversTitle),
          if (!direct && cfg.servers.isEmpty && offers.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(l10n.noServersYet, textAlign: TextAlign.center),
            ),
          for (final s in cfg.servers)
            ListTile(
              leading: Icon(s.webOnly
                  ? Icons.public
                  : s.authRevoked
                      ? Icons.link_off
                      : Icons.dns),
              title: Text(s.name),
              subtitle: Text([
                Uri.parse(s.baseUrl).host,
                if (s.webOnly) l10n.legacyServerSubtitle(s.legacyVersion ?? '2.x'),
                if (s.demo) l10n.demoBadge,
                if (s.role == 'viewer') l10n.roleViewer,
                // Known only while the background service keeps the link.
                if (links?[s.id] case final state? when cfg.notificationsEnabled && s.active)
                  state == 'live' ? l10n.statusLive : l10n.statusConnecting,
              ].join(' · ')),
              trailing: PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'rename') renameServer(context, ref, s);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'rename',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(l10n.renameServer),
                    ),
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
          if (direct && cfg.devices.isNotEmpty) ...[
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
