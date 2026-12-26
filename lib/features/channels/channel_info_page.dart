// One channel (stage 4.7): kind, slot, region scope (owner sets it), share
// by QR and link (owner), delete (owner, never the Public channel).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/scanner.dart' show BarcodeView;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/add_contact.dart' show disposeLater;
import '../conversations/messages_page.dart' show channelRegionProvider;
import '../notifications/notify_profiles_page.dart' show ChannelNotifyTile;
import '../webui/web_tools_page.dart' show openArchive;
import 'channel_actions.dart' show channelErrorText;

final channelInfoProvider = FutureProvider.autoDispose.family<ChannelInfo, (String, String)>((ref, key) async {
  final backend = await ref.watch(backendProvider(key.$1).future);
  return backend.channelInfo(key.$2);
});

/// What the channel page answers its opener: the channel was deleted.
const channelDeleted = 'deleted';

class ChannelInfoPage extends ConsumerWidget {
  const ChannelInfoPage({super.key, required this.serverId, required this.conversationId});

  final String serverId;
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final key = (serverId, conversationId);
    final info = ref.watch(channelInfoProvider(key));
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final conv = ref.watch(conversationProvider(key));
    // Deleted elsewhere (or the radio switched): nothing left to show.
    ref.listen(conversationProvider(key), (prev, next) {
      if (prev == null || next != null || !context.mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isActive) Navigator.of(context).removeRoute(route);
    });
    return Scaffold(
      appBar: AppBar(title: Text(info.value?.name ?? conv?.name ?? l10n.channelInfo)),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(channelInfoProvider(key).future),
        child: info.when(
          loading: () => ListView(children: const [
            Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
          ]),
          error: (e, _) => ListView(children: [
            ListTile(leading: const Icon(Icons.error_outline), title: Text(channelErrorText(l10n, e))),
          ]),
          data: (c) => ListView(children: [
            ListTile(
              leading: Icon(c.isPublic ? Icons.public : (c.hashtag ? Icons.tag : Icons.lock_outline)),
              title: Text(c.name),
              subtitle: Text(c.isPublic
                  ? l10n.channelPublic
                  : c.hashtag
                      ? l10n.shareChannelHashtag
                      : l10n.shareChannelPrivate),
            ),
            if (c.slot != null)
              ListTile(
                leading: const Icon(Icons.memory),
                title: Text(l10n.channelSlot),
                subtitle: Text('${c.slot}'),
              ),
            if (!capabilitiesNow(ref, serverId).lacks(Cap.regions))
              ListTile(
                leading: const Icon(Icons.public_outlined),
                title: Text(l10n.channelRegion),
                subtitle: Text(c.region ?? l10n.channelRegionNone),
                trailing: owner ? const Icon(Icons.edit_outlined) : null,
                onTap: owner ? () => _pickRegion(context, ref, c) : null,
              ),
            ChannelNotifyTile(serverId: serverId, conversationId: conversationId),
            SwitchListTile(
              secondary: Icon(conv?.favorite == true ? Icons.star : Icons.star_border),
              title: Text(l10n.channelFavourite),
              subtitle: Text(l10n.channelFavouriteHint),
              value: conv?.favorite ?? false,
              onChanged: owner && conv != null ? (v) => _setFavourite(context, ref, v) : null,
            ),
            if (c.slot != null && (ref.watch(webUiSupportProvider(serverId)).value?.hybrid ?? false))
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(l10n.webArchive),
                subtitle: Text(l10n.webChannelArchiveHint),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => openArchive(context, ref, serverId, channel: c.slot, title: '${c.name}: ${l10n.webArchive}'),
              ),
            const Divider(),
            if (owner)
              ListTile(
                leading: const Icon(Icons.qr_code_2),
                title: Text(l10n.channelShare),
                subtitle: Text(l10n.channelShareHint),
                onTap: () => _share(context, ref, c),
              ),
            if (owner && !c.isPublic)
              ListTile(
                leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                title: Text(l10n.channelDelete, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                onTap: () => _delete(context, ref, c),
              ),
            if (!owner)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.channelViewerHint, style: Theme.of(context).textTheme.bodySmall),
              ),
          ]),
        ),
      ),
    );
  }

  Future<void> _setFavourite(BuildContext context, WidgetRef ref, bool on) async {
    final backend = await ref.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    await runAction(context, () => backend.setChannelFavourite(conversationId, on));
  }

  Future<void> _share(BuildContext context, WidgetRef ref, ChannelInfo c) async {
    final l10n = AppLocalizations.of(context);
    final backend = await ref.read(backendProvider(serverId).future);
    ChannelShareInfo s;
    try {
      s = await backend.channelShare(conversationId);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(channelErrorText(l10n, e))));
      }
      return;
    }
    if (!context.mounted) return;
    await showChannelShare(context, s);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, ChannelInfo c) async {
    final nav = Navigator.of(context);
    final gone = await deleteChannelAsked(context, ref, serverId, c);
    // The sync took it out of the list already and this page closed with it
    // (the listener above); close it here only if it is still showing.
    if (gone && context.mounted && ModalRoute.of(context)?.isCurrent == true) nav.pop(channelDeleted);
  }

  Future<void> _pickRegion(BuildContext context, WidgetRef ref, ChannelInfo c) async {
    final l10n = AppLocalizations.of(context);
    final backend = await ref.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    // '' = none; null = cancelled.
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => _RegionDialog(
          backend: backend, current: c.region, channel: c.name, radio: ref.read(deviceProvider(serverId)) != null),
    );
    if (picked == null || !context.mounted) return;
    final region = picked.isEmpty ? null : picked;
    if (region == c.region) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _spin(context, () => backend.setChannelRegion(conversationId, region));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(channelErrorText(l10n, e))));
      return;
    }
    if (!context.mounted) return;
    ref.invalidate(channelInfoProvider((serverId, conversationId)));
    ref.invalidate(channelRegionProvider((serverId, conversationId)));
    messenger.showSnackBar(SnackBar(
        content: Text(region == null ? l10n.channelRegionCleared : l10n.channelRegionSetTo(region))));
  }
}

