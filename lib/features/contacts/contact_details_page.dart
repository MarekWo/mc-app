import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../conversations/messages_page.dart';
import '../map/map_page.dart';
import '../radio/lpp_view.dart';
import '../radio/op_runner.dart';
import '../radio/probe_pages.dart';
import '../radio/repeaters_page.dart';
import '../webui/open_web_ui.dart';
import '../webui/web_links.dart';
import '../rooms/rooms_page.dart';
import 'add_contact.dart';
import 'paths_page.dart';

/// A chat with the contact can be opened (companions and room servers).
bool canDmContact(Contact c) => c.conversationId != null && (c.type == NodeType.chat || c.type == NodeType.room);

/// The repeater admin page (owner, a repeater on the radio).
bool canAdminRepeater(Contact c, {required bool owner}) => owner && c.onDevice && c.type == NodeType.repeater;

/// Ping (owner, a contact on the radio).
bool canPingContact(Contact c, {required bool owner}) => owner && c.onDevice;

void openContactChat(BuildContext context, String serverId, Contact c) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MessagesPage(serverId: serverId, conversationId: c.conversationId!),
    ));

void openContactOnMap(BuildContext context, String serverId, Contact c) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MapPage(serverId: serverId, focus: c.publicKey),
    ));

void openRepeaterAdmin(BuildContext context, String serverId, Contact c) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RepeaterPage(serverId: serverId, publicKey: c.publicKey, name: c.name),
    ));

/// Puts a cache-only contact on the radio (owner). The server refuses an
/// ignored or blocked one, so ignore is switched off first; a block only
/// after a confirmation (its messages come back). [radio]: over a direct
/// connection to one. Returns whether it worked.
Future<bool> pushContactToRadio(BuildContext context, MeshBackend b, Contact c, {bool radio = false}) async {
  final l10n = AppLocalizations.of(context);
  if (c.blocked &&
      !await confirm(context, l10n.pushUnblockTitle(c.name), radio ? l10n.pushUnblockBodyRadio : l10n.pushUnblockBody, l10n.pushUnblockOk)) {
    return false;
  }
  if (!context.mounted) return false;
  final hidden = c.ignored || c.blocked;
  return runAction(context, () async {
    if (hidden) {
      await b.setContactState(c.publicKey, ignored: c.ignored ? false : null, blocked: c.blocked ? false : null);
    }
    await b.pushToRadio(c.publicKey);
  }, done: hidden ? l10n.pushedToRadioCleared : l10n.pushedToRadio);
}

void openContactDetails(BuildContext context, String serverId, String publicKey) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ContactDetailsPage(serverId: serverId, publicKey: publicKey),
    ));

Future<bool> toggleContactFavourite(BuildContext context, WidgetRef ref, String serverId, Contact c) =>
    runAction(context, () async => (await ref.read(backendProvider(serverId).future)).setFavourite(c.publicKey, !c.favourite));

enum ContactActionId { details, chat, login, map, share, paths, repeater, ping, trace, mute, favourite }

/// One thing to do with a contact: a button on the contact screen, an item
/// of the DM chat's menu (T20), the same code behind both.
class ContactAction {
  const ContactAction(this.id, this.icon, this.label, this.run);
  final ContactActionId id;
  final IconData icon;
  final String label;
  final VoidCallback run;
}

