import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../core/backend/mesh_backend.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/status_colors.dart';
import '../../conversations/conversations_page.dart' show RadioBattery;
import '../../home/server_home_page.dart';
import '../device_config.dart';
import '../engine/radio_engine.dart' show EngineLink;
import '../link_trouble.dart';
import '../radio_phone.dart';
import 'device_actions.dart';
import 'device_page.dart';

/// "+ Add server" and "+ Add device" side by side; on a narrow phone or with
/// large letters a label takes two lines.
class StartButtons extends StatelessWidget {
  const StartButtons({super.key, required this.onServer, required this.onDevice});
  final VoidCallback onServer, onDevice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget button(Key key, String text, VoidCallback onPressed) => Expanded(
          child: FilledButton.tonal(
            key: key,
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14)),
            onPressed: onPressed,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.add, size: 20),
              const SizedBox(width: 6),
              Flexible(child: Text(text, textAlign: TextAlign.center)),
            ]),
          ),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            button(const Key('add-server'), l10n.addServer, onServer),
            const SizedBox(width: 8),
            button(const Key('add-device'), l10n.addDevice, onDevice),
          ]),
        ),
      ),
    );
  }
}

class StartSectionHeader extends StatelessWidget {
  const StartSectionHeader(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}

/// A coloured dot before the state of a connection.
class LinkDot extends StatelessWidget {
  const LinkDot(this.color, {super.key});
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// The state of a connection in a row of the start screen: a dot and a word or
/// two; [detail], if any, opens in a bubble at a tap on them (B14).
class LinkLine extends StatelessWidget {
  const LinkLine({super.key, required this.text, this.dot, this.detail});
  final String text;
  final Color? dot;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final line = Row(mainAxisSize: MainAxisSize.min, children: [
      if (dot case final dot?) Padding(padding: const EdgeInsets.only(right: 6), child: LinkDot(dot)),
      Flexible(child: Text(text)),
      if (detail != null)
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Icon(Icons.info_outline, size: 18, color: scheme.primary),
        ),
    ]);
    if (detail == null) return line;
    return Tooltip(
      message: detail,
      triggerMode: TooltipTriggerMode.tap,
      // Until a tap elsewhere: some of the texts are long.
      showDuration: const Duration(seconds: 30),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      // Opaque: it lies over the names of other rows.
      decoration: BoxDecoration(color: scheme.inverseSurface, borderRadius: BorderRadius.circular(8)),
      textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
      // Room for the finger; the row itself opens the radio.
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: line),
    );
  }
}

/// The state of [d] in words. [state]: as the service reports it, null when
/// it does not (yet). [detail]: why it is not connected, and what to do.
({String text, Color? dot, bool live, String? detail}) deviceState(
    AppLocalizations l10n, DeviceConfig d, String? state) {
  if (!d.active) return (text: l10n.deviceOff, dot: null, live: false, detail: null);
  if (state == null) return (text: l10n.statusConnecting, dot: statusAmber, live: false, detail: null);
  final s = parseLinkState(state);
  final why = linkTroubleText(l10n, s.trouble);
  if (why != null) return (text: l10n.deviceLinkDown, dot: statusRed, live: false, detail: why);
  return switch (s.link) {
    EngineLink.live => (text: l10n.statusLive, dot: statusGreen, live: true, detail: null),
    EngineLink.syncing => (text: l10n.deviceReading, dot: statusGreen, live: true, detail: null),
    _ => (text: l10n.statusConnecting, dot: statusAmber, live: false, detail: null),
  };
}

/// Unread messages of a server or a radio that ask for attention: those its
/// notification profiles let through (B17). Watching it opens its session, so
/// the number is right without entering it.
final attentionProvider = Provider.autoDispose.family<int, String>((ref, id) => ref.watch(conversationsProvider(id)
    .select((l) => (l.value ?? const <ConversationSummary>[]).fold(0, (n, c) => n + c.attentionCount))));

/// The name of a server or a radio, with a crossed-out bell when its alerts are
/// off (B15), and the number of unread ones.
class StartTileTitle extends StatelessWidget {
  const StartTileTitle(this.name, {super.key, required this.muted, this.attention = 0});
  final String name;
  final bool muted;
  final int attention;

