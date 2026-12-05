import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../l10n/app_localizations.dart';
import '../conversations/conversations_page.dart';
import '../settings/settings_page.dart';
import 'add_server_page.dart';
import 'server_config.dart';

class ServersPage extends ConsumerWidget {
  const ServersPage({super.key});

  static Future<void> addServer(BuildContext context, {ServerConfig? replace}) async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => AddServerPage(replace: replace)),
    );
    if (id != null && context.mounted) {
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ConversationsPage(serverId: id),
      ));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(configProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.serversTitle),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addServer(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addServer),
      ),
      body: config.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (cfg) {
          if (cfg.servers.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.noServersYet, textAlign: TextAlign.center),
              ),
            );
          }
          return ListView(children: [
            for (final s in cfg.servers)
              ListTile(
                leading: Icon(s.authRevoked ? Icons.link_off : Icons.dns),
                title: Text(s.name),
                subtitle: Text([
                  Uri.parse(s.baseUrl).host,
                  if (s.role == 'viewer') l10n.roleViewer,
                ].join(' · ')),
                onTap: () => s.authRevoked
                    ? addServer(context, replace: s)
                    : Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => ConversationsPage(serverId: s.id),
                      )),
              ),
          ]);
        },
      ),
    );
  }
}
