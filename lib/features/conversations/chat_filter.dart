// The chats list's filter (beta.14 notes): kind, unread, favourites, and the
// order, in a bottom sheet behind a filter icon (as on the contacts list).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';

class ChatFilter {
  const ChatFilter({this.kind, this.unreadOnly = false, this.favouritesOnly = false});

  /// Only this kind; null: every kind.
  final ConversationKind? kind;
  final bool unreadOnly;
  final bool favouritesOnly;

  bool get active => kind != null || unreadOnly || favouritesOnly;

  /// [favourite]: whether a chat counts as a favourite (see [isFavouriteChat]).
  bool matches(ConversationSummary c, {bool Function(ConversationSummary)? favourite}) {
    if (kind != null && c.kind != kind) return false;
    if (unreadOnly && c.unreadCount <= 0) return false;
    if (favouritesOnly && !(favourite ?? (x) => x.favorite)(c)) return false;
    return true;
  }

  ChatFilter copyWith({ConversationKind? kind, bool clearKind = false, bool? unreadOnly, bool? favouritesOnly}) =>
      ChatFilter(
        kind: clearKind ? null : (kind ?? this.kind),
        unreadOnly: unreadOnly ?? this.unreadOnly,
        favouritesOnly: favouritesOnly ?? this.favouritesOnly,
      );
}

/// A favourite chat: a channel the server marks so, or a direct chat with a
/// favourite contact or room server (the server marks neither; [favouriteKeys] are
/// the favourite contacts' public keys, lower case).
bool isFavouriteChat(ConversationSummary c, Set<String> favouriteKeys) =>
    c.favorite ||
    (c.kind != ConversationKind.channel && c.id.startsWith('d:') && favouriteKeys.contains(c.id.substring(2).toLowerCase()));

/// The filter icon of the chats list, marked while a filter is on.
class ChatFilterButton extends ConsumerWidget {
  const ChatFilterButton({super.key, required this.serverId, required this.filter, required this.onChanged});
  final String serverId;
  final ChatFilter filter;
  final ValueChanged<ChatFilter> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.filterTitle,
      icon: Badge(
        isLabelVisible: filter.active,
        smallSize: 8,
        child: Icon(filter.active ? Icons.filter_alt : Icons.filter_alt_outlined),
      ),
      onPressed: () => showChatFilter(context, serverId, filter, onChanged),
    );
  }
}

/// Unread, favourites, kind and order; every change applies at once. The
/// order is kept in the app's settings, the filter only while the app runs.
Future<void> showChatFilter(
    BuildContext context, String serverId, ChatFilter initial, ValueChanged<ChatFilter> onChanged) {
  var f = initial;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (c) => Consumer(builder: (c, ref, _) {
      final sort = ref.watch(configProvider).value?.chatSort ?? 'recent';
      final unread = (ref.watch(conversationsProvider(serverId)).value ?? const <ConversationSummary>[])
          .where((x) => x.unreadCount > 0)
          .length;
      return StatefulBuilder(builder: (c, set) {
        final l10n = AppLocalizations.of(c);
        final theme = Theme.of(c);
        void apply(ChatFilter n) {
          set(() => f = n);
          onChanged(n);
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(l10n.filterTitle, style: theme.textTheme.titleLarge)),
                TextButton(
                  onPressed: f.active ? () => apply(const ChatFilter()) : null,
                  child: Text(l10n.filterClear),
                ),
              ]),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.mark_chat_unread_outlined),
                title: Text(unread > 0 ? '${l10n.chatFilterUnread} ($unread)' : l10n.chatFilterUnread),
                value: f.unreadOnly,
                onChanged: (v) => apply(f.copyWith(unreadOnly: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.star),
                title: Text(l10n.filterFavourites),
                value: f.favouritesOnly,
                onChanged: (v) => apply(f.copyWith(favouritesOnly: v)),
              ),
              const SizedBox(height: 4),
              Text(l10n.chatFilterKind, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                ChoiceChip(
                  label: Text(l10n.filterAllTypes),
                  selected: f.kind == null,
                  onSelected: (_) => apply(f.copyWith(clearKind: true)),
                ),
                for (final (k, icon, label) in [
                  (ConversationKind.direct, Icons.person, l10n.chatFilterDirect),
                  (ConversationKind.channel, Icons.tag, l10n.chatFilterChannels),
                  (ConversationKind.room, Icons.forum, l10n.chatFilterRooms),
                ])
                  ChoiceChip(
                    avatar: Icon(icon, size: 18),
                    label: Text(label),
                    selected: f.kind == k,
                    onSelected: (_) => apply(f.copyWith(kind: k)),
                  ),
              ]),
              const SizedBox(height: 12),
              Text(l10n.chatSort, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'recent', label: Text(l10n.chatSortNewest)),
                  ButtonSegment(value: 'name', label: Text(l10n.chatSortName)),
                ],
                showSelectedIcon: false,
                selected: {sort},
                onSelectionChanged: (v) => ref.read(configProvider.notifier).setChatSort(v.first),
              ),
            ]),
          ),
        );
      });
    }),
  );
}
