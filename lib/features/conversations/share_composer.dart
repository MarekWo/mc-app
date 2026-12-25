// The composer's share menu (the web UI's share-composer.js, the official
// app's "+" menu): a contact, a channel or a position goes into the text in
// the official app's format, so every client renders it as a card. The
// formats are fixed (MeshCore docs/qr_codes.md); nothing here invents one.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../radio/position_picker.dart';
import 'chat_format.dart';

/// `<64-hex:type:name>`, the compact contact token (fits a channel packet,
/// the meshcore:// link often does not). Null when it cannot be made.
String? contactToken(String publicKey, NodeType type, String name) {
  final key = publicKey.toLowerCase();
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) return null;
  final n = name.replaceAll(RegExp(r'[>\n\r]'), '').trim();
  if (n.isEmpty) return null;
  final t = (type.code >= 1 && type.code <= 4) ? type.code : 1;
  return '<$key:$t:$n>';
}

/// `lat,lon` with six decimals, as the official app writes it.
String? locationToken(double lat, double lon) =>
    validLatLon(lat, lon) ? '${lat.toStringAsFixed(6)},${lon.toStringAsFixed(6)}' : null;

/// [text] with [token] put over the selection [start]..[end], padded with
/// spaces so it never joins a neighbouring word (it would not parse then).
/// Returns the text and the cursor after the token.
(String, int) insertToken(String text, int start, int end, String token) {
  if (start < 0 || start > text.length) start = text.length;
  if (end < start || end > text.length) end = start;
  var before = text.substring(0, start);
  var after = text.substring(end);
  if (before.isNotEmpty && !RegExp(r'\s$').hasMatch(before)) before += ' ';
  if (after.isNotEmpty && !RegExp(r'^\s').hasMatch(after)) after = ' $after';
  return ('$before$token$after', before.length + token.length);
}

/// Opens the share menu; returns the token to insert, null when cancelled.
Future<String?> pickShare(BuildContext context, WidgetRef ref, String serverId) async {
  final l10n = AppLocalizations.of(context);
  final channels = mayDo(ref, serverId, Cap.channelActions);
  final own = ref.read(ownRadioProvider(serverId)).value;
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(l10n.shareTitle, style: Theme.of(ctx).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(l10n.shareMyContact),
              onTap: () => Navigator.pop(ctx, 'me'),
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: Text(l10n.shareContact),
              onTap: () => Navigator.pop(ctx, 'contact'),
            ),
            // The channel's key is served to owners only.
            if (channels)
              ListTile(
                leading: const Icon(Icons.tag),
                title: Text(l10n.shareChannel),
                onTap: () => Navigator.pop(ctx, 'channel'),
              ),
            ListTile(
              leading: const Icon(Icons.my_location),
              title: Text(l10n.shareMyPosition),
              subtitle: Text(
                own != null && own.hasPosition ? locationToken(own.lat!, own.lon!)! : l10n.shareNoPosition,
              ),
              enabled: own != null && own.hasPosition,
              onTap: () => Navigator.pop(ctx, 'mypos'),
            ),
            ListTile(
              leading: const Icon(Icons.add_location_alt_outlined),
              title: Text(l10n.sharePositionFromMap),
              onTap: () => Navigator.pop(ctx, 'map'),
            ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return null;
  switch (choice) {
    case 'me':
      final key = own?.publicKey;
      final token = key == null ? null : contactToken(key, NodeType.chat, own?.name ?? '');
      if (token == null) _say(context, l10n.errOwnUnknown);
      return token;
    case 'contact':
      return Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => _ContactPickPage(serverId: serverId, own: own),
        ),
      );
    case 'channel':
      return Navigator.of(context)
          .push<String>(MaterialPageRoute(builder: (_) => _ChannelPickPage(serverId: serverId)));
    case 'mypos':
      return locationToken(own!.lat!, own.lon!);
    case 'map':
      final p = await Navigator.of(context).push<PickedPosition>(
        MaterialPageRoute(
          builder: (_) => PositionPickerPage(
            serverId: serverId,
            title: l10n.sharePositionFromMap,
            lat: own?.lat,
            lon: own?.lon,
            saveLabel: l10n.shareInsert,
          ),
        ),
      );
      return p == null ? null : locationToken(p.lat, p.lon);
  }
  return null;
}

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// UTF-8 length (the limits of the radio count bytes).
int byteLength(String s) => utf8.encode(s).length;

