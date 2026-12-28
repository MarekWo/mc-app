import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/battery_banner.dart';
import '../notifications/notify_profiles_page.dart';
import '../radio/op_runner.dart' show voltsText;
import '../search/message_search.dart';
import '../search/search_page.dart';
import '../servers/devices_page.dart';
import '../channels/channel_actions.dart';
import '../channels/channel_info_page.dart' show deleteChannelFromList;
import '../common/status_colors.dart';
import '../common/swipe_tile.dart';
import '../direct/ui/device_page.dart';
import '../direct/ui/device_section.dart';
import '../servers/rename_server.dart';
import '../servers/servers_page.dart';
import '../webui/web_tools_page.dart';
import 'chat_filter.dart';
import 'chat_list_actions.dart';
import 'conversation_title.dart';
import 'messages_page.dart';

export '../common/status_colors.dart';

/// The chats list as shown: [filter] and [query] narrow it, the query by the
/// shown name (any case, a leading # not needed); [sort] `name` orders it A-Z (a leading #
/// ignored), else it keeps the newest-first order of [list].
List<ConversationSummary> shownChats(
  List<ConversationSummary> list,
  String query,
  String sort,
  String Function(ConversationSummary) title, {
  ChatFilter filter = const ChatFilter(),
  bool Function(ConversationSummary)? favourite,
}) {
  String key(String s) => s.trim().toLowerCase().replaceFirst(RegExp(r'^#'), '');
  final q = key(query);
  final out = [
    for (final c in list)
      if (filter.matches(c, favourite: favourite) && (q.isEmpty || key(title(c)).contains(q))) c,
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
  final _scroll = ScrollController();
  ChatFilter _filter = const ChatFilter();

  /// The same words in every chat's messages, while searching.
  late final _messages = MessageSearch(backend: () => ref.read(backendProvider(serverId).future));

  String get serverId => widget.serverId;

  void _push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  void initState() {
    super.initState();
    _messages.addListener(_messagesChanged);
  }

  @override
  void dispose() {
    _messages.dispose();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _messagesChanged() {
    setState(() {});
    // A short page with more behind it: fill the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients && _scroll.position.extentAfter < 300) _messages.more();
    });
  }

  void _toggleSearch() => setState(() {
        _searching = !_searching;
        if (!_searching) {
          _search.clear();
          _messages.type('', now: true);
        }
      });

  void _markAllRead(String sort) {
    final all = ref.read(conversationsProvider(serverId)).value ?? const <ConversationSummary>[];
    confirmMarkAllRead(context, ref, serverId, _shown(all, sort));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(configProvider).value;
    final server = cfg?.server(serverId);
    final device = cfg?.device(serverId);
    final caps = capabilitiesNow(ref, serverId);
    final canSearch = !caps.lacks(Cap.search);
    final sort = cfg?.chatSort ?? 'recent';
    final convs = ref.watch(conversationsProvider(serverId));
    final status = ref.watch(statusProvider(serverId)).value;
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final hybrid = ref.watch(webUiSupportProvider(serverId)).value?.hybrid ?? false;
    final canEdit = owner && !caps.lacks(Cap.channelActions);
    return PopScope(
      // Back closes the search first.
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _searching) _toggleSearch();
      },
      child: Scaffold(
        appBar: AppBar(
          title: _searching
              ? TextField(
                  controller: _search,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                      hintText: canSearch ? l10n.searchChatsAndMessages : l10n.searchChats, border: InputBorder.none),
                  onChanged: (q) {
                    setState(() {});
                    if (canSearch) _messages.type(q);
                  },
                  onSubmitted: canSearch ? (q) => _messages.type(q, now: true) : null,
                )
              : Text(server?.name ?? device?.name ?? ''),
          actions: [
            IconButton(
              tooltip: _searching ? l10n.close : (canSearch ? l10n.searchChatsAndMessages : l10n.searchChats),
              icon: Icon(_searching ? Icons.close : Icons.search),
              onPressed: _toggleSearch,
            ),
            ChatFilterButton(serverId: serverId, filter: _filter, onChanged: (f) => setState(() => _filter = f)),
            if (device != null)
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'device') _push(DevicePage(deviceId: serverId));
                  if (v == 'search') _push(MessageSearchPage(serverId: serverId));
                  if (v == 'profiles') _push(NotifyProfilesPage(serverId: serverId));
                  if (v == 'readAll') _markAllRead(sort);
                },
                itemBuilder: (_) => [
                  for (final (v, icon, text) in [
                    ('readAll', Icons.mark_chat_read_outlined, l10n.chatsMarkAllRead),
                    ('search', Icons.manage_search, l10n.searchMessages),
                    ('profiles', Icons.filter_alt_outlined, l10n.notifyProfilesTitle),
                    ('device', Icons.settings_ethernet, l10n.deviceSettings),
                  ])
                    PopupMenuItem(
                      value: v,
                      child: ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(text)),
                    ),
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
                  if (v == 'readAll') _markAllRead(sort);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'readAll',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.mark_chat_read_outlined),
                      title: Text(l10n.chatsMarkAllRead),
                    ),
                  ),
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
        floatingActionButton: canEdit && !_searching
            ? FloatingActionButton(
                tooltip: l10n.channelAdd,
                onPressed: () => showAddChannelSheet(context, ref, serverId),
                child: const Icon(Icons.add),
              )
            : null,
        body: Column(children: [
          if (status != null && device != null)
            RadioStatusBar(device: device, status: status)
          else if (status != null)
            _StatusBar(status: status, serverId: serverId),
          const BatteryBanner(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => (await ref.read(backendProvider(serverId).future)).refresh(),
              child: convs.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => ListView(children: [ListTile(title: Text('$e'))]),
                data: (all) => _list(context, all, sort, canEdit, canSearch),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  /// The favourite contacts' keys (the build watches the contacts).
  Set<String> _favouriteKeys() => {
        for (final c in ref.read(contactsProvider(serverId)).value ?? const <Contact>[])
          if (c.favourite) c.publicKey.toLowerCase(),
      };

  /// The chats as the list shows them now: filter, search and order.
  List<ConversationSummary> _shown(List<ConversationSummary> all, String sort) {
    final favKeys = _favouriteKeys();
    final query = _searching ? _search.text.trim() : '';
    return shownChats(all, query, sort, (c) => conversationTitle(AppLocalizations.of(context), c),
        filter: _filter, favourite: (c) => isFavouriteChat(c, favKeys));
  }

  Widget _list(BuildContext context, List<ConversationSummary> all, String sort, bool canEdit, bool canSearch) {
    final l10n = AppLocalizations.of(context);
    final query = _searching ? _search.text.trim() : '';
    ref.watch(contactsProvider(serverId));
    final favKeys = _favouriteKeys();
    bool fav(ConversationSummary c) => isFavouriteChat(c, favKeys);
    final list = _shown(all, sort);
    // The order a swipe in a chat follows (T5): the list as it is now.
    final order = [for (final c in list) c.id];
    // The swipe flows run on this page's context and ref: a row is rebuilt
    // or dropped as the list moves while a dialog is open.
    Widget tile(ConversationSummary c) => _ConversationTile(
          key: ValueKey(c.id),
          serverId: serverId,
          c: c,
          favourite: fav(c),
          order: order,
          onRead: c.unreadCount > 0 ? () => markChatRead(this.context, ref, serverId, c) : null,
          canOpenInfo: !lacksNow(ref, serverId, Cap.channelActions),
          onDelete: canEdit && c.kind == ConversationKind.channel
              ? () => deleteChannelFromList(this.context, ref, serverId, c.id)
              : null,
        );
    // Room for the "+" over the last row.
    final bottom = EdgeInsets.only(bottom: canEdit ? 88 : 0);
    if (query.isEmpty) {
      if (list.isEmpty) {
        return ListView(children: [
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(all.isEmpty ? l10n.noConversations : l10n.noChatMatches, textAlign: TextAlign.center),
          ),
        ]);
      }
      return ListView.builder(
        padding: bottom,
        itemCount: list.length,
        // A row keeps its state (an open swipe) when the list reorders.
        findChildIndexCallback: (key) {
          final i = list.indexWhere((c) => ValueKey(c.id) == key);
          return i < 0 ? null : i;
        },
        itemBuilder: (_, i) => tile(list[i]),
      );
    }
    // Searching: the chats whose name matches, then the messages that do
    // (every chat, whatever the filter).
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 300) _messages.more();
        return false;
      },
      child: ListView(controller: _scroll, padding: bottom, children: [
        if (list.isNotEmpty) ...[
          _SectionHeader(l10n.searchSectionChats),
          for (final c in list) tile(c),
        ],
        if (canSearch) ...[
          _SectionHeader(l10n.searchSectionMessages),
          ...searchResultTiles(context, serverId, _messages, {for (final c in all) c.id: c}),
        ],
      ]),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(text, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}

/// How full a lithium battery is at [mv] millivolts, roughly (no load, room
/// temperature): 4.20 V full, 3.30 V empty. [linear]: 3.0 to 4.2 V in a
/// straight line, which reads higher in the middle. Null without a usable reading.
int? batteryPercent(num? mv, {bool linear = false}) {
  if (mv == null || mv < 2500 || mv > 6000) return null;
  if (linear) return ((mv - 3000) / 12).round().clamp(0, 100);
  const curve = [
    (4200, 100), (4150, 95), (4110, 90), (4080, 85), (4020, 80), (3980, 75), (3950, 70), (3910, 65),
    (3870, 60), (3850, 55), (3840, 50), (3820, 45), (3800, 40), (3790, 35), (3770, 30), (3750, 25),
    (3730, 20), (3710, 15), (3690, 10), (3610, 5), (3300, 0),
  ];
  if (mv >= curve.first.$1) return 100;
  for (var i = 1; i < curve.length; i++) {
    final (v1, p1) = curve[i];
    if (mv >= v1) {
      final (v0, p0) = curve[i - 1];
      return (p1 + (p0 - p1) * (mv - v1) / (v0 - v1)).round();
    }
  }
  return 0;
}

/// The battery the chats list shows, in millivolts: only from a reading of the
/// last [maxAge] (`battery_read_at`; a server without it shows none).
num? shownBattery(RadioStatsInfo? s, {DateTime? now, Duration maxAge = const Duration(minutes: 15)}) {
  final at = s?.batteryReadAt;
  if (at == null) return null;
  final t = DateTime.fromMillisecondsSinceEpoch(at * 1000);
  if ((now ?? DateTime.now()).difference(t) > maxAge) return null;
  return batteryPercent(s?.batteryMv) == null ? null : s?.batteryMv;
}

/// The server's last read of the radio's counters (nothing is sent to the
/// radio), read again every 5 minutes while the chats list is on screen.
final chatsBatteryProvider = StreamProvider.autoDispose.family<RadioStatsInfo?, String>((ref, serverId) {
  afterRadioSession(ref, serverId);
  final out = StreamController<RadioStatsInfo?>();
  Future<void> read() async {
    try {
      final b = await ref.read(backendProvider(serverId).future);
      final s = await b.radioStats();
      if (!out.isClosed) out.add(s);
    } catch (_) {
      if (!out.isClosed) out.add(null);
    }
  }

  read();
  final timer = Timer.periodic(const Duration(minutes: 5), (_) => read());
  ref.onDispose(() {
    timer.cancel();
    out.close();
  });
  return out.stream;
});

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
    final (text, dot) = switch (status.link) {
      LinkState.live => (l10n.statusLive, statusGreen),
      LinkState.connecting => (l10n.statusConnecting, statusAmber),
      _ => (l10n.statusOffline, statusRed),
    };
    final err = status.lastSyncError;
    final small = Theme.of(context).textTheme.bodySmall;
    final radio = ref.watch(ownRadioProvider(serverId)).value?.name;
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      width: double.infinity,
      color: status.link == LinkState.live ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
      padding: const EdgeInsets.only(left: 16),
      child: Row(children: [
        Container(
          key: const ValueKey('link-dot'),
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        if (status.syncing)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        // The status keeps its full text (a sync error may wrap); the radio's
        // name takes the rest, at the right edge.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width * 0.6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(err == null ? text : '$text · ${l10n.syncFailed(err)}', style: small),
          ),
        ),
        Expanded(
          child: radio == null || radio.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(radio, style: small, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end),
                ),
        ),
        RadioBattery(serverId: serverId),
      ]),
    );
  }
}