/// What can be done with [c] now, in the contact screen's order. The
/// contact screen leaves out [ContactActionId.details] and shows
/// [ContactActionId.favourite] as its star; the DM chat leaves out
/// [ContactActionId.chat] (it is that chat). [room]: what is known of the session
/// when [c] is a room; without it there is no login here.
List<ContactAction> contactActions(BuildContext context, WidgetRef ref, String serverId, Contact c,
    {required bool owner, RoomInfo? room}) {
  final l10n = AppLocalizations.of(context);
  bool has(Cap cap) => !lacksNow(ref, serverId, cap);
  return [
    ContactAction(ContactActionId.details, Icons.person_outline, l10n.contactInfo,
        () => openContactDetails(context, serverId, c.publicKey)),
    if (canDmContact(c))
      ContactAction(ContactActionId.chat, Icons.chat, l10n.openChat, () => openContactChat(context, serverId, c)),
    if (room != null && owner && c.onDevice)
      room.loggedIn && !room.stale
          ? ContactAction(ContactActionId.login, Icons.logout, l10n.logout, () => roomLogout(context, ref, serverId, room))
          : ContactAction(ContactActionId.login, Icons.login, l10n.login, () => roomLogin(context, ref, serverId, room)),
    if (c.hasPosition)
      ContactAction(ContactActionId.map, Icons.map, l10n.showOnMap, () => openContactOnMap(context, serverId, c)),
    if (has(Cap.contactActions))
      ContactAction(ContactActionId.share, Icons.qr_code, l10n.share, () async {
        final b = await ref.read(backendProvider(serverId).future);
        if (!context.mounted) return;
        ContactLink? link;
        final ok = await runAction(context, () async => link = await b.contactLink(c.publicKey));
        if (ok && link != null && context.mounted) await showContactShare(context, c.name, link!);
      }),
    if (c.onDevice && has(Cap.paths))
      ContactAction(ContactActionId.paths, Icons.alt_route, l10n.paths, () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => PathsPage(serverId: serverId, publicKey: c.publicKey)),
          )),
    if (canAdminRepeater(c, owner: owner) && has(Cap.repeaters))
      ContactAction(ContactActionId.repeater, Icons.cell_tower, l10n.repeaterManage,
          () => openRepeaterAdmin(context, serverId, c)),
    if (canPingContact(c, owner: owner) && has(Cap.probes))
      ContactAction(ContactActionId.ping, Icons.network_ping, l10n.pingStart, () => showPingSheet(context, ref, serverId, c)),
    if (owner && traceHopsTo(c) != null && has(Cap.probes))
      ContactAction(ContactActionId.trace, Icons.route, l10n.traceTitle, () => openTraceTo(context, serverId, c)),
    if (canDmContact(c) && radioCan(ref, serverId, Cap.contactMute))
      ContactAction(
          ContactActionId.mute,
          c.muted ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
          c.muted ? l10n.contactUnmute : l10n.contactMute,
          () => runAction(
              context,
              () async => (await ref.read(backendProvider(serverId).future)).setContactMuted(c.publicKey, !c.muted),
              done: c.muted ? l10n.contactUnmuted : l10n.contactMuted)),
    if (owner && c.onDevice && has(Cap.contactActions))
      ContactAction(ContactActionId.favourite, c.favourite ? Icons.star : Icons.star_border,
          c.favourite ? l10n.unfavourite : l10n.favourite, () => toggleContactFavourite(context, ref, serverId, c)),
  ];
}

/// Asks from where, and deletes. What was deleted: `device` (off the radio only),
/// `cache` or `all`; null: nothing. [radio]: over a radio of the phone's own.
Future<String?> askDeleteContact(BuildContext context, MeshBackend b, String publicKey, String name,
    {required bool onDevice, required bool radio}) async {
  final l10n = AppLocalizations.of(context);
  final scope = await showDialog<String>(
    context: context,
    builder: (d) => SimpleDialog(
      title: Text(l10n.deleteContactTitle(name)),
      children: [
        if (onDevice)
          SimpleDialogOption(
              onPressed: () => Navigator.pop(d, 'device'),
              child: Text(radio ? l10n.deleteFromRadioPhone : l10n.deleteFromRadio)),
        SimpleDialogOption(onPressed: () => Navigator.pop(d, onDevice ? 'all' : 'cache'), child: Text(l10n.deleteEverywhere)),
        SimpleDialogOption(onPressed: () => Navigator.pop(d), child: Text(l10n.cancel)),
      ],
    ),
  );
  if (scope == null || !context.mounted) return null;
  return await runAction(context, () => b.deleteContact(publicKey, scope), done: l10n.contactDeleted) ? scope : null;
}

