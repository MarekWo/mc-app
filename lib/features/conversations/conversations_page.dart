import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/battery_banner.dart';
import '../servers/rename_server.dart';
import '../servers/servers_page.dart';
import '../webui/open_web_ui.dart';
import 'conversation_title.dart';
import 'messages_page.dart';

/// Channels and direct conversations of one server, with unread counts.
class ConversationsPage extends ConsumerWidget {
  const ConversationsPage({super.key, required this.serverId});

  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final server = ref.watch(configProvider).value?.server(serverId);
    final convs = ref.watch(conversationsProvider(serverId));
    final status = ref.watch(statusProvider(serverId)).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(server?.name ?? ''),
        actions: [
          if (server != null)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'web') openWebUi(context, ref, server);
                if (v == 'rename') renameServer(context, ref, server);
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
                PopupMenuItem(
                  value: 'web',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.public),
                    title: Text(l10n.openWebUi),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Column(children: [
        if (status != null) _StatusBar(status: status, serverId: serverId),
        const BatteryBanner(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async =>
                (await ref.read(backendProvider(serverId).future)).refresh(),
            child: convs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ListView(children: [ListTile(title: Text('$e'))]),
              data: (list) => list.isEmpty
                  ? ListView(children: [
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(l10n.noConversations, textAlign: TextAlign.center),
                      ),
                    ])
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => _ConversationTile(serverId: serverId, c: list[i]),
                    ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _StatusBar extends ConsumerWidget {
  const _StatusBar({required this.status, required this.serverId});

  final BackendStatus status;
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    if (status.link == LinkState.authRevoked) {
      final server = ref.watch(configProvider).value?.server(serverId);
      return MaterialBanner(
        content: Text(l10n.statusRevoked),
        backgroundColor: scheme.errorContainer,
        actions: [
          TextButton(
            onPressed: server == null
                ? null
                : () => ServersPage.addServer(context, replace: server),
            child: Text(l10n.pairButton),
          ),
        ],
      );
    }
    final text = switch (status.link) {
      LinkState.live => l10n.statusLive,
      LinkState.connecting => l10n.statusConnecting,
      _ => l10n.statusOffline,
    };
    final err = status.lastSyncError;
    return Container(
      width: double.infinity,
      color: status.link == LinkState.live ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(children: [
        if (status.syncing)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        Expanded(
          child: Text(
            err == null ? text : '$text · ${l10n.syncFailed(err)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ]),
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({required this.serverId, required this.c});

  final String serverId;
  final ConversationSummary c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(draftsProvider(serverId)).value?[c.id];
    final icon = switch (c.kind) {
      ConversationKind.channel => Icons.tag,
      ConversationKind.direct => Icons.person,
      ConversationKind.room => Icons.forum,
      ConversationKind.unknown => Icons.chat_bubble_outline,
    };
    final preview = [
      if (c.lastSender != null) '${c.lastSender}: ',
      // @[name] as name (the web UI's makeChannelPreview).
      (c.lastText ?? '').replaceAllMapped(RegExp(r'@\[([^\]]+)\]'), (m) => m[1]!),
    ].join();
    final unread = c.unreadCount;
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: c.muted ? scheme.outline : null),
      title: Text(conversationTitle(AppLocalizations.of(context), c),
          maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: draft == null
          ? Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis)
          : Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: '${AppLocalizations.of(context).draftLabel}: ',
                    style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600)),
                TextSpan(text: draft.replaceAll(RegExp(r'\s+'), ' ')),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (c.lastTs != null)
            Text(_when(context, c.lastTs!), style: Theme.of(context).textTheme.bodySmall),
          if (unread > 0)
            Badge(
              label: Text('$unread'),
              backgroundColor: c.attentionCount > 0 ? scheme.primary : scheme.outline,
            ),
        ],
      ),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => MessagesPage(serverId: serverId, conversationId: c.id),
      )),
    );
  }

  static String _when(BuildContext context, int ts) {
    final t = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sameDay = t.year == now.year && t.month == now.month && t.day == now.day;
    return sameDay ? DateFormat.Hm(locale).format(t) : DateFormat.MMMd(locale).format(t);
  }
}
