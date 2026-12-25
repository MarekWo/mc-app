// A message body as the web UI shows it: mention pills, #channel links,
// quotes, links, e-mail addresses and share cards. Links, channel links and
// cards take their own taps; a tap anywhere else reaches the bubble.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../channels/channel_actions.dart';
import '../contacts/add_contact.dart';
import 'chat_colors.dart';
import 'chat_format.dart';
import 'image_preview.dart';
import 'messages_page.dart';

/// How links in messages are opened (tests replace it).
Future<void> Function(BuildContext context, Uri uri) linkOpener = openExternal;

/// Opens an http(s), mailto or geo link outside the app; anything else is
/// refused.
Future<void> openExternal(BuildContext context, Uri uri) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final ok = const {'http', 'https', 'mailto', 'geo'}.contains(uri.scheme.toLowerCase()) &&
      await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(l10n.linkFailed)));
}

class MessageText extends StatefulWidget {
  const MessageText({
    super.key,
    required this.text,
    required this.own,
    this.serverId,
    this.channelLinks = true,
    this.ownName,
    this.onChannelLink,
    this.style,
    this.imagePreviews = false,
    this.onImageLongPress,
  });

  final String text;

  /// In an own bubble (darker pills, as the web UI).
  final bool own;

  /// For share cards (contact lookup, add); null: cards without actions.
  final String? serverId;
  final bool channelLinks;

  /// A mention of this name is highlighted differently.
  final String? ownName;
  final void Function(String name)? onChannelLink;
  final TextStyle? style;

  /// Show previews of image links under the text (chat bubbles; the
  /// Settings switch decides in the end).
  final bool imagePreviews;
  final VoidCallback? onImageLongPress;

  @override
  State<MessageText> createState() => _MessageTextState();
}

class _MessageTextState extends State<MessageText> {
  late List<ChatPart> _parts;
  late bool _emoji;
  late List<String> _images;
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void didUpdateWidget(MessageText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text || old.channelLinks != widget.channelLinks) _parse();
  }

  void _parse() {
    _parts = parseMessage(widget.text, channelLinks: widget.channelLinks);
    _emoji = isEmojiOnly(widget.text);
    // Quoted links get none: a reply quoting an image would show it twice.
    _images = {
      for (final p in _parts)
        if (p case UrlPart(:final url, quoted: false) when isImageUrl(url)) url,
    }.toList();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  TapGestureRecognizer _tap(VoidCallback f) {
    final r = TapGestureRecognizer()..onTap = f;
    _recognizers.add(r);
    return r;
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final colors = ChatColors.of(context);
    final base = (widget.style ?? DefaultTextStyle.of(context).style)
        .copyWith(fontSize: _emoji ? 40 : null, height: _emoji ? 1.2 : 1.4);
    final quoteStyle = base.copyWith(
      fontStyle: FontStyle.italic,
      color: colors.quote,
      backgroundColor: colors.quoteBg,
    );
    final linkColor = widget.own ? colors.linkOwn : colors.link;
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(children: spans), style: base));
      spans = [];
    }

    for (final p in _parts) {
      final style = p.quoted ? quoteStyle : base;
      switch (p) {
        case PlainPart(:final text):
          spans.add(TextSpan(text: text, style: style));
        case MentionPart(:final name):
          final me = widget.ownName != null && name == widget.ownName;
          spans.add(_pill('@$name', me ? colors.mentionMe : (widget.own ? colors.mentionOwn : colors.mention), base));
        case ChannelLinkPart(:final name):
          final cb = widget.onChannelLink;
          spans.add(_pill('#$name', widget.own ? colors.channelLinkOwn : colors.channelLink, base,
              onTap: cb == null ? null : () => cb('#$name')));
        case UrlPart(:final url):
          spans.add(TextSpan(
            text: url,
            style: style.copyWith(color: linkColor, decoration: TextDecoration.underline, decorationColor: linkColor),
            recognizer: _tap(() {
              final uri = Uri.tryParse(url);
              if (uri == null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).linkFailed)));
              } else {
                linkOpener(context, uri);
              }
            }),
          ));
        case EmailPart(:final address):
          spans.add(TextSpan(
            text: address,
            style: style.copyWith(color: linkColor, decoration: TextDecoration.underline, decorationColor: linkColor),
            recognizer: _tap(() => linkOpener(context, Uri(scheme: 'mailto', path: address))),
          ));
        case SharePart(:final share):
          flush();
          blocks.add(ShareCard(share: share, own: widget.own, serverId: widget.serverId));
      }
    }
    flush();
    if (widget.imagePreviews && _images.isNotEmpty) {
      blocks.add(ImagePreviews(urls: _images, onLongPress: widget.onImageLongPress));
    }
    if (blocks.length == 1) return blocks.single;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: blocks);
  }

  InlineSpan _pill(String text, Color bg, TextStyle base, {VoidCallback? onTap}) {
    final pill = Container(
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(text,
          style: base.copyWith(
              color: Colors.white, fontSize: (base.fontSize ?? 14) * (_emoji ? 0.35 : 0.88), fontWeight: FontWeight.w500, height: 1.3)),
    );
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: onTap == null ? pill : GestureDetector(onTap: onTap, child: pill),
    );
  }
}