IconData nodeIcon(NodeType t) => switch (t) {
  NodeType.repeater => Icons.cell_tower,
  NodeType.room => Icons.forum,
  NodeType.sensor => Icons.sensors,
  _ => Icons.person,
};

/// Every known contact (radio and cache), own radio pinned first.
class _ContactPickPage extends ConsumerStatefulWidget {
  const _ContactPickPage({required this.serverId, required this.own});
  final String serverId;
  final OwnRadio? own;

  @override
  ConsumerState<_ContactPickPage> createState() => _ContactPickPageState();
}

class _ContactPickPageState extends ConsumerState<_ContactPickPage> {
  /// A busy mesh has well over a thousand cached contacts: the search runs
  /// over all of them, the list shows this many (the web UI's cap).
  static const _cap = 150;
  String _q = '';

  @override
  void initState() {
    super.initState();
    ref
        .read(backendProvider(widget.serverId).future)
        .then((b) async {
          final list = await b.watchContacts().first;
          if (list.isEmpty) await b.refreshContacts();
        })
        .catchError((Object _) {});
  }

  void _pick(String key, NodeType type, String name) {
    final t = contactToken(key, type, name);
    if (t == null) {
      _say(context, AppLocalizations.of(context).shareUnshareable);
      return;
    }
    Navigator.pop(context, t);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final all = ref.watch(contactsProvider(widget.serverId)).value ?? const <Contact>[];
    final q = _q.trim().toLowerCase();
    bool hit(String name, String key) => q.isEmpty || name.toLowerCase().contains(q) || key.contains(q);
    final own = widget.own;
    final showOwn = own?.publicKey != null && hit(own?.name ?? '', own!.publicKey!.toLowerCase());
    final hits = [
      for (final c in all)
        if (c.name.isNotEmpty && c.publicKey != own?.publicKey?.toLowerCase() && hit(c.name, c.publicKey)) c,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shareContact)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.shareSearchHint,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                if (showOwn)
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text(own.name ?? ''),
                    subtitle: Text(_short(own.publicKey!)),
                    trailing: Chip(label: Text(l10n.shareMe), visualDensity: VisualDensity.compact),
                    onTap: () => _pick(own.publicKey!, NodeType.chat, own.name ?? ''),
                  ),
                for (final c in hits.take(_cap))
                  ListTile(
                    leading: Icon(nodeIcon(c.type)),
                    title: Text(c.name),
                    subtitle: Text(_short(c.publicKey)),
                    trailing: c.onDevice ? null : Text(isRadioNow(ref, widget.serverId) ? l10n.storedOnPhone : l10n.shareInCache, style: small),
                    onTap: () => _pick(c.publicKey, c.type, c.name),
                  ),
                if (!showOwn && hits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text(l10n.shareNothingFound)),
                  ),
                if (hits.length > _cap)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Center(child: Text(l10n.shareTruncated(_cap, hits.length), style: small)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _short(String key) => key.length > 12 ? '${key.substring(0, 12)}…' : key;

/// The radio's channels; the link (with the key and the region scope) is
/// asked from the server when one is picked and never stored.
class _ChannelPickPage extends ConsumerWidget {
  const _ChannelPickPage({required this.serverId});
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = [
      for (final c in ref.watch(conversationsProvider(serverId)).value ?? const <ConversationSummary>[])
        if (c.kind == ConversationKind.channel) c,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shareChannel)),
      body: list.isEmpty
          ? Center(child: Text(l10n.shareNothingFound))
          : ListView(
              children: [
                for (final c in list)
                  ListTile(
                    leading: const Icon(Icons.tag),
                    title: Text(c.name),
                    subtitle: Text(c.name.startsWith('#') ? l10n.shareChannelHashtag : l10n.shareChannelPrivate),
                    onTap: () async {
                      final pending = ref.read(backendProvider(serverId).future);
                      try {
                        final uri = await (await pending).channelShareUri(c.id);
                        if (context.mounted) Navigator.pop(context, uri);
                      } catch (e) {
                        if (!context.mounted) return;
                        final key = e is ActionFailed && e.code == 'key_unknown';
                        _say(context, key ? l10n.shareChannelNoKey : actionErrorText(l10n, e));
                      }
                    },
                  ),
              ],
            ),
    );
  }
}
