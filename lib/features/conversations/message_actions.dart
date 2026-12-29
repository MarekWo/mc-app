// What a tap on a message offers (the web UI's buttons under a message):
// reply, quote, copy, edit, repeat on air, details with the paths, analyzer
// links, the sender on the map, ignore and block.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../map/map_page.dart';
import '../map/route_map_page.dart';
import '../direct/engine/radio_engine.dart' show resendTooLate;
import 'chat_colors.dart';
import 'chat_format.dart';
import 'message_text.dart';

/// A resend of a message older than this asks first: repeaters no longer
/// remember the packet, so it spreads as a new message (web UI).
const resendStaleAfter = Duration(hours: 1);

/// The contact a message came from: the DM's contact, or the one contact
/// whose name is the sender's (null when none or several have it).
Contact? senderContact(ChatMessage m, ConversationKind kind, List<Contact> contacts) {
  if (kind == ConversationKind.direct) {
    final key = m.conversationId.startsWith('d:') ? m.conversationId.substring(2).toLowerCase() : null;
    for (final c in contacts) {
      if (c.publicKey == key) return c;
    }
    return null;
  }
  final name = m.sender;
  if (name == null || kind != ConversationKind.channel) return null;
  Contact? found;
  for (final c in contacts) {
    if (c.name == name) {
      if (found != null) return null;
      found = c;
    }
  }
  return found;
}

class MessageActionHandlers {
  const MessageActionHandlers({required this.insert, required this.replaceWith, this.onBlockedConversation});

  /// Puts text into the composer at the cursor.
  final void Function(String text) insert;

  /// Replaces the composer's text (edit an own message).
  final void Function(String text) replaceWith;

  /// The conversation itself was blocked (a DM): leave it.
  final VoidCallback? onBlockedConversation;
}

