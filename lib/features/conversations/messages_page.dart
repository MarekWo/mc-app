import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/net/http.dart';
import '../../l10n/app_localizations.dart';
import '../rooms/rooms_page.dart';
import '../notifications/notification_ui.dart';
import 'conversation_title.dart';

/// Observes routes so a page knows when it is the one on top.
final routeObserver = RouteObserver<ModalRoute<void>>();

/// One conversation: messages from the local database (older pages loaded
/// on scroll), the sends not yet confirmed, and the composer. Opens from an
/// id alone (a notification tap knows nothing else).
class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key, required this.serverId, required this.conversationId});

  final String serverId;
  final String conversationId;

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> with RouteAware {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  late final AppLifecycleListener _life;
  bool _onTop = true;
  bool _resumed = WidgetsBinding.instance.lifecycleState == null ||
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  bool _loadingOlder = false;
  bool _olderFailed = false;
  bool _hasOlder = true;
  bool _sending = false;
  Timer? _readTimer;

  (String, String) get _key => (widget.serverId, widget.conversationId);

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onStateChange: (s) {
      _resumed = s == AppLifecycleState.resumed;
      _visibilityChanged();
    });
    _scroll.addListener(_onScroll);
    // Newest page from the server (when reachable); the list shows the local
    // database at once either way.
    ref.read(backendProvider(widget.serverId).future).then((b) => b.loadConversation(widget.conversationId));
    _visibilityChanged();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void didPushNext() {
    _onTop = false;
    _visibilityChanged();
  }

  @override
  void didPopNext() {
    _onTop = true;
    _visibilityChanged();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _life.dispose();
    _readTimer?.cancel();
    NotificationUi.instance.clearVisible(widget.serverId, widget.conversationId);
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _visible => _onTop && _resumed;

  void _visibilityChanged() {
    if (_visible) {
      NotificationUi.instance.setVisible(widget.serverId, widget.conversationId);
      NotificationUi.instance.cancelConversation(widget.serverId, widget.conversationId);
      _scheduleRead();
    } else {
      NotificationUi.instance.clearVisible(widget.serverId, widget.conversationId);
    }
  }

  /// Moves the read marker to the newest shown message, only while the
  /// conversation is really on screen and has something unread.
  void _scheduleRead() {
    _readTimer?.cancel();
    _readTimer = Timer(const Duration(milliseconds: 600), () async {
      if (!mounted || !_visible) return;
      final conv = ref.read(conversationProvider(_key));
      final msgs = ref.read(messagesProvider(_key)).value;
      if (conv == null || conv.unreadCount == 0 || msgs == null || msgs.isEmpty) return;
      final backend = await ref.read(backendProvider(widget.serverId).future);
      await backend.markRead(widget.conversationId, msgs.last.id);
    });
  }

  void _onScroll() {
    // reverse: true, so the oldest messages are at the end of the extent.
    // After a failure only the button tries again (no snackbar per scroll).
    if (_scroll.position.extentAfter < 400 && !_olderFailed) _loadOlder();
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_hasOlder) return;
    setState(() => _loadingOlder = true);
    try {
      final backend = await ref.read(backendProvider(widget.serverId).future);
      final more = await backend.loadOlder(widget.conversationId);
      if (mounted) {
        setState(() {
          _hasOlder = more;
          _olderFailed = false;
        });
      }
    } catch (e) {
      _olderFailed = true;
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.olderFailed(describeError(e)))));
      }
    } finally {
      if (mounted) setState(() => _loadingOlder = false);
    }
  }

  Future<void> _send(int? max) async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    if (max != null && utf8.encode(text).length > max) return;
    setState(() => _sending = true);
    try {
      final backend = await ref.read(backendProvider(widget.serverId).future);
      // Stored in the outbox first; only then is the text taken away.
      await backend.send(widget.conversationId, text);
      if (_text.text.trim() == text) _text.clear();
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.outgoingFailed(describeError(e)))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _outgoingActions(OutgoingMessage o) async {
    final l10n = AppLocalizations.of(context);
    final backend = await ref.read(backendProvider(widget.serverId).future);
    if (!mounted) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (o.state == OutgoingState.stalled)
            ListTile(
              leading: const Icon(Icons.refresh),
              title: Text(l10n.retry),
              onTap: () => Navigator.pop(ctx, 'retry'),
            ),
          if (o.state == OutgoingState.failed || o.state == OutgoingState.unknown)
            ListTile(
              leading: const Icon(Icons.send),
              title: Text(l10n.sendAgain),
              onTap: () => Navigator.pop(ctx, 'again'),
            ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: Text(l10n.copyText),
            onTap: () => Navigator.pop(ctx, 'copy'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.discard),
            onTap: () => Navigator.pop(ctx, 'discard'),
          ),
        ]),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'retry':
        await backend.retryOutgoing(o.clientId);
      case 'again':
        if (o.state == OutgoingState.unknown) {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.sendAgainTitle),
              content: Text(l10n.sendAgainBody),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.sendAgain)),
              ],
            ),
          );
          if (ok != true) return;
        }
        await backend.retryOutgoing(o.clientId);
      case 'copy':
        await Clipboard.setData(ClipboardData(text: o.text));
      case 'discard':
        await backend.discardOutgoing(o.clientId);
    }
  }

  Future<void> _messageActions(ChatMessage m) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.copy),
            title: Text(l10n.copyText),
            onTap: () => Navigator.pop(ctx, 'copy'),
          ),
          if (m.own && m.canResend)
            ListTile(
              leading: const Icon(Icons.repeat),
              title: Text(l10n.resend),
              subtitle: Text(l10n.resendHint),
              onTap: () => Navigator.pop(ctx, 'resend'),
            ),
        ]),
      ),
    );
    switch (action) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: m.text));
        messenger.showSnackBar(SnackBar(content: Text(l10n.copied)));
      case 'resend':
        final backend = await ref.read(backendProvider(widget.serverId).future);
        final err = await backend.resend(m.id);
        messenger.showSnackBar(
            SnackBar(content: Text(err == null ? l10n.resendDone : l10n.resendFailed(err))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final conv = ref.watch(conversationProvider(_key));
    final msgs = ref.watch(messagesProvider(_key));
    final outgoing = ref.watch(outgoingProvider(_key)).value ?? const <OutgoingMessage>[];
    final limits = ref.watch(limitsProvider(widget.serverId)).value;
    // New messages while on screen: move the read marker along.
    ref.listen(messagesProvider(_key), (_, _) => _scheduleRead());
    ref.listen(conversationProvider(_key), (prev, next) {
      if ((next?.unreadCount ?? 0) > 0 && (prev?.unreadCount ?? 0) != next!.unreadCount) _scheduleRead();
    });
    final kind = conv?.kind ?? (widget.conversationId.startsWith('c:') ? ConversationKind.channel : ConversationKind.direct);
    final max = limits?.forKind(kind);
    return Scaffold(
      appBar: AppBar(title: Text(conv == null ? '' : conversationTitle(l10n, conv))),
      body: Column(children: [
        Expanded(
          child: msgs.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (list) {
              if (list.isEmpty && outgoing.isEmpty) return Center(child: Text(l10n.messagesEmpty));
              // reverse: index 0 is the newest; unconfirmed sends come first.
              final total = outgoing.length + list.length + 1;
              return ListView.builder(
                controller: _scroll,
                reverse: true,
                padding: const EdgeInsets.all(8),
                itemCount: total,
                itemBuilder: (_, i) {
                  if (i < outgoing.length) {
                    final o = outgoing[outgoing.length - 1 - i];
                    return _OutgoingBubble(o: o, onTap: () => _outgoingActions(o));
                  }
                  final j = i - outgoing.length;
                  if (j < list.length) {
                    final m = list[list.length - 1 - j];
                    return _Bubble(m: m, onLongPress: () => _messageActions(m));
                  }
                  return _OlderFooter(
                    loading: _loadingOlder,
                    hasOlder: _hasOlder,
                    onLoad: _loadOlder,
                  );
                },
              );
            },
          ),
        ),
        if (kind == ConversationKind.room) _RoomBanner(serverId: widget.serverId, conversationId: widget.conversationId),
        _Composer(
          controller: _text,
          max: max,
          channel: kind == ConversationKind.channel,
          busy: _sending,
          onSend: () => _send(max),
        ),
      ]),
    );
  }
}