/// A shared contact, channel or position (web UI share cards).
class ShareCard extends ConsumerWidget {
  const ShareCard({super.key, required this.share, required this.own, this.serverId});
  final ShareToken share;
  final bool own;
  final String? serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall;
    final (IconData icon, String title, List<String> subs, List<Widget> actions) = switch (share) {
      ContactShare s => _contact(context, ref, l10n, s),
      ChannelShare s => _channel(context, ref, l10n, s),
      LocationShare s => _location(context, ref, l10n, s),
    };
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 4),
      constraints: const BoxConstraints(minWidth: 220),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        if (own && share is! LocationShare)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(l10n.shareYouShared, style: small),
          ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 16, child: Icon(icon, size: 18)),
          const SizedBox(width: 8),
          Flexible(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              for (final s in subs) Text(s, style: small),
            ]),
          ),
        ]),
        // One row: the first action takes what is left, icon buttons beside.
        if (actions.isNotEmpty)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(child: actions.first),
            ...actions.skip(1),
          ]),
      ]),
    );
  }

  (IconData, String, List<String>, List<Widget>) _channel(
      BuildContext context, WidgetRef ref, AppLocalizations l10n, ChannelShare s) {
    final id = serverId;
    // As strict as a pasted or scanned link: what the card offers to join is
    // what the link says, or nothing.
    final invite = ChannelInvite.parseLink(s.raw);
    final subs = [
      s.hashtag ? l10n.shareChannelHashtag : l10n.shareChannelPrivate,
      if (s.regionScope != null) l10n.shareChannelRegion(s.regionScope!.replaceFirst('#', '')),
    ];
    final copy = TextButton.icon(
      onPressed: () => copyText(context, s.raw),
      icon: const Icon(Icons.copy, size: 16),
      label: Text(l10n.shareCopyLink),
    );
    if (id == null || invite == null) return (Icons.tag, s.name, subs, [copy]);
    final list = ref.watch(conversationsProvider(id)).value ?? const <ConversationSummary>[];
    final owner = ref.watch(roleProvider(id)).value == DeviceRole.owner &&
        !capabilitiesNow(ref, id).lacks(Cap.channelActions);
    final joined = joinedConversation(list, invite);
    final Widget? main;
    if (joined != null) {
      subs.add(l10n.shareChannelJoined);
      main = TextButton.icon(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => MessagesPage(serverId: id, conversationId: joined),
        )),
        icon: const Icon(Icons.chat_outlined, size: 16),
        label: Text(l10n.channelOpen),
      );
    } else if (nameTakenBy(list, invite) != null) {
      subs.add(l10n.shareChannelConflict);
      main = null;
    } else if (owner) {
      main = TextButton.icon(
        onPressed: () => confirmJoinChannel(context, ref, id, invite),
        icon: const Icon(Icons.add, size: 16),
        label: Text(l10n.channelJoin),
      );
    } else {
      main = null;
    }
    return (Icons.tag, s.name, subs, [?main, copy]);
  }

  (IconData, String, List<String>, List<Widget>) _contact(
      BuildContext context, WidgetRef ref, AppLocalizations l10n, ContactShare s) {
    final key = s.publicKey;
    final short = '${key.substring(0, 6)}…${key.substring(key.length - 6)}';
    final title = s.name.isEmpty ? short : s.name;
    final actions = <Widget>[];
    final sid = serverId;
    if (!own && sid != null) {
      final known = ref.watch(contactProvider((sid, key))).value;
      final cached = ref.watch(deviceProvider(sid)) == null ? l10n.shareInCache : l10n.storedOnPhone;
      final invite = ContactInvite(uri: s.uri, publicKey: key, name: s.name, type: s.type);
      // Adding a contact is the owner's (a viewer, e.g. on the demo, gets a 403).
      final owner = ref.watch(roleProvider(sid)).value == DeviceRole.owner &&
          !capabilitiesNow(ref, sid).lacks(Cap.contactActions);
      if (!owner) {
        if (known != null) {
          actions.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(known.onDevice ? l10n.shareInContacts : cached,
                style: Theme.of(context).textTheme.bodySmall),
          ));
        }
      } else if (known == null) {
        actions.add(FilledButton.tonal(
          onPressed: () => confirmAddContact(context, ref, sid, invite),
          child: Text(l10n.shareAddContact),
        ));
      } else if (s.name.isNotEmpty && known.name != s.name) {
        actions.add(FilledButton.tonal(
          onPressed: () => confirmAddContact(context, ref, sid, invite),
          child: Text(l10n.shareUpdateName(s.name)),
        ));
      } else {
        actions.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(known.onDevice ? l10n.shareInContacts : cached,
              style: Theme.of(context).textTheme.bodySmall),
        ));
      }
    }
    return (nodeIcon(s.type), title, ['${nodeTypeLabel(l10n, s.type)} · $short'], actions);
  }

  (IconData, String, List<String>, List<Widget>) _location(
      BuildContext context, WidgetRef ref, AppLocalizations l10n, LocationShare s) {
    final subs = <String>[];
    final sid = serverId;
    final me = sid == null ? null : ref.watch(ownRadioProvider(sid)).value;
    if (me != null && me.lat != null && me.lon != null && validLatLon(me.lat!, me.lon!)) {
      final (d, b) = distanceAndBearing(me.lat!, me.lon!, s.lat, s.lon);
      subs.add(l10n.shareFromRadio(formatDistance(d), b));
    }
    return (
      Icons.location_on,
      s.coords,
      subs,
      [
        FilledButton.tonal(
          onPressed: () => openExternal(context, Uri.parse('geo:${s.lat},${s.lon}?q=${s.lat},${s.lon}')),
          child: Text(l10n.shareOpenMaps),
        ),
        IconButton(
          tooltip: l10n.shareCopyCoords,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: s.coords));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
            }
          },
          icon: const Icon(Icons.copy, size: 18),
        ),
        IconButton(
          tooltip: 'OpenStreetMap',
          onPressed: () => openExternal(
              context, Uri.parse('https://www.openstreetmap.org/?mlat=${s.lat}&mlon=${s.lon}#map=15/${s.lat}/${s.lon}')),
          icon: const Icon(Icons.public, size: 18),
        ),
      ],
    );
  }
}
