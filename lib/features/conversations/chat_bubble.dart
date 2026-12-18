// One message as the web UI lays it out: avatar and name above incoming
// channel messages, the bubble, and under it the status line (SNR, hops,
// copies heard with the hash size, region) or, for own messages, the echo
// badge or the delivery of a direct message.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import 'chat_colors.dart';
import 'chat_format.dart';
import 'message_text.dart';

/// Repeaters heard repeating an own channel message (lazily read; keyed by
/// the echo count so a new echo reads them again).
/// Kept while shown; a failure is not kept (read again when shown again).
final ownEchoesProvider =
    FutureProvider.autoDispose.family<List<EchoInfo>, (String, String, int)>((ref, key) async {
  final backend = await ref.watch(backendProvider(key.$1).future);
  final list = await backend.echoes(key.$2);
  final link = ref.keepAlive();
  // Let go a while after the bubble scrolled away.
  Timer? timer;
  ref.onCancel(() => timer = Timer(const Duration(minutes: 5), link.close));
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());
  return list;
});

/// "14:05", "Yesterday 14:05", "05.12.2026 14:05".
String chatTime(BuildContext context, int tsSeconds, {DateTime? now}) {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toLanguageTag();
  return messageTime(
    tsSeconds,
    now: now ?? DateTime.now(),
    yesterday: l10n.yesterday,
    clock: (d) => DateFormat.Hm(locale).format(d),
    date: (d) => DateFormat.yMd(locale).format(d),
  );
}

class SenderAvatar extends StatelessWidget {
  const SenderAvatar({super.key, required this.name, this.size = 32});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = avatarColor(avatarHue(name));
    final emoji = firstEmoji(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: emoji == null ? color : null,
        border: emoji == null ? null : Border.all(color: color, width: 1.5),
      ),
      child: Text(
        emoji ?? initials(name),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: emoji == null ? size * 0.37 : size * 0.55,
          height: 1,
        ),
      ),
    );
  }
}

class MessageBubble extends ConsumerWidget {
  const MessageBubble({
    super.key,
    required this.serverId,
    required this.m,
    required this.kind,
    required this.onTap,
    this.onDetails,
    this.onRoute,
    this.ownName,
    this.onChannelLink,
    this.onStopRetry,
  });

  final String serverId;
  final ChatMessage m;

  /// Own direct message still being sent: stops its retries (owner).
  final VoidCallback? onStopRetry;
  final ConversationKind kind;
  final VoidCallback onTap;

  /// The message details (without [onRoute]: also a tap on the route).
  final VoidCallback? onDetails;

  /// A tap on the route part of the status line or on the echo badge: the
  /// routes on the map.
  final VoidCallback? onRoute;
  final String? ownName;
  final void Function(String name)? onChannelLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = ChatColors.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final channel = kind == ConversationKind.channel;
    final own = m.own;
    final sender = m.sender;
    final showAvatar = !own && sender != null && kind != ConversationKind.direct;
    final time = chatTime(context, m.ts);