Future<void> showMessageActions(
  BuildContext context,
  WidgetRef ref, {
  required String serverId,
  required ChatMessage m,
  required ConversationKind kind,
  required String? conversationName,
  required MessageActionHandlers handlers,
}) async {
  final l10n = AppLocalizations.of(context);
  final owner = ref.read(roleProvider(serverId)).value == DeviceRole.owner;
  final radio = ref.read(deviceProvider(serverId)) != null;
  final contacts = ref.read(contactsProvider(serverId)).value ?? const <Contact>[];
  final contact = m.own ? null : senderContact(m, kind, contacts);
  final senderName = kind == ConversationKind.direct ? (contact?.name ?? conversationName) : m.sender;
  final canAddress = !m.own && m.sender != null && kind != ConversationKind.direct;
  final protected = contact?.protected ?? false;
  final canBlock = !m.own && mayDo(ref, serverId, Cap.blocking) && !protected && senderName != null &&
      (kind == ConversationKind.channel || kind == ConversationKind.direct);
  final small = Theme.of(context).textTheme.bodySmall;
  final retrying = owner && !lacksNow(ref, serverId, Cap.cancelDmRetry) && m.own && kind == ConversationKind.direct && m.deliveryStatus == 'pending';

  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.own ? l10n.you : (senderName ?? ''), style: Theme.of(ctx).textTheme.titleMedium),
              Text(DateFormat.yMd(Localizations.localeOf(ctx).toLanguageTag()).add_Hms().format(
                  DateTime.fromMillisecondsSinceEpoch(m.ts * 1000)), style: small),
              const SizedBox(height: 4),
              Text(m.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: small),
            ]),
          ),
          const Divider(height: 1),
          if (canAddress) ...[
            ListTile(leading: const Icon(Icons.reply), title: Text(l10n.msgReply), onTap: () => Navigator.pop(ctx, 'reply')),
            ListTile(
                leading: const Icon(Icons.format_quote), title: Text(l10n.msgQuote), onTap: () => Navigator.pop(ctx, 'quote')),
          ],
          ListTile(leading: const Icon(Icons.copy), title: Text(l10n.copyText), onTap: () => Navigator.pop(ctx, 'copy')),
          if (m.own)
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: Text(l10n.msgEdit),
              subtitle: Text(l10n.msgEditHint),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
          if (retrying)
            ListTile(
              leading: const Icon(Icons.stop_circle_outlined),
              title: Text(l10n.dmStopRetry),
              subtitle: Text(radio ? l10n.dmStopRetryHintRadio : l10n.dmStopRetryHint),
              onTap: () => Navigator.pop(ctx, 'stop_retry'),
            ),
          if (m.own && m.canResend)
            ListTile(
              leading: const Icon(Icons.repeat),
              title: Text(l10n.resend),
              subtitle: Text(l10n.resendHint),
              onTap: () => Navigator.pop(ctx, 'resend'),
            ),
          ListTile(
              leading: const Icon(Icons.alt_route), title: Text(l10n.msgDetails), onTap: () => Navigator.pop(ctx, 'details')),
          if (m.packetHash != null && !lacksNow(ref, serverId, Cap.analyzers))
            ListTile(
                leading: const Icon(Icons.analytics_outlined),
                title: Text(l10n.msgAnalyzer),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => Navigator.pop(ctx, 'analyzer')),
          if (contact != null && contact.hasPosition && kind == ConversationKind.channel)
            ListTile(leading: const Icon(Icons.map_outlined), title: Text(l10n.msgShowOnMap), onTap: () => Navigator.pop(ctx, 'map')),
          if (canBlock && contact != null && !contact.ignored && kind == ConversationKind.channel)
            ListTile(
                leading: const Icon(Icons.visibility_off_outlined),
                title: Text(l10n.msgIgnore(contact.name)),
                onTap: () => Navigator.pop(ctx, 'ignore')),
          if (canBlock)
            ListTile(
              leading: Icon(Icons.block, color: Theme.of(ctx).colorScheme.error),
              title: Text(l10n.msgBlock(senderName), style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
              onTap: () => Navigator.pop(ctx, 'block'),
            ),
        ]),
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case 'reply':
      handlers.insert(replyPrefix(m.sender!));
    case 'quote':
      final q = await quoteFor(context, m.sender!, m.text);
      if (q != null) handlers.insert(q);
    case 'copy':
      await copyText(context, m.text);
    case 'edit':
      handlers.replaceWith(m.text);
    case 'resend':
      await _resend(context, ref, serverId, m);
    case 'stop_retry':
      await stopDmRetry(context, ref, serverId, m);
    case 'details':
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => MessageDetailsPage(serverId: serverId, initial: m, kind: kind, senderName: senderName),
      ));
    case 'analyzer':
      await openAnalyzer(context, ref, serverId, m.packetHash!);
    case 'map':
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => MapPage(serverId: serverId, focus: contact!.publicKey),
      ));
    case 'ignore':
      final backend = await ref.read(backendProvider(serverId).future);
      if (!context.mounted) return;
      final c = contact!;
      await runAction(context, () => backend.setContactState(c.publicKey, ignored: true),
          done: l10n.msgIgnored(c.name));
    case 'block':
      final name = senderName!;
      final ok = await confirm(context, l10n.msgBlock(name), radio ? l10n.msgBlockBodyRadio(name) : l10n.msgBlockBody(name), l10n.msgBlock(name));
      if (!ok || !context.mounted) return;
      final backend = await ref.read(backendProvider(serverId).future);
      if (!context.mounted) return;
      final done = await runAction(
        context,
        () => backend.blockSender(name: name, publicKey: contact?.publicKey ??
            (kind == ConversationKind.direct ? m.conversationId.substring(2) : null)),
        done: l10n.msgBlocked(name),
      );
      if (done && kind == ConversationKind.direct) handlers.onBlockedConversation?.call();
  }
}

/// Stops the retries of an own direct message (the server's dm.cancel_retry).
Future<void> stopDmRetry(BuildContext context, WidgetRef ref, String serverId, ChatMessage m) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final radio = ref.read(deviceProvider(serverId)) != null;
  try {
    final backend = await ref.read(backendProvider(serverId).future);
    final stopped = await backend.cancelDmRetry(m.id);
    messenger.showSnackBar(SnackBar(content: Text(stopped
            ? l10n.dmRetryStopped
            : radio
                ? l10n.dmRetryNotRunningRadio
                : l10n.dmRetryNotRunning)));
  } catch (e) {
    if (!context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
  }
}

