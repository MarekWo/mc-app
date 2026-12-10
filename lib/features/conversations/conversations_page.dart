import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/battery_banner.dart';
import '../notifications/notify_profiles_page.dart';
import '../search/search_page.dart';
import '../servers/devices_page.dart';
import '../channels/channel_actions.dart';
import '../servers/rename_server.dart';
import '../servers/servers_page.dart';
import '../webui/web_tools_page.dart';
import 'conversation_title.dart';
import 'messages_page.dart';

/// The chats list as shown: [query] narrows it by the shown name (any
/// case, a leading # not needed); [sort] `name` orders it A-Z (a leading #
/// ignored), else it keeps the newest-first order of [list].
List<ConversationSummary> shownChats(
  List<ConversationSummary> list,
  String query,
  String sort,
  String Function(ConversationSummary) title,
) {
  String key(String s) => s.trim().toLowerCase().replaceFirst(RegExp(r'^#'), '');
  final q = key(query);
  final out = [
    for (final c in list)
      if (q.isEmpty || key(title(c)).contains(q)) c,
  ];
  if (sort == 'name') {
    // Dart's sort is not stable: ties go by id so the order never jumps.
    out.sort((a, b) {
      final n = key(title(a)).compareTo(key(title(b)));
      return n != 0 ? n : a.id.compareTo(b.id);
    });
  }
  return out;
}

/// Channels and direct conversations of one server, with unread counts,
/// search and sort; the owner adds channels here.
class ConversationsPage extends ConsumerStatefulWidget {
  const ConversationsPage({super.key, required this.serverId});

  final String serverId;

  @override
  ConsumerState<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends ConsumerState<ConversationsPage> {
  bool _searching = false;
  final _search = TextEditingController();

  String get serverId => widget.serverId;

  void _push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(configProvider).value;
    final server = cfg?.server(serverId);
    final sort = cfg?.chatSort ?? 'recent';
    final convs = ref.watch(conversationsProvider(serverId));
    final status = ref.watch(statusProvider(serverId)).value;
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final hybrid = ref.watch(webUiSupportProvider(serverId)).value?.hybrid ?? false;
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _search,
                autofocus: true,
                decoration: InputDecoration(hintText: l10n.searchChats, border: InputBorder.none),
                onChanged: (_) => setState(() {}),
              )
            : Text(server?.name ?? ''),
        actions: [
          IconButton(
            tooltip: l10n.searchChats,
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) _search.clear();
            }),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.chatSort,
            icon: const Icon(Icons.sort),
            initialValue: sort,
            onSelected: (v) => ref.read(configProvider.notifier).setChatSort(v),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(value: 'recent', checked: sort == 'recent', child: Text(l10n.chatSortRecent)),
              CheckedPopupMenuItem(value: 'name', checked: sort == 'name', child: Text(l10n.chatSortName)),
            ],
          ),
          if (server != null)
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'web') openWebTools(context, ref, serverId);
                if (v == 'rename') renameServer(context, ref, server);
                if (v == 'search') _push(MessageSearchPage(serverId: serverId));
                if (v == 'profiles') _push(NotifyProfilesPage(serverId: serverId));
                if (v == 'devices') _push(DevicesPage(serverId: serverId));
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'search',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.manage_search),
                    title: Text(l10n.searchMessages),
                  ),
                ),
                PopupMenuItem(
                  value: 'profiles',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.filter_alt_outlined),
                    title: Text(l10n.notifyProfilesTitle),
                  ),
                ),
                if (owner)
                  PopupMenuItem(
                    value: 'devices',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.devices_outlined),
                      title: Text(l10n.devicesTitle),
                    ),
                  ),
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
                    title: Text(hybrid ? l10n.webToolsTitle : l10n.openWebUi),
                  ),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: owner
          ? FloatingActionButton(
              tooltip: l10n.channelAdd,
              onPressed: () => showAddChannelSheet(context, ref, serverId),
              child: const Icon(Icons.add),
            )
          : null,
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
              data: (all) {
                final query = _searching ? _search.text.trim() : '';
                final list = shownChats(all, query, sort, (c) => conversationTitle(l10n, c));
                // While searching chats: the same words in the messages.
                final inMessages = query.isEmpty
                    ? null
                    : ListTile(
                        leading: const Icon(Icons.manage_search),
                        title: Text(l10n.searchMessagesFor(query)),
                        onTap: () => _push(MessageSearchPage(serverId: serverId, initialQuery: query)),
                      );
                if (list.isEmpty) {
                  return ListView(children: [
                    ?inMessages,
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(all.isEmpty ? l10n.noConversations : l10n.noChatMatches, textAlign: TextAlign.center),
                    ),
                  ]);
                }
                final head = inMessages == null ? 0 : 1;
                return ListView.builder(
                  // Room for the "+" over the last row.
                  padding: EdgeInsets.only(bottom: owner ? 88 : 0),
                  itemCount: list.length + head,
                  itemBuilder: (_, i) =>
                      i < head ? inMessages! : _ConversationTile(serverId: serverId, c: list[i - head]),
                );
              },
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
          Row(mainAxisSize: MainAxisSize.min, children: [
            if (c.muted)
              Icon(Icons.notifications_off_outlined, size: 14, color: scheme.outline)
            else if (c.notifyProfile != null && c.kind == ConversationKind.channel)
              Icon(Icons.filter_alt_outlined, size: 14, color: scheme.outline),
            if (c.lastTs != null) ...[
              const SizedBox(width: 4),
              Text(_when(context, c.lastTs!), style: Theme.of(context).textTheme.bodySmall),
            ],
          ]),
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
      onLongPress: c.kind == ConversationKind.channel ? () => openChannelInfo(context, serverId, c.id) : null,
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
