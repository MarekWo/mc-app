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
/// after a confirmation (its messages come back). Returns whether it worked.
Future<bool> pushContactToRadio(BuildContext context, MeshBackend b, Contact c) async {
  final l10n = AppLocalizations.of(context);
  if (c.blocked &&
      !await confirm(context, l10n.pushUnblockTitle(c.name), l10n.pushUnblockBody, l10n.pushUnblockOk)) {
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
    Future<MeshBackend> backend() => ref.read(backendProvider(serverId).future);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String when(int? ts) => ts == null || ts <= 0
        ? l10n.neverHeard
        : '${DateFormat.yMd(locale).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(ts * 1000))} (${agoText(l10n, ts)})';
    final distance = c.hasPosition && own != null && own.hasPosition
        ? distanceKm(own.lat!, own.lon!, c.lat!, c.lon!)
        : null;
    final hybrid = ref.watch(webUiSupportProvider(serverId)).value?.hybrid ?? false;
    final canDm = canDmContact(c);
    return Scaffold(
      appBar: AppBar(
        title: Text(c.name.isEmpty ? l10n.typeUnknown : c.name),
        actions: [
          if (owner && c.onDevice)
            IconButton(
              tooltip: c.favourite ? l10n.unfavourite : l10n.favourite,
              icon: Icon(c.favourite ? Icons.star : Icons.star_border, color: c.favourite ? Colors.amber : null),
              onPressed: () => runAction(context, () async => (await backend()).setFavourite(publicKey, !c.favourite)),
            ),
          PopupMenuButton<String>(
            onSelected: (v) => _menu(context, ref, c, v),
            itemBuilder: (_) => [
              if (owner && c.onDevice) PopupMenuItem(value: 'advert', child: Text(l10n.shareAdvert)),
              if (owner && c.onDevice) PopupMenuItem(value: 'cache', child: Text(l10n.moveToCache)),
              if (owner && !c.onDevice) PopupMenuItem(value: 'push', child: Text(l10n.pushToRadio)),
              if (owner) PopupMenuItem(value: 'delete', child: Text(l10n.deleteContact)),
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
            if (canDm)
              FilledButton.icon(
                icon: const Icon(Icons.chat),
                label: Text(l10n.openChat),
                onPressed: () => openContactChat(context, serverId, c),
              ),
            if (c.hasPosition)
              OutlinedButton.icon(
                icon: const Icon(Icons.map),
                label: Text(l10n.showOnMap),
                onPressed: () => openContactOnMap(context, serverId, c),
              ),
            OutlinedButton.icon(
              icon: const Icon(Icons.qr_code),
              label: Text(l10n.share),
              onPressed: () async {
                final b = await backend();
                if (!context.mounted) return;
                ContactLink? link;
                final ok = await runAction(context, () async => link = await b.contactLink(publicKey));
                if (ok && link != null && context.mounted) await showContactShare(context, c.name, link!);
              },
            ),
            if (c.onDevice)
              OutlinedButton.icon(
                icon: const Icon(Icons.alt_route),
                label: Text(l10n.paths),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => PathsPage(serverId: serverId, publicKey: publicKey),
                )),
              ),
            if (canAdminRepeater(c, owner: owner))
              OutlinedButton.icon(
                icon: const Icon(Icons.cell_tower),
                label: Text(l10n.repeaterManage),
                onPressed: () => openRepeaterAdmin(context, serverId, c),
              ),
            if (canPingContact(c, owner: owner))
              OutlinedButton.icon(
                icon: const Icon(Icons.network_ping),
                label: Text(l10n.pingStart),
                onPressed: () => showPingSheet(context, ref, serverId, c),
              ),
            if (owner && traceHopsTo(c) != null)
              OutlinedButton.icon(
                icon: const Icon(Icons.route),
                label: Text(l10n.traceTitle),
                onPressed: () => openTraceTo(context, serverId, c),
              ),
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
        _Row(l10n.storedWhere, c.onDevice ? l10n.storedOnRadio : l10n.storedInCache),
        if (owner) ...[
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
        if (owner && c.onDevice && (c.type == NodeType.chat || c.type == NodeType.sensor)) ...[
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
            ),
          ),
        ],
        if (owner && c.onDevice) ...[
          const Divider(),
          _Header(l10n.contactPermissions),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(l10n.telemetryPermissionsHint, style: Theme.of(context).textTheme.bodySmall),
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
              if (v && !await confirm(context, l10n.permissionRemoteCli, l10n.permissionRemoteCliConfirm(c.name), l10n.allow)) {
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
        await runAction(context, () => b.moveToCache(publicKey), done: l10n.movedToCache);
      case 'push':
        await pushContactToRadio(context, b, c);
      case 'delete':
        final scope = await showDialog<String>(
          context: context,
          builder: (d) => SimpleDialog(
            title: Text(l10n.deleteContactTitle(c.name)),
            children: [
              if (c.onDevice)
                SimpleDialogOption(onPressed: () => Navigator.pop(d, 'device'), child: Text(l10n.deleteFromRadio)),
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(d, c.onDevice ? 'all' : 'cache'), child: Text(l10n.deleteEverywhere)),
              SimpleDialogOption(onPressed: () => Navigator.pop(d), child: Text(l10n.cancel)),
            ],
          ),
        );
        if (scope == null || !context.mounted) return;
        final ok = await runAction(context, () => b.deleteContact(publicKey, scope), done: l10n.contactDeleted);
        if (ok && scope != 'device' && context.mounted) Navigator.of(context).pop();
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