/// The text "quote" puts into the composer; a message over the quote length
/// asks whole or shortened (quoteTo). Null: cancelled.
Future<String?> quoteFor(BuildContext context, String name, String text,
    {int maxBytes = quoteMaxBytesDefault}) async {
  if (utf8.encode(text).length <= maxBytes) return quoteBlock(name, text);
  final l10n = AppLocalizations.of(context);
  final preview = truncateToBytes(text, 60);
  final bytes = TextEditingController(text: '$maxBytes');
  final choice = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.quoteTitle),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.quoteBody(maxBytes)),
        const SizedBox(height: 8),
        Text(preview.length < text.length ? '$preview...' : preview,
            style: const TextStyle(fontStyle: FontStyle.italic)),
        const SizedBox(height: 12),
        TextField(
          controller: bytes,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l10n.quoteBytes, isDense: true),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
        TextButton(onPressed: () => Navigator.pop(c, 'full'), child: Text(l10n.quoteFull)),
        FilledButton(onPressed: () => Navigator.pop(c, 'short'), child: Text(l10n.quoteShort)),
      ],
    ),
  );
  final n = int.tryParse(bytes.text);
  Future<void>.delayed(const Duration(milliseconds: 500), bytes.dispose);
  return switch (choice) {
    'full' => quoteBlock(name, text),
    'short' => quoteBlock(name, '${truncateToBytes(text, (n == null || n <= 0) ? maxBytes : n)}...'),
    _ => null,
  };
}

Future<void> _resend(BuildContext context, WidgetRef ref, String serverId, ChatMessage m) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final age = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(m.ts * 1000));
  final radio = ref.read(deviceProvider(serverId)) != null;
  if (age > (radio ? resendTooLate : resendStaleAfter)) {
    final ok = await confirm(context, l10n.resendStaleTitle, l10n.resendStaleBody(agoText(l10n, m.ts)), l10n.resend);
    if (!ok) return;
  }
  final backend = await ref.read(backendProvider(serverId).future);
  final err = await backend.resend(m.id);
  messenger.showSnackBar(SnackBar(content: Text(switch (err) {
    null => l10n.resendDone,
    // A radio's codes have words of their own; a server's are shown as they are.
    _ when radio => actionErrorText(l10n, ActionFailed(err, maybeDone: err == 'radio_timeout')),
    _ => l10n.resendFailed(err),
  })));
}

/// The default analyzer, the only one, or a choice (openMessageAnalyzer).
Future<void> openAnalyzer(BuildContext context, WidgetRef ref, String serverId, String packetHash) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final backend = await ref.read(backendProvider(serverId).future);
  List<AnalyzerLink> list;
  try {
    list = await backend.analyzers();
  } catch (e) {
    if (context.mounted) messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    return;
  }
  if (!context.mounted) return;
  if (list.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.msgAnalyzerNone)));
    return;
  }
  AnalyzerLink? pick;
  for (final a in list) {
    if (a.isDefault) pick = a;
  }
  if (pick == null && list.length == 1) pick = list.single;
  if (pick == null) {
    final sorted = [...list]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    pick = await showDialog<AnalyzerLink>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(l10n.msgAnalyzer),
        children: [
          for (final a in sorted)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, a),
              child: Row(children: [
                const Icon(Icons.analytics_outlined, size: 20),
                const SizedBox(width: 12),
                Flexible(child: Text(a.name)),
              ]),
            ),
        ],
      ),
    );
  }
  if (pick == null || !context.mounted) return;
  final uri = Uri.tryParse(pick.urlFor(packetHash));
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.linkFailed)));
    return;
  }
  await openExternal(context, uri);
}

/// An own direct message that went through repeaters: its route can be
/// drawn.
bool hasDmRoute(ChatMessage m) =>
    m.own && !m.isChannel && routeSegments(m.deliveryPath, m.deliveryHashSize ?? m.hashSize).isNotEmpty;

/// The route of an own direct message on the route map: one path, from our
/// radio to the contact (T22).
Future<void> openDmRoute(BuildContext context, String serverId, ChatMessage m) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RouteMapPage(
        serverId: serverId,
        message: m,
        copy: 0,
        details: MessageDetails(
          message: m,
          echoes: [EchoInfo(path: m.deliveryPath, hashSize: m.deliveryHashSize ?? m.hashSize)],
        ),
      ),
    ));

