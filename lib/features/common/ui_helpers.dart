import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../direct/link_trouble.dart';

IconData nodeIcon(NodeType t) => switch (t) {
      NodeType.chat => Icons.person,
      NodeType.repeater => Icons.cell_tower,
      NodeType.room => Icons.forum,
      NodeType.sensor => Icons.sensors,
      NodeType.unknown => Icons.help_outline,
    };

/// The padding of a page's list, with room for Android's navigation bar: a list
/// given a padding no longer adds that by itself.
EdgeInsets listPadding(BuildContext context, EdgeInsets padding) =>
    padding.copyWith(bottom: padding.bottom + MediaQuery.paddingOf(context).bottom);

String nodeTypeLabel(AppLocalizations l10n, NodeType t) => switch (t) {
      NodeType.chat => l10n.typeChat,
      NodeType.repeater => l10n.typeRepeater,
      NodeType.room => l10n.typeRoom,
      NodeType.sensor => l10n.typeSensor,
      NodeType.unknown => l10n.typeUnknown,
    };

/// "5 min ago", "3 h ago", "2 d ago" from unix seconds.
String agoText(AppLocalizations l10n, int? ts, {DateTime? now}) {
  if (ts == null || ts <= 0) return l10n.neverHeard;
  final d = (now ?? DateTime.now()).difference(DateTime.fromMillisecondsSinceEpoch(ts * 1000));
  // A node's own clock (adverts) can be far ahead.
  if (d.inMinutes < -10) return l10n.clockAhead;
  if (d.inMinutes < 1) return l10n.agoNow;
  if (d.inHours < 1) return l10n.agoMinutes(d.inMinutes);
  if (d.inDays < 1) return l10n.agoHours(d.inHours);
  return l10n.agoDays(d.inDays);
}

/// "direct", "flood" or "2 hops: a1,b2".
String pathText(AppLocalizations l10n, Contact c) {
  final p = c.path;
  if (!c.onDevice) return l10n.pathNotOnRadio;
  if (p == null) return l10n.pathFlood;
  if (p.isEmpty) return l10n.pathDirect;
  return l10n.pathHops(c.hops ?? 0, c.pathLabel ?? p);
}

/// The message for a failed write.
String actionErrorText(AppLocalizations l10n, Object e) {
  if (e is! ActionFailed) return l10n.actionFailed('$e');
  final known = linkTroubleText(l10n, e.code) ?? switch (e.code) {
    'RadioTimeout' || 'radio_timeout' => l10n.errRadioTimeout,
    'contacts_full' => l10n.errContactsFull,
    'contact_exists' => l10n.errContactExists,
    'own_key' => l10n.errOwnKey,
    'protected' => l10n.errProtected,
    'not_on_device' => l10n.errNotOnDevice,
    'contact_hidden' => l10n.errContactHidden,
    'radio_changed' => l10n.errRadioChanged,
    'not_connected' || 'NotConnected' => l10n.errNotConnected,
    'radio_offline' => l10n.errRadioOffline,
    'not_supported' => l10n.errNotSupported,
    'forbidden' => l10n.errForbidden,
    // Codes only a direct connection to a radio gives.
    'invalid_advert' => l10n.errInvalidAdvert,
    'no_advert' => l10n.errNoAdvert,
    'invalid_input' => l10n.errInvalidInput,
    'key_disabled' => l10n.errKeyDisabled,
    'invalid_key' => l10n.errInvalidKey,
    'key_unsure' => l10n.errKeyUnsure,
    'not_wiped' => l10n.errNotWiped,
    'refused_by_radio' => l10n.errRadioRefused,
    'no_path' => l10n.errNoPath,
    'answer_open' => l10n.errAnswerOpen,
    'region_load' => l10n.errRegionLoad,
    'bad_answer' || 'unexpected_reply' => l10n.errBadAnswer,
    'flood_unsure' => l10n.errFloodUnsure,
    'login_refused' => l10n.errLoginRefused,
    'not_known' => l10n.errNotKnown,
    'duplicate_path' => l10n.errDuplicatePath,
    'too_many_paths' => l10n.errTooManyPaths,
    'phone_clock' => l10n.errPhoneClock,
    'region_exists' => l10n.errRegionExists,
    'region_in_use' => l10n.errRegionInUse,
    'region_default' => l10n.errRegionDefault,
    'radio_starting' => l10n.errRadioStarting,
    'app_internal' => l10n.errAppInternal,
    'library_stale' => l10n.libraryStale,
    'from_server' => l10n.libraryReadOnly,
    'broker_changed' => l10n.observerBrokerChanged,
    'channel_key_missing' => l10n.channelKeyMissing,
    'RadioBusy' || 'radio_busy' || 'busy' => l10n.errRadioBusy,
    'unreachable' || 'timeout' || 'network' => l10n.errOffline,
    _ => null,
  };
  final text = known ?? l10n.actionFailed(e.code);
  return withMaybeDone(l10n, e, text);
}

/// [text] of a failure, and that it may have been done all the same, when so.
String withMaybeDone(AppLocalizations l10n, Object? e, String text) {
  if (e is! ActionFailed || !e.maybeDone || text.contains(l10n.maybeDone)) return text;
  return '$text${RegExp(r'[.!?…]$').hasMatch(text) ? '' : '.'} ${l10n.maybeDone}';
}

/// Runs [action], shows [done] or the error in a snack bar. Returns whether it worked.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? done}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    return false;
  }
}

Future<void> copyText(BuildContext context, String text) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: text));
  messenger.showSnackBar(SnackBar(content: Text(l10n.copied)));
}

Future<bool> confirm(BuildContext context, String title, String body, String ok) async {
  final l10n = AppLocalizations.of(context);
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok)),
      ],
    ),
  );
  return r ?? false;
}

/// The title of a tool of one node: the tool's name over the node's, so a
/// long node name cannot push the tool's name out of a one-line title.
Widget toolTitle(BuildContext context, String tool, String node) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(tool, maxLines: 1, overflow: TextOverflow.ellipsis),
      Text(node, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
    ]);

/// The app's one way to an explanation (Marek, 2026-12-15: as little text on
/// the screens as possible): an (i) next to the thing; a tap shows [message]
/// in a bubble, a tap anywhere hides it. [attention]: the icon in the error
/// colour, when the text says something is not right.
class InfoHint extends StatelessWidget {
  const InfoHint(this.message, {super.key, this.attention = false});
  final String message;
  final bool attention;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 30),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(12),
      preferBelow: true,
      textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
      decoration: BoxDecoration(color: scheme.inverseSurface, borderRadius: BorderRadius.circular(8)),
      child: Semantics(
        button: true,
        label: AppLocalizations.of(context).moreInfo,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.info_outline,
            size: 20,
            color: attention ? scheme.error : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