/// A room whose posts cannot be sent now (not logged in, stale session,
/// guest): says so, with a login for owners.
class _RoomBanner extends ConsumerWidget {
  const _RoomBanner({required this.serverId, required this.conversationId});
  final String serverId;
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rooms = ref.watch(roomsProvider(serverId)).value;
    RoomInfo? room;
    for (final r in rooms ?? const <RoomInfo>[]) {
      if (r.conversationId == conversationId) room = r;
    }
    if (room == null || (room.canPost && !room.stale)) return const SizedBox.shrink();
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final r = room;
    return MaterialBanner(
      content: Text(r.loggedIn && !r.stale ? roomStateText(l10n, r) : l10n.roomLoginToPost),
      actions: [
        if (owner)
          TextButton(onPressed: () => roomLogin(context, ref, serverId, r), child: Text(l10n.login))
        else
          const SizedBox.shrink(),
      ],
    );
  }
}

class _OlderFooter extends StatelessWidget {
  const _OlderFooter({required this.loading, required this.hasOlder, required this.onLoad});
  final bool loading;
  final bool hasOlder;
  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: loading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : hasOlder
                ? IconButton(onPressed: onLoad, icon: const Icon(Icons.expand_less))
                : Text(l10n.noOlder, style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }
}

class _Composer extends StatefulWidget {
  const _Composer({
    required this.controller,
    required this.max,
    required this.channel,
    required this.busy,
    required this.onSend,
  });