/// Asks, then takes channel [c] off the radio (owner; never the Public
/// channel, the caller checks). True when the conversation is gone; false
/// when cancelled, refused, or it stayed (it was in two slots).
Future<bool> deleteChannelAsked(BuildContext context, WidgetRef ref, String serverId, ChannelInfo c) async {
  final l10n = AppLocalizations.of(context);
  final radio = ref.read(deviceProvider(serverId)) != null;
  final ok = await confirm(context, l10n.channelDeleteTitle(c.name),
      radio ? l10n.channelDeleteBodyRadio : l10n.channelDeleteBody, l10n.delete);
  if (!ok || !context.mounted) return false;
  final messenger = ScaffoldMessenger.of(context);
  final backend = await ref.read(backendProvider(serverId).future);
  if (!context.mounted) return false;
  final bool gone;
  try {
    gone = await _spin(context, () => backend.deleteChannel(c.conversationId));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(channelErrorText(l10n, e))));
    return false;
  }
  if (!gone) {
    // It was in two slots: one is empty now, the channel stays.
    messenger.showSnackBar(SnackBar(content: Text(l10n.channelDeletedOneSlot(c.name))));
    ref.invalidate(channelInfoProvider((serverId, c.conversationId)));
    return false;
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.channelDeleted(c.name))));
  return true;
}

/// The chats list's swipe: reads the channel first (the list does not know
/// the Public one, which cannot be deleted), then [deleteChannelAsked].
Future<void> deleteChannelFromList(BuildContext context, WidgetRef ref, String serverId, String conversationId) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final ChannelInfo c;
  try {
    final backend = await ref.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    c = await _spin(context, () => backend.channelInfo(conversationId));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(channelErrorText(l10n, e))));
    return;
  }
  if (!context.mounted) return;
  if (c.isPublic) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.channelPublicNoDelete)));
    return;
  }
  await deleteChannelAsked(context, ref, serverId, c);
}

Future<T> _spin<T>(BuildContext context, Future<T> Function() work) async {
  final nav = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(canPop: false, child: Center(child: CircularProgressIndicator())),
  );
  try {
    return await work();
  } finally {
    nav.pop();
  }
}

