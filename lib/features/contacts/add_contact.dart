// Adding contacts (QR, meshcore:// link, typed key) and sharing them (QR +
// link). A link or QR is untrusted input: it is always shown for
// confirmation before anything is sent to the server.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/scanner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../channels/channel_actions.dart' show confirmJoinChannel;
import '../common/ui_helpers.dart';
import 'contact_details_page.dart';

Future<void> scanAndAddContact(BuildContext context, WidgetRef ref, String serverId) async {
  final l10n = AppLocalizations.of(context);
  final code = await scanBarcode(context, formats: {BarcodeFormat.qrCode}, hint: l10n.scanContactHint);
  if (code == null || !context.mounted) return;
  final invite = ContactInvite.parse(code.text);
  if (invite == null) {
    // A channel's code scanned here: join it instead.
    final channel = ChannelInvite.parseLink(code.text);
    if (channel != null) return confirmJoinChannel(context, ref, serverId, channel);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.errNotAContact)));
    return;
  }
  if (invite.uri == null || (invite.name ?? '').isEmpty && invite.publicKey != null) {
    // A bare key (or a link without a name): name and type are needed.
    return openManualAdd(context, serverId, key: invite.publicKey);
  }
  await confirmAddContact(context, ref, serverId, invite);
}

/// Disposes [c] once a closing dialog no longer builds with it.
void disposeLater(TextEditingController c) =>
    Future<void>.delayed(const Duration(milliseconds: 500), c.dispose);

Future<void> pasteAndAddContact(BuildContext context, WidgetRef ref, String serverId) async {
  final l10n = AppLocalizations.of(context);
  final clip = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
  if (!context.mounted) return;
  final ctl = TextEditingController(text: ContactInvite.parse(clip) != null ? clip.trim() : '');
  final text = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.addByLink),
      content: TextField(
        controller: ctl,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(hintText: l10n.linkHint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, ctl.text), child: Text(l10n.next)),
      ],
    ),
  );
  disposeLater(ctl);
  if (text == null || !context.mounted) return;
  final invite = ContactInvite.parse(text);
  if (invite == null) {
    final channel = ChannelInvite.parseLink(text);
    if (channel != null) return confirmJoinChannel(context, ref, serverId, channel);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.errNotAContact)));
    return;
  }
  if (invite.uri == null || (invite.name ?? '').isEmpty && invite.publicKey != null) {
    // A bare key: name and type are needed.
    return openManualAdd(context, serverId, key: invite.publicKey);
  }
  await confirmAddContact(context, ref, serverId, invite);
}

Future<void> openManualAdd(BuildContext context, String serverId, {String? key}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ManualAddPage(serverId: serverId, initialKey: key),
    ));

/// Shows what [invite] holds and adds it on the user's word.
Future<void> confirmAddContact(
    BuildContext context, WidgetRef ref, String serverId, ContactInvite invite) async {
  final l10n = AppLocalizations.of(context);
  var toCache = false;
  final radio = ref.read(deviceProvider(serverId)) != null;
  final go = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.addContactTitle, style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(nodeIcon(invite.type)),
              title: Text(invite.name ?? l10n.signedAdvert),
              subtitle: Text(invite.publicKey ?? (radio ? l10n.signedAdvertHintRadio : l10n.signedAdvertHint),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            ),
            if (!radio)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.addToCacheOnly),
                subtitle: Text(l10n.addToCacheOnlyHint),
                value: toCache,
                onChanged: (v) => set(() => toCache = v),
              ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
              const SizedBox(width: 8),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.add)),
            ]),
          ]),
        ),
      ),
    ),
  );
  if (go != true || !context.mounted) return;
  final backend = await ref.read(backendProvider(serverId).future);
  Contact? added;
  if (!context.mounted) return;
  final ok = await runAction(context, () async {
    added = await backend.addContact(invite, toCache: toCache);
  }, done: l10n.contactAdded);
  if (ok && added != null && context.mounted) {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ContactDetailsPage(serverId: serverId, publicKey: added!.publicKey),
    ));
  }
}

class ManualAddPage extends ConsumerStatefulWidget {
  const ManualAddPage({super.key, required this.serverId, this.initialKey});
  final String serverId;
  final String? initialKey;