/// The message as the server has it now, with every copy heard and the
/// path each came by; a routed copy opens on the map (stage 4.9).
class MessageDetailsPage extends ConsumerStatefulWidget {
  const MessageDetailsPage({
    super.key,
    required this.serverId,
    required this.initial,
    required this.kind,
    this.senderName,
  });
  final String serverId;
  final ChatMessage initial;
  final ConversationKind kind;
  final String? senderName;

  @override
  ConsumerState<MessageDetailsPage> createState() => _MessageDetailsPageState();
}

class _MessageDetailsPageState extends ConsumerState<MessageDetailsPage> {
  late Future<MessageDetails> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ref.read(backendProvider(widget.serverId).future).then((b) => b.messageDetails(widget.initial.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final copies = !capabilitiesNow(ref, widget.serverId).lacks(Cap.messageDetails);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.detailsTitle), actions: [
        if (copies && (widget.initial.isChannel || _dmCopies(widget.initial)))
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: l10n.routeMapShow,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => RouteMapPage(serverId: widget.serverId, message: widget.initial),
            )),
          ),
      ]),
      body: FutureBuilder<MessageDetails>(
        future: _future,
        builder: (context, snap) {
          final d = snap.data;
          final m = d?.message ?? widget.initial;
          return RefreshIndicator(
            onRefresh: () async {
              setState(_load);
              await _future.catchError((_) => const MessageDetails(message: ChatMessage(id: '', conversationId: '', text: '', ts: 0, own: false), echoes: []));
            },
            child: ListView(padding: EdgeInsets.fromLTRB(0, 8, 0, 8 + MediaQuery.paddingOf(context).bottom), children: [
              ..._facts(context, l10n, m, d),
              if (snap.hasError)
                ListTile(
                  leading: Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
                  title: Text(l10n.detailsFailed(actionErrorText(l10n, snap.error!))),
                ),
              if (snap.connectionState != ConnectionState.done)
                const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
              if (d != null && copies && (m.isChannel || (_dmCopies(m) && d.echoes.isNotEmpty))) ..._echoes(context, l10n, m, d),
            ]),
          );
        },
      ),
    );
  }

  List<Widget> _facts(BuildContext context, AppLocalizations l10n, ChatMessage m, MessageDetails? d) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    String full(int ts) => DateFormat.yMd(locale).add_Hms().format(DateTime.fromMillisecondsSinceEpoch(ts * 1000));
    final colors = ChatColors.of(context);
    Widget row(String label, String value, {Widget? trailing, Color? color, VoidCallback? onTap, bool mono = false}) =>
        ListTile(
          dense: true,
          title: Text(label, style: Theme.of(context).textTheme.bodySmall),
          subtitle: Text(value,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: color, fontFamily: mono ? 'monospace' : null)),
          trailing: trailing,
          onTap: onTap,
        );
    final senderTs = d?.senderTs;
    return [
      row(l10n.detailsSender, m.own ? l10n.you : (widget.senderName ?? m.sender ?? '')),
      row(m.own ? l10n.detailsSentAt : l10n.detailsTime, full(m.ts)),
      if (!m.own && senderTs != null && senderTs != m.ts) row(l10n.detailsSenderClock, full(senderTs)),
      if (m.snr != null) row(l10n.detailsSnr, '${m.snr!.toStringAsFixed(1)} dB'),
      if (m.rssi != null) row(l10n.detailsRssi, '${m.rssi} dBm'),
      if (m.hops != null && !m.own) row(l10n.detailsHops, l10n.hops(m.hops!)),
      if (m.hashSize != null) row(l10n.detailsHashSize, l10n.hashBytes(m.hashSize!), color: colors.hash(m.hashSize)),
      if (m.region != null && m.region!.isNotEmpty) row(l10n.detailsRegion, m.region!),
      if (m.packetHash != null)
        row(l10n.detailsPacketHash, m.packetHash!,
            trailing: IconButton(icon: const Icon(Icons.copy, size: 18), onPressed: () => copyText(context, m.packetHash!))),
      if (m.own && !m.isChannel && m.deliveryStatus != null)
        row(
          l10n.detailsDelivery,
          [
            switch (m.deliveryStatus) {
              'delivered' => l10n.deliveryDelivered,
              'failed' => l10n.deliveryFailed,
              _ => l10n.deliveryPending,
            },
            if (m.deliveryAttempt != null && m.deliveryMaxAttempts != null)
              l10n.detailsAttempt(m.deliveryAttempt!, m.deliveryMaxAttempts!),
          ].join(', '),
        ),
      // The way a delivered DM went, on the map as a channel copy is (T22).
      if (hasDmRoute(m))
        row(
          l10n.detailsRoute,
          routeSegments(m.deliveryPath, m.deliveryHashSize ?? m.hashSize).join(' \u2192 '),
          mono: true,
          trailing: Icon(Icons.map_outlined, size: 20, semanticLabel: l10n.routeMapOpen),
          onTap: () => openDmRoute(context, widget.serverId, m),
        ),
    ];
  }

  List<Widget> _echoes(BuildContext context, AppLocalizations l10n, ChatMessage m, MessageDetails d) {
    final colors = ChatColors.of(context);
    final small = Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.meta);
    final views = echoViews(m, d.echoes);
    final out = <Widget>[
      const Divider(),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: Text('${l10n.detailsPaths} (${views.length})', style: Theme.of(context).textTheme.titleSmall),
      ),
    ];
    if (m.own) {
      final reps = echoRepeaters(d.echoes, m.hashSize);
      if (reps.isNotEmpty) {
        out.add(ListTile(dense: true, title: Text('${l10n.detailsRepeatedBy}: ${reps.join(', ')}')));
      }
    }
    if (views.isEmpty) out.add(ListTile(title: Text(noCopiesText(l10n, d.noCopies) ?? l10n.detailsEchoesNone)));
    for (var i = 0; i < views.length; i++) {
      final v = views[i];
      final e = d.echoes[i];
      final route = v.damaged
          ? l10n.routeDamaged
          : v.direct
              ? l10n.routeDirect
              : v.segments.join(' \u2192 ');
      final detail = [
        'SNR: ${v.snr == null ? '?' : '${v.snr!.toStringAsFixed(1)} dB'}',
        l10n.hops(v.hops),
        l10n.hashBytesShort(v.hashSize),
        if (e.rssi != null) 'RSSI: ${e.rssi} dBm',
        if (e.ts != null) chatTimeShort(context, e.ts!),
      ].join(' | ');
      out.add(ListTile(
        dense: true,
        leading: Icon(v.delivered ? Icons.check_circle : Icons.alt_route,
            color: v.delivered ? colors.echo : colors.meta, size: 20),
        title: Text(route, style: const TextStyle(fontFamily: 'monospace')),
        subtitle: Text.rich(TextSpan(children: [
          TextSpan(text: detail),
          if (v.delivered) TextSpan(text: ' · ${l10n.routeDelivered}', style: TextStyle(color: colors.echo)),
        ]), style: small),
        // A routed copy opens on the map (the web UI's path popup opens the
        // analyzer map); copying moved to the icon.
        trailing: v.segments.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.copy, size: 18),
                tooltip: l10n.routeMapCopyRoute,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: v.segments.join(',')));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.routeCopied)));
                  }
                },
              ),
        onTap: v.segments.isEmpty
            ? null
            : () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => RouteMapPage(serverId: widget.serverId, message: m, copy: i, details: d),
                )),
      ));
    }
    if (d.hasMore) out.add(ListTile(dense: true, title: Text(l10n.detailsMore, style: small)));
    return out;
  }
}

/// An incoming DM whose copies the server correlated (revision 13, T23:
/// echoes stays null otherwise, and on older servers).
bool _dmCopies(ChatMessage m) => !m.isChannel && !m.own && m.echoes != null;

/// Why the copies of a message are not known; null: they are.
String? noCopiesText(AppLocalizations l10n, NoCopies? why) => switch (why) {
      NoCopies.missed => l10n.copiesMissed,
      NoCopies.tooLong => l10n.copiesTooLong,
      null => null,
    };

/// HH:mm:ss of a message or a copy heard; with the date when not of today.
String chatTimeShort(BuildContext context, int ts, {DateTime? now}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final at = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
  return (DateUtils.isSameDay(at, now ?? DateTime.now()) ? DateFormat.Hms(locale) : DateFormat.yMd(locale).add_Hms())
      .format(at);
}