/// QR code, link and key of a channel. The key lets anyone in: it is shown
/// here because the user asked to share it, and kept nowhere.
Future<void> showChannelShare(BuildContext context, ChannelShareInfo s) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) {
        final l10n = AppLocalizations.of(c);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(s.name, style: Theme.of(c).textTheme.titleLarge, textAlign: TextAlign.center),
              if (s.region != null) Text(l10n.shareChannelRegion(s.region!), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: BarcodeView(s.uri, width: 240, semanticLabel: l10n.qrCode),
              ),
              const SizedBox(height: 8),
              Text(l10n.channelShareWarning, style: Theme.of(c).textTheme.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              SelectableText(s.uri, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Flexible(
                  child: SelectableText('${l10n.channelKeyLabel}: ${s.key}',
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                ),
                IconButton(
                  tooltip: l10n.channelCopyKey,
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () => copyText(c, s.key),
                ),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                OutlinedButton.icon(
                  onPressed: () => copyText(c, s.uri),
                  icon: const Icon(Icons.copy),
                  label: Text(l10n.copyLink),
                ),
                FilledButton.icon(
                  onPressed: () => SharePlus.instance.share(ShareParams(text: s.uri, subject: s.name)),
                  icon: const Icon(Icons.share),
                  label: Text(l10n.share),
                ),
              ]),
            ]),
          ),
        );
      },
    );

/// Asks for the name of a region to add.
Future<String?> askRegionName(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final ctl = TextEditingController();
  final name = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.regionAdd),
      content: TextField(
        controller: ctl,
        autofocus: true,
        autocorrect: false,
        maxLength: 30,
        decoration: InputDecoration(labelText: l10n.regionName, helperText: l10n.regionNameHint, helperMaxLines: 3),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, ctl.text.trim()), child: Text(l10n.add)),
      ],
    ),
  );
  disposeLater(ctl);
  return name;
}

/// Picks a region of the server's registry (or none); a new one can be
/// added here. Answers the name, '' for none.
class _RegionDialog extends StatefulWidget {
  const _RegionDialog({required this.backend, required this.current, required this.channel, required this.radio});
  final MeshBackend backend;
  final String? current;
  final String channel;

  /// Over a radio of the phone's own, no server.
  final bool radio;

  @override
  State<_RegionDialog> createState() => _RegionDialogState();
}

class _RegionDialogState extends State<_RegionDialog> {
  List<RegionInfo>? _regions;
  Object? _error;
  late String _picked = widget.current ?? '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await widget.backend.regions();
      if (mounted) {
        setState(() {
          _regions = r;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _addRegion() async {
    final l10n = AppLocalizations.of(context);
    final name = await askRegionName(context);
    if (name == null || name.isEmpty || !mounted) return;
    try {
      final r = await widget.backend.addRegion(name);
      if (!mounted) return;
      setState(() => _picked = r.name);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(channelErrorText(l10n, e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final regions = _regions;
    return AlertDialog(
      title: Text(l10n.channelRegionFor(widget.channel)),
      content: SizedBox(
        width: double.maxFinite,
        child: _error != null
            ? Text(channelErrorText(l10n, _error!))
            : regions == null
                ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
                : RadioGroup<String>(
                    groupValue: _picked,
                    onChanged: (v) => setState(() => _picked = v ?? ''),
                    child: ListView(shrinkWrap: true, children: [
                      Text(l10n.channelRegionHint, style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 8),
                      RadioListTile<String>(value: '', title: Text(l10n.channelRegionNone)),
                      for (final r in regions)
                        RadioListTile<String>(
                          value: r.name,
                          title: Text(r.name),
                          subtitle: r.isDefault ? Text(l10n.regionIsDefault) : null,
                        ),
                      if (regions.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(widget.radio ? l10n.regionListEmptyRadio : l10n.regionListEmpty,
                              style: Theme.of(context).textTheme.bodySmall),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _addRegion,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.regionAdd),
                        ),
                      ),
                    ]),
                  ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: regions == null ? null : () => Navigator.pop(context, _picked),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