    // Name and time above the bubble.
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 3),
      child: Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        if (own && channel)
          Text(ownName ?? l10n.you, style: small?.copyWith(fontWeight: FontWeight.w600, color: colors.senderOwn)),
        if (!own && sender != null)
          Text(sender, style: small?.copyWith(fontWeight: FontWeight.w600, color: colors.sender)),
        Text(time, style: small?.copyWith(fontSize: 11)),
        if (own && kind != ConversationKind.channel) _DeliveryIcon(m: m),
      ]),
    );

    final body = m.txtType == 3
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.cliCommand, style: small?.copyWith(fontStyle: FontStyle.italic)),
            Text(m.text, style: const TextStyle(fontFamily: 'monospace')),
          ])
        : MessageText(
            text: m.text,
            own: own,
            serverId: serverId,
            channelLinks: channel,
            ownName: ownName,
            onChannelLink: onChannelLink,
            imagePreviews: true,
            onImageLongPress: onTap,
          );

    final footer = <Widget>[
      if (!own) _StatusLine(m: m, channel: channel, onRouteTap: onRoute ?? onDetails),
      // No repeater heard it after the server's checks (T25): in place of
      // the repeater count.
      if (own && channel && m.echoState == 'failed' && (m.echoes ?? 0) == 0)
        _NotHeardBadge(resent: m.autoResent)
      else if (own && channel && (m.echoes ?? 0) > 0)
        _EchoBadge(serverId: serverId, m: m, onTap: onRoute),
      if (own && !channel) _DeliveryLine(m: m, onRouteTap: onRoute),
      if (own && !channel && m.deliveryStatus == 'pending' && onStopRetry != null)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: TextButton.icon(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 28),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onStopRetry,
            icon: const Icon(Icons.stop_circle_outlined, size: 16),
            label: Text(l10n.dmStopRetry, style: const TextStyle(fontSize: 12)),
          ),
        ),
    ];

    final bubble = Material(
      color: own ? scheme.primaryContainer : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onLongPress: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          // Own bubbles sit on the right: their footer (repeater count,
          // delivery line) goes to the right edge too (Marek, beta.9).
          child: Column(
              crossAxisAlignment: own ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
            body,
            ...footer,
          ]),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: own ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showAvatar)
            Padding(
              padding: const EdgeInsets.only(right: 6, top: 2),
              child: SenderAvatar(name: sender),
            ),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
              child: Column(
                crossAxisAlignment: own ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [header, bubble],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// SNR | hops | (copies) hash size | region — incoming messages. Direct
/// messages show the SNR only (the web UI's DM view).
class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.m, required this.channel, this.onRouteTap});
  final ChatMessage m;
  final bool channel;
  final VoidCallback? onRouteTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = ChatColors.of(context);
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.meta, fontSize: 12);
    final facts = <Widget>[];
    Widget fact(IconData? icon, Widget value, String tooltip) => Tooltip(
          message: tooltip,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) Padding(padding: const EdgeInsets.only(right: 3), child: Icon(icon, size: 13, color: colors.meta)),
            value,
          ]),
        );
    final snr = m.snr;
    if (snr != null) facts.add(Text(channel ? 'SNR: ${snr.toStringAsFixed(1)} dB' : 'SNR: ${snr.toStringAsFixed(1)}', style: style));
    if (channel) {
      final hops = m.hops;
      if (hops != null) facts.add(fact(Icons.podcasts, Text('$hops', style: style), l10n.hops(hops)));
      final echoes = m.echoes ?? 0;
      if (echoes > 0) {
        final size = m.hashSize ?? 1;
        final route = fact(
          Icons.alt_route,
          Text.rich(TextSpan(children: [
            if (echoes > 1) TextSpan(text: '($echoes) '),
            TextSpan(
              text: l10n.hashBytesShort(size),
              style: TextStyle(color: colors.hash(size), fontWeight: FontWeight.w600),
            ),
          ]), style: style?.copyWith(decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.dotted)),
          '${l10n.hashBytes(size)} · ${l10n.detailsPaths}',
        );
        facts.add(onRouteTap == null ? route : GestureDetector(onTap: onRouteTap, child: route));
      }
      final region = m.region;
      if (region != null && region.isNotEmpty) facts.add(fact(Icons.place_outlined, Text(region, style: style), l10n.detailsRegion));
    }
    if (facts.isEmpty) return const SizedBox.shrink();
    final children = <Widget>[];
    for (var i = 0; i < facts.length; i++) {
      if (i > 0) children.add(Text(' | ', style: style));
      children.add(facts[i]);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: children),
    );
  }
}

/// "📡 2": how many repeaters were heard repeating an own channel message.
///
/// A new echo changes the provider's key, and the new key has no value until
/// it is read: the badge keeps the last list meanwhile (and on a failed
/// read). Without it the badge went away and came back on every echo, the
/// bubble shrank and grew, and the whole chat above it jumped (T26).
class _EchoBadge extends ConsumerStatefulWidget {
  const _EchoBadge({required this.serverId, required this.m, this.onTap});
  final String serverId;
  final ChatMessage m;
  final VoidCallback? onTap;

  @override
  ConsumerState<_EchoBadge> createState() => _EchoBadgeState();
}

class _EchoBadgeState extends ConsumerState<_EchoBadge> {
  List<EchoInfo>? _last;

  @override
  void didUpdateWidget(_EchoBadge old) {
    super.didUpdateWidget(old);
    if (old.m.id != widget.m.id || old.serverId != widget.serverId) _last = null;
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final onTap = widget.onTap;
    final l10n = AppLocalizations.of(context);
    final colors = ChatColors.of(context);
    final echoes = ref.watch(ownEchoesProvider((widget.serverId, m.id, m.echoes ?? 0))).value ?? _last;
    _last = echoes;
    if (echoes == null) return const SizedBox.shrink();
    final reps = echoRepeaters(echoes, m.hashSize);
    if (reps.isEmpty) return const SizedBox.shrink();
    final badge = Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Tooltip(
        message: l10n.echoRepeaters(reps.length, reps.join(', ')),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: colors.echoBg, borderRadius: BorderRadius.circular(4)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.wifi_tethering, size: 12, color: colors.echo),
            const SizedBox(width: 4),
            // The count only (Marek, 2026-12-07: with 3-byte hashes the list
            // took two lines); the list is in the tooltip and the details.
            Text('${reps.length}', style: TextStyle(fontSize: 11.5, color: colors.echo)),
          ]),
        ),
      ),
    );
    return onTap == null ? badge : GestureDetector(onTap: onTap, child: badge);
  }
}