  @override
  ConsumerState<ManualAddPage> createState() => _ManualAddPageState();
}

class _ManualAddPageState extends ConsumerState<ManualAddPage> {
  late final _key = TextEditingController(text: widget.initialKey ?? '');
  final _name = TextEditingController();
  NodeType _type = NodeType.chat;
  bool _cache = false;
  bool _busy = false;

  @override
  void dispose() {
    _key.dispose();
    _name.dispose();
    super.dispose();
  }

  bool get _keyOk => RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(_key.text.trim());
  bool get _nameOk {
    final n = _name.text.trim();
    return n.isNotEmpty && n.codeUnits.length <= 31 && _utf8Len(n) <= 31;
  }

  static int _utf8Len(String s) => s.runes.fold(0, (a, r) => a + (r < 0x80 ? 1 : r < 0x800 ? 2 : r < 0x10000 ? 3 : 4));

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final backend = await ref.read(backendProvider(widget.serverId).future);
    Contact? added;
    if (!mounted) return;
    final ok = await runAction(context, () async {
      added = await backend.addContact(
        ContactInvite(publicKey: _key.text.trim().toLowerCase(), name: _name.text.trim(), type: _type),
        toCache: _cache,
      );
    }, done: l10n.contactAdded);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok && added != null) {
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => ContactDetailsPage(serverId: widget.serverId, publicKey: added!.publicKey),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addByKey)),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        TextField(
          controller: _key,
          decoration: InputDecoration(
            labelText: l10n.publicKey,
            helperText: l10n.publicKeyHint,
            errorText: _key.text.isEmpty || _keyOk ? null : l10n.errBadKey,
          ),
          style: const TextStyle(fontFamily: 'monospace'),
          maxLines: 2,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _name,
          decoration: InputDecoration(
            labelText: l10n.contactName,
            errorText: _name.text.isEmpty || _nameOk ? null : l10n.errNameTooLong,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<NodeType>(
          initialValue: _type,
          decoration: InputDecoration(labelText: l10n.contactType),
          items: [
            for (final t in const [NodeType.chat, NodeType.repeater, NodeType.room, NodeType.sensor])
              DropdownMenuItem(value: t, child: Text(nodeTypeLabel(l10n, t))),
          ],
          onChanged: (t) => setState(() => _type = t ?? NodeType.chat),
        ),
        if (!isRadioNow(ref, widget.serverId))
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.addToCacheOnly),
            subtitle: Text(l10n.addToCacheOnlyHint),
            value: _cache,
            onChanged: (v) => setState(() => _cache = v),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy || !_keyOk || !_nameOk ? null : _add,
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.add),
        ),
      ]),
    );
  }
}

/// QR code and link of a contact, to show or send.
Future<void> showContactShare(BuildContext context, String title, ContactLink link) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) {
        final l10n = AppLocalizations.of(c);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(title, style: Theme.of(c).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: BarcodeView(link.uri, width: 240, semanticLabel: l10n.qrCode),
              ),
              const SizedBox(height: 12),
              SelectableText(link.uri, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                OutlinedButton.icon(
                  onPressed: () => copyText(c, link.uri),
                  icon: const Icon(Icons.copy),
                  label: Text(l10n.copyLink),
                ),
                FilledButton.icon(
                  onPressed: () => SharePlus.instance.share(ShareParams(text: link.uri, subject: title)),
                  icon: const Icon(Icons.share),
                  label: Text(l10n.share),
                ),
              ]),
            ]),
          ),
        );
      },
    );

/// The radio's own contact (name and key from GET /device).
Future<void> shareOwnContact(BuildContext context, WidgetRef ref, String serverId) async {
  final l10n = AppLocalizations.of(context);
  final backend = await ref.read(backendProvider(serverId).future);
  final own = await backend.ownRadio();
  if (!context.mounted) return;
  final key = own?.publicKey;
  if (key == null || key.length != 64) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.errOwnUnknown)));
    return;
  }
  final name = own?.name ?? '';
  await showContactShare(
    context,
    name.isEmpty ? l10n.myContact : name,
    ContactLink(uri: ContactInvite.linkFor(key, name, NodeType.chat)),
  );
}
