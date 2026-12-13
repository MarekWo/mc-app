// Actions of the chats list that need no open conversation: mark read (one
// chat by swipe, or every chat the list shows), testing week T2/T3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';

/// The chats of [shown] with something unread: what "Mark all as read" clears.
List<ConversationSummary> unreadChats(List<ConversationSummary> shown) =>
    [for (final c in shown) if (c.unreadCount > 0) c];

/// Where a chat's read marker goes: its newest message as this phone knows
/// it (server clock; a message the phone has not seen yet stays unread), or
/// now, which the server clamps to its newest message.
int readTarget(ConversationSummary c, {DateTime? now}) =>
    c.lastTs ?? (now ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;

/// Marks [chats] read, one request each, in order. Returns how many failed
/// and the first error.
Future<(int failed, Object? error)> markChatsRead(MeshBackend backend, List<ConversationSummary> chats) async {
  var failed = 0;
  Object? first;
  for (final c in chats) {
    try {
      await backend.markReadAt(c.id, readTarget(c));
    } catch (e) {
      failed++;
      first ??= e;
    }
  }
  return (failed, first);
}

/// "Mark all as read" of the chats list: asks first, then clears the unread
/// chats of [shown] (the list as it is on screen, filter included).
Future<void> confirmMarkAllRead(
    BuildContext context, WidgetRef ref, String serverId, List<ConversationSummary> shown) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final targets = unreadChats(shown);
  if (targets.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.chatsNothingUnread)));
    return;
  }
  final ok = await confirm(
      context, l10n.chatsMarkAllReadTitle, l10n.chatsMarkAllReadBody(targets.length), l10n.chatMarkRead);
  if (!ok || !context.mounted) return;
  final MeshBackend backend;
  try {
    backend = await ref.read(backendProvider(serverId).future);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    return;
  }
  final (failed, error) = await markChatsRead(backend, targets);
  messenger.showSnackBar(SnackBar(
    content: Text(failed == 0
        ? l10n.chatsMarkedRead(targets.length)
        : l10n.chatsMarkReadFailed(failed, targets.length, actionErrorText(l10n, error!))),
  ));
}

/// Marks one chat read (the swipe on the chats list); errors in a snack bar.
Future<void> markChatRead(BuildContext context, WidgetRef ref, String serverId, ConversationSummary c) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final backend = await ref.read(backendProvider(serverId).future);
    await backend.markReadAt(c.id, readTarget(c));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
  }
}