/// The battery of the radio in the line over the chats; nothing when there is
/// nothing to say ([shownBattery]). A tap switches percent and volts.
class RadioBattery extends ConsumerWidget {
  const RadioBattery({super.key, required this.serverId});
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mv = shownBattery(ref.watch(chatsBatteryProvider(serverId)).value);
    if (mv == null) return const SizedBox(width: 16);
    final (linear, volts) = ref.watch(configProvider.select((c) => (c.value?.batteryLinear ?? true, c.value?.batteryVolts ?? false)));
    final small = Theme.of(context).textTheme.bodySmall;
    // The warning follows the charge that is left, however it is counted.
    final left = batteryPercent(mv)!;
    final shown = batteryPercent(mv, linear: linear)!;
    final color = left < 15 ? statusRed : (left < 30 ? statusAmber : small?.color);
    return Tooltip(
      message: AppLocalizations.of(context).batteryUnitHint,
      child: InkWell(
        key: const Key('radio-battery'),
        onTap: () => ref.read(configProvider.notifier).setBatteryVolts(!volts),
        // The tap reaches the edge of the screen and the whole height of the line.
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(left < 15 ? Icons.battery_alert : _batteryIcon(shown), size: 14, color: color),
            Text(volts ? voltsText(mv) : '$shown%', style: small?.copyWith(color: color)),
          ]),
        ),
      ),
    );
  }

  static IconData _batteryIcon(int p) => p < 30
      ? Icons.battery_2_bar
      : p < 60
          ? Icons.battery_4_bar
          : p < 90
              ? Icons.battery_6_bar
              : Icons.battery_full;
}