/// An own channel message no repeater was heard repeating (echo_state
/// failed): the server checked (and resent it once, [resent]) in vain.
class _NotHeardBadge extends StatelessWidget {
  const _NotHeardBadge({required this.resent});
  final bool resent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Tooltip(
        message: resent ? l10n.echoNotHeardResent : l10n.echoNotHeard,
        triggerMode: TooltipTriggerMode.tap,
        child: Container(
          key: const Key('echo-not-heard'),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
          child: Icon(Icons.portable_wifi_off, size: 13, color: color),
        ),
      ),
    );
  }
}

/// ✓ delivered, ✗ failed, a clock while sending, ? without an answer.
class _DeliveryIcon extends StatelessWidget {
  const _DeliveryIcon({required this.m});
  final ChatMessage m;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = ChatColors.of(context);
    final (icon, color, tip) = switch (m.deliveryStatus) {
      'delivered' => (Icons.done, colors.echo, l10n.deliveryDelivered),
      'failed' => (Icons.cancel_outlined, scheme.error, l10n.deliveryFailed),
      'pending' => (Icons.schedule, colors.meta, l10n.deliveryPending),
      _ => (Icons.help_outline, colors.meta, l10n.deliveryPending),
    };
    return Tooltip(message: tip, child: Icon(icon, size: 14, color: color));
  }
}

/// "⟳ 2/3 | ⑂ A1\u2192B2" under a delivered or failed own DM, on the right
/// as the channel status line is laid out (Marek, 2026-12-18); only the
/// route is a link (to the map).
class _DeliveryLine extends StatelessWidget {
  const _DeliveryLine({required this.m, this.onRouteTap});
  final ChatMessage m;

  /// A tap on the line when it has a route: the route on the map (T22).
  final VoidCallback? onRouteTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = ChatColors.of(context);
    final status = m.deliveryStatus;
    final attempt = m.deliveryAttempt;
    if ((status != 'delivered' && status != 'failed') || attempt == null) return const SizedBox.shrink();
    final style = TextStyle(fontSize: 12, color: colors.meta);
    final max = m.deliveryMaxAttempts;
    final route = status == 'delivered' ? shortRoute(m.deliveryPath, m.deliveryHashSize ?? m.hashSize) : '';
    Widget fact(IconData icon, Widget value, String tooltip) => Tooltip(
          message: tooltip,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Padding(padding: const EdgeInsets.only(right: 3), child: Icon(icon, size: 13, color: colors.meta)),
            value,
          ]),
        );
    final facts = <Widget>[
      if (max != null) fact(Icons.replay, Text('$attempt/$max', style: style), l10n.detailsAttempt(attempt, max)),
      if (route.isNotEmpty)
        () {
          final link = fact(
            Icons.alt_route,
            Text(route,
                key: const Key('dm-route'),
                style: onRouteTap == null
                    ? style
                    : style.copyWith(decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.dotted)),
            l10n.detailsRoute,
          );
          return onRouteTap == null ? link : GestureDetector(onTap: onRouteTap, child: link);
        }(),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < facts.length; i++) ...[
            if (i > 0) Text(' | ', style: style),
            facts[i],
          ],
        ],
      ),
    );
  }
}

/// The "New messages" line.
class UnreadDivider extends StatelessWidget {
  const UnreadDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final color = ChatColors.of(context).unread;
    final line = Expanded(child: Divider(color: color.withValues(alpha: 0.5), thickness: 1));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            AppLocalizations.of(context).unreadDivider.toUpperCase(),
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
          ),
        ),
        line,
      ]),
    );
  }
}

/// The round "newest messages" button over a scrolled-up chat, with the
/// number of messages that came below meanwhile.
class JumpToLatestButton extends StatelessWidget {
  const JumpToLatestButton({super.key, required this.unseen, required this.onPressed});
  final int unseen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: unseen > 0,
      label: Text(unseen > 99 ? '99+' : '$unseen'),
      offset: const Offset(-2, -2),
      child: FloatingActionButton.small(
        heroTag: null,
        tooltip: AppLocalizations.of(context).jumpToLatest,
        onPressed: onPressed,
        child: const Icon(Icons.keyboard_arrow_down),
      ),
    );
  }
}