  @override
  Widget build(BuildContext context) => Row(children: [
        Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (muted)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Icon(Icons.notifications_off_outlined,
                size: 18,
                color: Theme.of(context).colorScheme.outline,
                semanticLabel: AppLocalizations.of(context).sourceMuted),
          ),
        if (attention > 0)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Badge(
              label: Text(attention > 999 ? '999+' : '$attention',
                  semanticsLabel: AppLocalizations.of(context).unreadAlerts(attention)),
              backgroundColor: muted ? Theme.of(context).colorScheme.outline : Theme.of(context).colorScheme.primary,
            ),
          ),
      ]);
}

/// The entry `mute` in the menu of a server or a radio.
(String, IconData, String) muteEntry(AppLocalizations l10n, bool muted) => muted
    ? ('mute', Icons.notifications_active_outlined, l10n.sourceUnmute)
    : ('mute', Icons.notifications_off_outlined, l10n.sourceMute);

/// Of the rows of servers and radios, so their menus stand in one line (B12).
const startTilePadding = EdgeInsets.only(left: 16, right: 4);

/// One radio on the start screen: open it, switch it on and off.
class DeviceTile extends ConsumerWidget {
  const DeviceTile({super.key, required this.device});
  final DeviceConfig device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final d = device;
    final s = deviceState(l10n, d, ref.watch(serviceLinksProvider).value?[d.id]);
    void open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return ListTile(
      leading: Icon(addressIcon(d.addresses.firstOrNull)),
      title: StartTileTitle(d.name, muted: d.muted, attention: ref.watch(attentionProvider(d.id))),
      subtitle: Align(
        alignment: AlignmentDirectional.centerStart,
        child: LinkLine(text: s.text, dot: s.dot, detail: s.detail),
      ),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Semantics(
          label: d.connect ? l10n.deviceDisconnect : l10n.deviceConnect,
          child: Switch(
            value: d.connect,
            onChanged: d.addresses.isEmpty ? null : (v) => connectDevice(context, ref, d, v),
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (v) => switch (v) {
            'retry' => retryDevice(context, ref, d),
            'mute' => ref.read(configProvider.notifier).setMuted(d.id, !d.muted),
            'rename' => renameDevice(context, ref, d),
            'remove' => removeDevice(context, ref, d),
            _ => open(DevicePage(deviceId: d.id)),
          },
          itemBuilder: (_) => [
            for (final (v, icon, text) in [
              if (d.active && !s.live) ('retry', Icons.refresh, l10n.deviceRetry),
              muteEntry(l10n, d.muted),
              ('rename', Icons.edit_outlined, l10n.deviceRename),
              ('addresses', Icons.settings_ethernet, l10n.deviceAddresses),
              ('remove', Icons.delete_outline, l10n.deviceRemove),
            ])
              PopupMenuItem(
                value: v,
                child: ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(text)),
              ),
          ],
        ),
      ]),
      contentPadding: startTilePadding,
      onTap: () => open(ServerHomePage(serverId: d.id)),
    );
  }
}

/// The line over a radio's chats: its state, and what the user can do when it
/// is not connected.
class RadioStatusBar extends ConsumerWidget {
  const RadioStatusBar({super.key, required this.device, required this.status});
  final DeviceConfig device;
  final BackendStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context), scheme = theme.colorScheme;
    final live = status.link == LinkState.live;
    final why = device.active ? linkTroubleText(l10n, status.lastSyncError) : null;
    final text = why ??
        (!device.active
            ? l10n.deviceNotConnected
            : live
                ? (status.syncing ? l10n.deviceReading : l10n.statusLive)
                : l10n.statusConnecting);
    final color = live ? statusGreen : (why != null || !device.active ? statusRed : statusAmber);
    return Container(
      width: double.infinity,
      color: live ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
      // Live: the battery brings its own space, all of it to be tapped.
      padding: live ? const EdgeInsets.only(left: 16) : const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(children: [
        LinkDot(color),
        const SizedBox(width: 8),
        if (live && status.syncing)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: live ? 6 : 0),
            child: Text(text, style: theme.textTheme.bodySmall),
          ),
        ),
        if (live) RadioBattery(serverId: device.id),
        if (!device.active && device.addresses.isNotEmpty)
          TextButton(onPressed: () => connectDevice(context, ref, device, true), child: Text(l10n.deviceConnect))
        else if (why != null)
          TextButton(onPressed: () => retryDevice(context, ref, device), child: Text(l10n.deviceRetry)),
      ]),
    );
  }
}