  final TextEditingController controller;
  final int? max;
  final bool channel;
  final bool busy;
  final VoidCallback onSend;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = widget.controller.text.trim();
    final used = utf8.encode(text).length;
    final max = widget.max;
    final over = max != null && used > max;
    final small = Theme.of(context).textTheme.bodySmall;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (over)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                widget.channel ? l10n.textTooLongChannel(max) : l10n.textTooLong(max),
                style: small?.copyWith(color: scheme.error),
              ),
            ),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.composerHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                  counterText: used == 0
                      ? ''
                      : max == null
                          ? l10n.byteCounterNoLimit(used)
                          : l10n.byteCounter(used, max),
                  counterStyle: small?.copyWith(color: over ? scheme.error : null),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: IconButton.filled(
                tooltip: l10n.send,
                onPressed: text.isEmpty || over || widget.busy ? null : widget.onSend,
                icon: const Icon(Icons.send),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

String _time(BuildContext context, int tsSeconds) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMd(locale).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(tsSeconds * 1000));
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.m, required this.onLongPress});
  final ChatMessage m;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall;
    final meta = [
      _time(context, m.ts),
      if (m.hops != null && !m.own) l10n.hops(m.hops!),
      if (m.own && m.echoes != null && m.echoes! > 0) l10n.echoes(m.echoes!),
      if (m.own && m.deliveryStatus != null)
        switch (m.deliveryStatus) {
          'delivered' => l10n.deliveryDelivered,
          'failed' => l10n.deliveryFailed,
          _ => l10n.deliveryPending,
        },
    ].join(' · ');
    final failed = m.own && m.deliveryStatus == 'failed';
    return Align(
      alignment: m.own ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
        child: Card(
          color: m.own ? scheme.primaryContainer : scheme.surfaceContainerHigh,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (!m.own && m.sender != null)
                  Text(m.sender!, style: small?.copyWith(fontWeight: FontWeight.bold)),
                if (m.own) Text(l10n.you, style: small?.copyWith(fontWeight: FontWeight.bold)),
                Text(m.text),
                const SizedBox(height: 4),
                Text(meta, style: small?.copyWith(color: failed ? scheme.error : null)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutgoingBubble extends StatelessWidget {
  const _OutgoingBubble({required this.o, required this.onTap});
  final OutgoingMessage o;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall;
    final reason = o.error ?? '?';
    final (status, bad) = switch (o.state) {
      OutgoingState.sending => (l10n.outgoingSending, false),
      OutgoingState.stalled => (l10n.outgoingStalled, true),
      OutgoingState.unknown => (l10n.outgoingUnknown(reason), true),
      OutgoingState.failed => (l10n.outgoingFailed(reason), true),
    };
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
        child: Card(
          color: scheme.primaryContainer.withValues(alpha: 0.6),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.you, style: small?.copyWith(fontWeight: FontWeight.bold)),
                Text(o.text),
                const SizedBox(height: 4),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (o.state == OutgoingState.sending)
                    const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 1.5)),
                    ),
                  Flexible(
                    child: Text('${_time(context, o.createdAt ~/ 1000)} · $status',
                        style: small?.copyWith(color: bad ? scheme.error : null)),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