class _ConversationTile extends ConsumerWidget {
  const _ConversationTile(
      {super.key,
      required this.serverId,
      required this.c,
      this.favourite = false,
      this.order,
      this.onRead,
      this.canOpenInfo = true,
      this.onDelete});

  final String serverId;
  final ConversationSummary c;
  final bool favourite;

  /// A long press opens a channel's page.
  final bool canOpenInfo;

  /// Swipe right: mark read (null: nothing unread).
  final VoidCallback? onRead;

  /// Swipe left: delete the channel (null: not a channel, or not the owner).
  final VoidCallback? onDelete;

  /// The chats as the list shows them: a swipe in the chat opens the next.
  final List<String>? order;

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
    final l10n = AppLocalizations.of(context);
    // Swipe right: read; swipe left: delete the channel (asks first). A
    // direct chat has no swipe left (nothing to delete safely).
    return SwipeTile(
      start: onRead == null
          ? null
          : SwipeAction(
              icon: Icons.mark_chat_read_outlined,
              label: l10n.chatMarkRead,
              color: scheme.primary,
              onPressed: onRead!,
            ),
      end: onDelete == null
          ? null
          : SwipeAction(
              icon: Icons.delete_outline,
              label: l10n.channelDelete,
              color: scheme.error,
              onPressed: onDelete!,
            ),
      child: _tile(context, ref, draft, icon, preview, unread, scheme),
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, String? draft, IconData icon, String preview, int unread,
      ColorScheme scheme) {
    return ListTile(
      leading: Icon(icon, color: c.muted ? scheme.outline : null),
      title: Row(children: [
        Flexible(
          child: Text(conversationTitle(AppLocalizations.of(context), c), maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (favourite)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Icon(Icons.star, size: 16, color: Colors.amber.shade600, semanticLabel: AppLocalizations.of(context).filterFavourites),
          ),
      ]),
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
        builder: (_) => MessagesPage(serverId: serverId, conversationId: c.id, chatOrder: order),
      )),
      onLongPress: canOpenInfo && c.kind == ConversationKind.channel ? () => openChannelInfo(context, serverId, c.id) : null,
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