class ContactDetailsPage extends ConsumerWidget {
  const ContactDetailsPage({super.key, required this.serverId, required this.publicKey});
  final String serverId;
  final String publicKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = ref.watch(contactProvider((serverId, publicKey))).value;
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final own = ref.watch(ownRadioProvider(serverId)).value;
    if (c == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.contactGone)));
    }
    final rooms = c.type == NodeType.room && !capabilitiesNow(ref, serverId).lacks(Cap.rooms)
        ? ref.watch(roomsProvider(serverId)).value
        : null;
    final room = rooms?.where((r) => r.publicKey == c.publicKey).firstOrNull;
    Future<MeshBackend> backend() => ref.read(backendProvider(serverId).future);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String when(int? ts) => ts == null || ts <= 0
        ? l10n.neverHeard
        : '${DateFormat.yMd(locale).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(ts * 1000))} (${agoText(l10n, ts)})';
    final distance = c.hasPosition && own != null && own.hasPosition
        ? distanceKm(own.lat!, own.lon!, c.lat!, c.lon!)
        : null;
    final hybrid = ref.watch(webUiSupportProvider(serverId)).value?.hybrid ?? false;
    final caps = capabilitiesNow(ref, serverId);
    final radio = ref.watch(deviceProvider(serverId)) != null;
    final edit = owner && !caps.lacks(Cap.contactActions);
    return Scaffold(
      appBar: AppBar(
        title: Text(c.name.isEmpty ? l10n.typeUnknown : c.name),
        actions: [
          if (edit && c.onDevice)
            IconButton(
              tooltip: c.favourite ? l10n.unfavourite : l10n.favourite,
              icon: Icon(c.favourite ? Icons.star : Icons.star_border, color: c.favourite ? Colors.amber : null),
              onPressed: () => toggleContactFavourite(context, ref, serverId, c),
            ),
          if (edit || !radio)
            PopupMenuButton<String>(
              onSelected: (v) => _menu(context, ref, c, v),
              itemBuilder: (_) => [
                if (edit && c.onDevice) PopupMenuItem(value: 'advert', child: Text(l10n.shareAdvert)),
                if (edit && c.onDevice) PopupMenuItem(value: 'cache', child: Text(l10n.moveToCache)),
                if (edit && !c.onDevice) PopupMenuItem(value: 'push', child: Text(l10n.pushToRadio)),
                if (edit) PopupMenuItem(value: 'delete', child: Text(l10n.deleteContact)),
                if (hybrid && (c.type == NodeType.repeater || c.name.isNotEmpty))
                  PopupMenuItem(
                    value: 'analyzer',
                    child: Text(c.type == NodeType.repeater ? l10n.repeaterAnalyzer : l10n.webRoutesFrom),
                  ),
              ],
            ),
        ],
      ),
      body: ListView(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final a in contactActions(context, ref, serverId, c, owner: owner, room: room))
              if (a.id == ContactActionId.chat)
                FilledButton.icon(icon: Icon(a.icon), label: Text(a.label), onPressed: a.run)
              else if (a.id != ContactActionId.favourite && a.id != ContactActionId.details)
                OutlinedButton.icon(icon: Icon(a.icon), label: Text(a.label), onPressed: a.run),
          ]),
        ),
        const Divider(),
        _Row(l10n.contactType, nodeTypeLabel(l10n, c.type), icon: nodeIcon(c.type)),
        _Row(l10n.publicKey, c.publicKey, mono: true, onTap: () => copyText(context, c.publicKey)),
        _Row(l10n.lastHeard, when(c.lastSeen)),
        _Row(l10n.lastAdvert, when(c.lastAdvert)),
        if (c.firstSeen != null) _Row(l10n.firstSeen, when(c.firstSeen)),
        _Row(l10n.position,
            c.hasPosition ? '${c.lat!.toStringAsFixed(5)}, ${c.lon!.toStringAsFixed(5)}' : l10n.noPosition,
            onTap: c.hasPosition ? () => copyText(context, '${c.lat}, ${c.lon}') : null),
        if (distance != null) _Row(l10n.distance, l10n.distanceKm(distance.toStringAsFixed(distance < 10 ? 1 : 0))),
        _Row(l10n.path, pathText(l10n, c)),
        if (c.hashSize != null) _Row(l10n.hashSize, l10n.hashSizeBytes(c.hashSize!)),
        _Row(l10n.storedWhere, c.onDevice ? l10n.storedOnRadio : (radio ? l10n.storedOnPhone : l10n.storedInCache)),
        if (owner && !caps.lacks(Cap.blocking)) ...[
          const Divider(),
          SwitchListTile(
            title: Text(l10n.protectContact),
            subtitle: Text(l10n.protectContactHint),
            value: c.protected,
            onChanged: (v) => runAction(context, () async => (await backend()).setContactState(publicKey, protected: v)),
          ),
          SwitchListTile(
            title: Text(l10n.ignoreContact),
            subtitle: Text(l10n.ignoreContactHint),
            value: c.ignored,
            onChanged: c.protected ? null : (v) => runAction(context, () async => (await backend()).setContactState(publicKey, ignored: v)),
          ),
          SwitchListTile(
            title: Text(l10n.blockContact),
            subtitle: Text(l10n.blockContactHint),
            value: c.blocked,
            onChanged: c.protected ? null : (v) => runAction(context, () async => (await backend()).setContactState(publicKey, blocked: v)),
          ),
        ],
        if (owner && !caps.lacks(Cap.telemetry) && c.onDevice && (c.type == NodeType.chat || c.type == NodeType.sensor)) ...[
          const Divider(),
          _Header(l10n.contactTelemetry),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OpRunner<List<LppValue>>(
              actionLabel: l10n.telemetryRequest,
              icon: Icons.sensors,
              start: () async => (await backend()).contactTelemetry(publicKey),
              cached: () async {
                final c = await (await backend()).cachedTelemetry(publicKey);
                return c == null ? null : (c.values, c.receivedAt);
              },
              resultBuilder: (_, v) => LppView(values: v),
              failureExtra: (context, e, _) =>
                  isNoReply(e) ? Text(l10n.telemetryMayBeDenied, style: Theme.of(context).textTheme.bodySmall) : null,
            ),
          ),
        ],
        if (edit && c.onDevice) ...[
          const Divider(),
          _Header(l10n.contactPermissions),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(radio ? l10n.telemetryPermissionsHintRadio : l10n.telemetryPermissionsHint, style: Theme.of(context).textTheme.bodySmall),
          ),
          for (final (f, title, on) in [
            (ContactPermission.telemetryBase, l10n.telemetryBase, c.telemetryPermissions.base),
            (ContactPermission.telemetryLocation, l10n.telemetryLocation, c.telemetryPermissions.location),
            (ContactPermission.telemetryEnvironment, l10n.telemetryEnvironment, c.telemetryPermissions.environment),
          ])
            SwitchListTile(
              title: Text(title),
              value: on,
              onChanged: (v) => runAction(context, () async => (await backend()).setContactPermission(publicKey, f, v)),
            ),
          SwitchListTile(
            title: Text(l10n.permissionRemoteCli),
            subtitle: Text(l10n.permissionRemoteCliHint),
            value: c.telemetryPermissions.remoteCli,
            onChanged: (v) async {
              if (v && !await confirm(
                      context,
                      l10n.permissionRemoteCli,
                      radio ? l10n.permissionRemoteCliConfirmRadio(c.name) : l10n.permissionRemoteCliConfirm(c.name),
                      l10n.allow)) {
                return;
              }
              if (!context.mounted) return;
              await runAction(
                context,
                () async => (await backend()).setContactPermission(publicKey, ContactPermission.remoteCli, v),
              );
            },
          ),
        ],
        const SizedBox(height: 24),
      ]),
    );
  }

  Future<void> _menu(BuildContext context, WidgetRef ref, Contact c, String v) async {
    final l10n = AppLocalizations.of(context);
    final radio = ref.read(deviceProvider(serverId)) != null;
    final b = await ref.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    switch (v) {
      case 'analyzer':
        await openWebLink(
          context,
          ref,
          serverId,
          c.type == NodeType.repeater ? WebLink.analyzerRepeater(c.publicKey) : WebLink.analyzerSender(c.name),
          title: l10n.webPathAnalyzer,
        );
      case 'advert':
        await runAction(context, () => b.shareAdvert(publicKey), done: l10n.advertSent);
      case 'cache':
        await runAction(context, () => b.moveToCache(publicKey), done: radio ? l10n.movedToPhone : l10n.movedToCache);
      case 'push':
        await pushContactToRadio(context, b, c, radio: radio);
      case 'delete':
        final scope = await askDeleteContact(context, b, publicKey, c.name, onDevice: c.onDevice, radio: radio);
        if (scope != null && scope != 'device' && context.mounted) Navigator.of(context).pop();
    }
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.icon, this.mono = false, this.onTap});
  final String label;
  final String value;
  final IconData? icon;
  final bool mono;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: icon == null ? null : Icon(icon),
        title: Text(label, style: Theme.of(context).textTheme.bodySmall),
        subtitle: Text(value,
            style: mono
                ? const TextStyle(fontFamily: 'monospace', fontSize: 13)
                : Theme.of(context).textTheme.bodyLarge),
        trailing: onTap == null ? null : const Icon(Icons.copy, size: 18),
        onTap: onTap,
      );
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: Text(text.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}
