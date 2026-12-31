import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/net/http.dart';
import '../../l10n/app_localizations.dart';
import '../channels/channel_actions.dart';
import '../contacts/contact_details_page.dart' show contactActions, ContactActionId, pushContactToRadio;
import '../common/swipe_tile.dart' show HorizontalSwipe;
import '../common/ui_helpers.dart' show actionErrorText;
import '../channels/channel_info_page.dart';
import '../rooms/room_settings_page.dart';
import '../rooms/rooms_page.dart';
import '../search/search_page.dart';
import '../notifications/notification_ui.dart';
import 'chat_bubble.dart';
import 'chat_colors.dart';
import '../map/route_map_page.dart';
import '../radio/radio_providers.dart' show regionsProvider;
import 'chat_format.dart';
import 'conversation_title.dart';
import 'message_actions.dart';
import 'message_text.dart';
import 'share_composer.dart';

/// Observes routes so a page knows when it is the one on top.
final routeObserver = RouteObserver<ModalRoute<void>>();

/// One conversation: messages from the local database (older pages loaded
/// on scroll), the sends not yet confirmed, and the composer. Opens from an
/// id alone (a notification tap knows nothing else).
class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage(
      {super.key, required this.serverId, required this.conversationId, this.focusMessageId, this.chatOrder});

  final String serverId;
  final String conversationId;

  /// Opened from the chats list: its chats in the order shown then. A
  /// horizontal swipe over the messages opens the next or previous one.
  final List<String>? chatOrder;

  /// Opened from a search result: scroll to this message and mark it.
  final String? focusMessageId;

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
  bool _mutualHintClosed = false;
  Timer? _readTimer;
  final _focus = FocusNode();

  /// read_ts when the page opened: the "New messages" line stays where it
  /// was while the marker moves on (web UI: unreadAnchorTs).
  int? _anchorReadTs;
  final _dividerKey = GlobalKey();
  bool _scrolledToDivider = false;
  bool _dividerPending = false;

  /// A search result: loaded (older pages if needed), scrolled to and
  /// highlighted for a moment.
  final _focusKey = GlobalKey();
  String? _focusId;

  /// The result is stored (loaded down to it); the build schedules the scroll
  /// once it is in the list, from where the list stood then.
  bool _focusReady = false;
  bool _focusScheduled = false;
  String? _highlightId;
  Timer? _highlightTimer;

  /// Scrolled this far from the newest message: the "newest messages" button
  /// shows (the web UI's scroll-to-bottom button).
  static const _jumpThreshold = 100.0; // the web UI: 100 px
  bool _showJump = false;

  /// Newest message the user had at the bottom of the screen; incoming ones
  /// after it are counted on the button.
  int _seenTs = 0;

  (String, String) get _key => (widget.serverId, widget.conversationId);

  /// Drafts: the backend once known (dispose cannot use ref), whether the
  /// stored draft was read (nothing is saved before, or it would be wiped),
  /// and what is stored now.
  MeshBackend? _backend;
  bool _draftLoaded = false;
  String _savedDraft = '';
  Timer? _draftTimer;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onStateChange: (s) {
      _resumed = s == AppLifecycleState.resumed;
      // Leaving the app may end it: keep the draft now.
      if (!_resumed) _saveDraft();
      _visibilityChanged();
    });
    _text.addListener(_draftChanged);
    _loadDraft();
    _scroll.addListener(_onScroll);
    // Newest page from the server (when reachable); the list shows the local
    // database at once either way.
    ref.read(backendProvider(widget.serverId).future).then((b) => b.loadConversation(widget.conversationId));
    _anchorReadTs = ref.read(conversationProvider(_key))?.readTs;
    final focus = widget.focusMessageId;
    if (focus != null) _focusOn(focus, initial: true);
    _visibilityChanged();
    // Names for @ and the sender's contact: load the contacts once if this
    // run has none yet.
    ref.read(backendProvider(widget.serverId).future).then((b) async {
      final list = await b.watchContacts().first;
      if (list.isEmpty) await b.refreshContacts();
    }).catchError((Object _) {});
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

  Future<void> _loadDraft() async {
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      _backend = b;
      final d = await b.draft(widget.conversationId);
      if (!mounted) return;
      _savedDraft = d ?? '';
      // Typed meanwhile (or a share link put in): that text wins.
      if (d != null && _text.text.isEmpty) {
        _text.value = TextEditingValue(text: d, selection: TextSelection.collapsed(offset: d.length));
      }
    } catch (_) {
      // No database (yet): drafts are a convenience, the chat works.
    } finally {
      _draftLoaded = true;
      // Text typed before the read is kept too.
      if (mounted) _draftChanged();
    }
  }

  void _draftChanged() {
    if (!_draftLoaded || _text.text == _savedDraft) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 600), _saveDraft);
  }

  /// The conversation left the list (channel deleted): keep no draft.
  bool _gone = false;

  void _saveDraft() {
    _draftTimer?.cancel();
    final b = _backend;
    final t = _text.text;
    if (!_draftLoaded || b == null || t == _savedDraft || _gone) return;
    _savedDraft = t;
    try {
      b.saveDraft(widget.conversationId, t).catchError((Object _) {});
    } catch (_) {
      // A draft that cannot be kept never breaks the chat.
    }
  }

  @override
  void dispose() {
    _saveDraft();
    _text.removeListener(_draftChanged);
    routeObserver.unsubscribe(this);
    _life.dispose();
    _readTimer?.cancel();
    _highlightTimer?.cancel();
    NotificationUi.instance.clearVisible(widget.serverId, widget.conversationId);
    _text.dispose();
    _scroll.dispose();
    _focus.dispose();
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

  /// The next ([step] 1) or previous (-1) chat of [MessagesPage.chatOrder]
  /// in place of this one (back still returns to the list). Chats gone
  /// since (a deleted channel) are skipped; at either end nothing happens.
  void _openNeighbour(int step) {
    final order = widget.chatOrder;
    if (order == null) return;
    final known = {
      for (final c in ref.read(conversationsProvider(widget.serverId)).value ?? const <ConversationSummary>[]) c.id,
    };
    final ids = [for (final id in order) if (id == widget.conversationId || known.contains(id)) id];
    final i = ids.indexOf(widget.conversationId);
    final j = i + step;
    if (i < 0 || j < 0 || j >= ids.length) {
      HapticFeedback.lightImpact();
      return;
    }
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => MessagesPage(serverId: widget.serverId, conversationId: ids[j], chatOrder: order),
      transitionsBuilder: (_, animation, _, child) => SlideTransition(
        position: Tween(begin: Offset(step > 0 ? 1 : -1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ));
  }

  void _onScroll() {
    // reverse: true, so the oldest messages are at the end of the extent.
    // After a failure only the button tries again (no snackbar per scroll).
    if (_scroll.position.extentAfter < 400 && !_olderFailed) _loadOlder();
    final away = _scroll.offset > _jumpThreshold;
    if (!away && !_dividerPending) _markSeen();
    if (away != _showJump) setState(() => _showJump = away);
  }

  /// The newest message is (about) on screen: nothing below is new any more.
  void _markSeen() {
    final list = ref.read(messagesProvider(_key)).value;
    if (list != null && list.isNotEmpty && list.last.ts > _seenTs) _seenTs = list.last.ts;
  }

  void _jumpToLatest() {
    if (!_scroll.hasClients) return;
    // A long way up: jump most of it, animate only the last screen.
    final far = _scroll.position.viewportDimension * 2;
    if (_scroll.offset > far) _scroll.jumpTo(far);
    _scroll.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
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
      if (!mounted) {
        // Left while it was being stored: dispose kept the text as a draft.
        if (_savedDraft.trim() == text) await backend.saveDraft(widget.conversationId, '');
        return;
      }
      if (_text.text.trim() == text) {
        _text.clear();
        // Sent: the draft goes now, not after the debounce.
        _saveDraft();
      }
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
    // T27: the recipient is not on the radio: put it there, then send again.
    final contact = _dmContact;
    final push = o.state == OutgoingState.failed &&
        contact != null &&
        !contact.onDevice &&
        dmNotOnRadio(o, contact) &&
        mayDo(ref, widget.serverId, Cap.contactActions);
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
          if (push)
            ListTile(
              key: const Key('outgoing-push'),
              leading: const Icon(Icons.memory),
              title: Text(l10n.pushAndSendAgain),
              onTap: () => Navigator.pop(ctx, 'push'),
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
      case 'push':
        // Its errors (no room on the radio, ...) are shown there; the
        // message then stays as it is.
        if (await pushContactToRadio(context, backend, contact!,
            radio: ref.read(deviceProvider(widget.serverId)) != null)) {
          await backend.retryOutgoing(o.clientId);
        }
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

  /// The contact of this direct chat or room (null: a channel, not known).
  Contact? get _dmContact => widget.conversationId.startsWith('d:')
      ? ref.read(contactProvider((widget.serverId, widget.conversationId.substring(2).toLowerCase()))).value
      : null;

  void _insert(String text) {
    final sel = _text.selection;
    final (t, cursor) = insertAt(_text.text, sel.start, sel.end, text);
    _text.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: cursor));
    _focus.requestFocus();
  }

  /// Puts a share token at the cursor (the web UI's insertShareToken). A
  /// token over the limit on its own is refused: cutting a key or a secret
  /// breaks it.
  void _insertShare(String token, int? max) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final bytes = byteLength(token);
    if (max != null && bytes > max) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareTooLong(bytes, max))));
      return;
    }
    final sel = _text.selection;
    final (t, cursor) = insertToken(_text.text, sel.isValid ? sel.start : -1, sel.isValid ? sel.end : -1, token);
    _text.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: cursor));
    _focus.requestFocus();
    final total = byteLength(t.trim());
    if (max != null && total > max) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareOverBudget(total, max))));
    }
  }

  void _replaceWith(String text) {
    _text.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    _focus.requestFocus();
  }

  Future<void> _messageActions(ChatMessage m, ConversationKind kind, String? name) => showMessageActions(
        context,
        ref,
        serverId: widget.serverId,
        m: m,
        kind: kind,
        conversationName: name,
        handlers: MessageActionHandlers(
          insert: _insert,
          replaceWith: _replaceWith,
          onBlockedConversation: () {
            if (mounted) Navigator.of(context).maybePop();
          },
        ),
      );

  void _openDetails(ChatMessage m, ConversationKind kind, String? name) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          // The conversation's name is the sender only in a direct chat.
          builder: (_) => MessageDetailsPage(
              serverId: widget.serverId,
              initial: m,
              kind: kind,
              senderName: kind == ConversationKind.direct ? name : m.sender),
        ),
      );

  /// The copies of a channel message on the map.
  void _openRoute(ChatMessage m) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RouteMapPage(serverId: widget.serverId, message: m)),
      );

  /// A #channel link: opens that channel, or offers to join it (owner).
  void _openChannel(String name) => openOrJoinHashtag(context, ref, widget.serverId, name);

  /// Shows a search result: loads the pages down to it, then the build
  /// scrolls to it and marks it for a moment. Also for a search made from
  /// this page (it answers the message id instead of opening another page).
  void _focusOn(String id, {bool initial = false}) {
    _highlightTimer?.cancel();
    void set() {
      _focusId = id;
      _focusReady = false;
      _focusScheduled = false;
      _highlightId = null;
      _dividerPending = true;
    }

    // initState may not call setState (the first build follows anyway).
    initial ? set() : setState(set);
    _locate(id);
  }

  Future<void> _locate(String id) async {
    Object? error;
    var found = false;
    try {
      final backend = await ref.read(backendProvider(widget.serverId).future);
      found = await backend.loadUntil(widget.conversationId, id);
    } catch (e) {
      error = e;
    }
    if (!mounted || id != _focusId) return;
    if (!found) {
      _endFocus();
      final l10n = AppLocalizations.of(context);
      final text = error == null ? l10n.searchNotLoaded : actionErrorText(l10n, error);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      return;
    }
    setState(() {
      _focusReady = true;
      _highlightId = id;
    });
  }

  /// The focus is reached or given up: nothing stays marked, the newest
  /// messages count as seen.
  void _endFocus({bool keepHighlight = false}) {
    _dividerPending = false;
    _highlightTimer?.cancel();
    if (keepHighlight) {
      _highlightTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _highlightId = null);
      });
    } else if (mounted && _highlightId != null) {
      setState(() => _highlightId = null);
    }
  }

  void _scrollToFocus(int attempt, double expected) {
    if (!mounted) return;
    if (!_scroll.hasClients) {
      if (attempt >= 20) return _endFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToFocus(attempt + 1, expected));
      return;
    }
    final pos = _scroll.position;
    // Moved by the user (not by this loop): leave them where they are.
    if ((pos.pixels - expected).abs() > 1) return _endFocus();
    final ctx = _focusKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.5);
      return _endFocus(keepHighlight: true);
    }
    if (attempt >= 2000 || pos.pixels >= pos.maxScrollExtent) return _endFocus();
    // Not built yet (lazy list): less than a screen up (built rows overlap),
    // then look again.
    final next = (pos.pixels + pos.viewportDimension * 0.8).clamp(0.0, pos.maxScrollExtent);
    _dividerPending = true;
    _scroll.jumpTo(next);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToFocus(attempt + 1, next));
  }

  /// Brings the "New messages" line into view, once, after the first build
  /// (scrollToUnreadDivider). Stops when the user scrolled meanwhile.

  void _scrollToDivider(int attempt, [double? expected]) {
    _dividerPending = false;
    if (!mounted || !_scroll.hasClients) return;
    final pos = _scroll.position;
    // Moved by the user (not by this loop): leave them where they are.
    if ((expected ?? 0) != pos.pixels && (pos.pixels - (expected ?? 0)).abs() > 1) return;
    final ctx = _dividerKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.85);
      return;
    }
    if (attempt >= 60 || pos.pixels >= pos.maxScrollExtent) return;
    // Not built yet (lazy list): one screen up, then look again.
    final next = (pos.pixels + pos.viewportDimension * 0.8).clamp(0.0, pos.maxScrollExtent);
    // Set first: the jump calls _onScroll, which must not take the way up
    // for "seen at the bottom".
    _dividerPending = true;
    _scroll.jumpTo(next);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDivider(attempt + 1, next));
  }

  /// The hint is about two companions adding each other: a room server or a
  /// repeater (a DM to one is a login or a command) needs no such thing. An
  /// unknown contact (not loaded yet) shows no hint either.
  bool _isChatContact(List<Contact>? contacts) {
    final id = widget.conversationId;
    if (contacts == null || !id.startsWith('d:')) return false;
    final key = id.substring(2).toLowerCase();
    for (final c in contacts) {
      if (c.publicKey == key) return c.type == NodeType.chat;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final conv = ref.watch(conversationProvider(_key));
    final msgs = ref.watch(messagesProvider(_key));
    final outgoing = ref.watch(outgoingProvider(_key)).value ?? const <OutgoingMessage>[];
    final limits = ref.watch(limitsProvider(widget.serverId)).value;
    // New messages while on screen: move the read marker along.
    ref.listen(messagesProvider(_key), (_, _) {
      _scheduleRead();
      // At the bottom (and not on the way to the "New messages" line): what
      // just came is seen.
      if (_scrolledToDivider && !_dividerPending && !_showJump) _markSeen();
    });
    ref.listen(conversationProvider(_key), (prev, next) {
      if ((next?.unreadCount ?? 0) > 0 && (prev?.unreadCount ?? 0) != next!.unreadCount) _scheduleRead();
    });
    final kind = conv?.kind ?? (widget.conversationId.startsWith('c:') ? ConversationKind.channel : ConversationKind.direct);
    final max = limits?.forKind(kind);
    final ownName = ref.watch(ownRadioProvider(widget.serverId)).value?.name;
    // Kept loaded for the actions (role, the sender's contact) without
    // rebuilding the page on every contact change.
    final owner = ref.watch(roleProvider(widget.serverId)).value == DeviceRole.owner;
    ref.listen(contactsProvider(widget.serverId), (_, _) {});
    // T32: an owner can put the contact (a room too) on the radio before
    // writing. Not for a contact that is unknown or still loading.
    final caps = capabilitiesNow(ref, widget.serverId);
    final offRadio = owner &&
        !caps.lacks(Cap.contactActions) &&
        widget.conversationId.startsWith('d:') &&
        ref.watch(contactProvider((widget.serverId, widget.conversationId.substring(2).toLowerCase()))
            .select((c) => c.value?.onDevice == false));
    // A channel deleted (here or elsewhere) or the radio switched: the
    // conversation left the list, so this page has nothing left to show.
    if (widget.conversationId.startsWith('c:')) {
      ref.listen(conversationProvider((widget.serverId, widget.conversationId)), (prev, next) {
        if (prev == null || next != null || !mounted) return;
        _gone = true;
        // Not necessarily on top (the channel page may be): remove this one.
        final route = ModalRoute.of(context);
        if (route != null && route.isActive) Navigator.of(context).removeRoute(route);
      });
    }
    _anchorReadTs ??= conv?.readTs;
    final name = conv?.name;
    return Scaffold(
      appBar: AppBar(
        title: Text(conv == null ? '' : conversationTitle(l10n, conv)),
        actions: [
          if (!caps.lacks(Cap.search))
            IconButton(
              tooltip: l10n.searchInChat,
              icon: const Icon(Icons.search),
              onPressed: () async {
                // A result comes back here (no second page of this chat).
                final id = await Navigator.of(context).push<String>(MaterialPageRoute(
                  builder: (_) => MessageSearchPage(serverId: widget.serverId, conversationId: widget.conversationId),
                ));
                if (id != null && mounted) _focusOn(id);
              },
            ),
          if (kind == ConversationKind.room && owner && !caps.lacks(Cap.rooms))
            IconButton(
              tooltip: l10n.roomSettings,
              icon: const Icon(Icons.tune),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => RoomSettingsPage(serverId: widget.serverId, publicKey: widget.conversationId.substring(2)),
              )),
            ),
          if (widget.conversationId.startsWith('d:'))
            _ContactMenu(serverId: widget.serverId, publicKey: widget.conversationId.substring(2)),
          if (widget.conversationId.startsWith('c:') && !caps.lacks(Cap.channelActions))
            IconButton(
              tooltip: l10n.channelInfo,
              icon: const Icon(Icons.info_outline),
              onPressed: () => openChannelInfo(context, widget.serverId, widget.conversationId),
            ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: HorizontalSwipe(
            enabled: (widget.chatOrder?.length ?? 0) > 1,
            onSwipe: _openNeighbour,
            child: msgs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) {
                if (list.isEmpty && outgoing.isEmpty) return Center(child: Text(l10n.messagesEmpty));
                final divider = unreadDividerIndex(list, _anchorReadTs ?? 0);
                // A divider above everything loaded: the list starts there
                // anyway (and scrolling would suggest history above it).
                final showDivider = divider != null;
                // Decided once, at the first build with messages; only while
                // still at the newest end (the web UI: wasAtBottom).
                if (!_scrolledToDivider && list.isNotEmpty) {
                  _scrolledToDivider = true;
                  if (_focusId != null) {
                    // Opened at a search result: what is below it counts as seen.
                    _seenTs = list.last.ts;
                  } else if (showDivider && divider > 0) {
                    _dividerPending = true;
                    // Everything below the line is new until scrolled to.
                    _seenTs = _anchorReadTs ?? 0;
                    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDivider(0));
                  } else {
                    _seenTs = list.last.ts;
                  }
                }
                final focus = _focusId;
                if (_focusReady && !_focusScheduled && focus != null && list.any((m) => m.id == focus)) {
                  _focusScheduled = true;
                  _seenTs = list.last.ts;
                  WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _scrollToFocus(0, _scroll.hasClients ? _scroll.position.pixels : 0));
                }
                final unseen = _showJump ? list.where((m) => !m.own && m.ts > _seenTs).length : 0;
                // reverse: index 0 is the newest; unconfirmed sends come first,
                // the divider right after (above) the first unread message.
                final total = outgoing.length + list.length + (showDivider ? 1 : 0) + 1;
                final listView = ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  padding: const EdgeInsets.all(8),
                  itemCount: total,
                  itemBuilder: (_, i) {
                    if (i < outgoing.length) {
                      final o = outgoing[outgoing.length - 1 - i];
                      return _OutgoingBubble(serverId: widget.serverId, o: o, onTap: () => _outgoingActions(o));
                    }
                    var j = i - outgoing.length;
                    // Newest-first position of the divider: after message
                    // [divider] (oldest-first index).
                    final dividerAt = showDivider ? list.length - divider : -1;
                    if (j == dividerAt) return UnreadDivider(key: _dividerKey);
                    if (showDivider && j > dividerAt) j--;
                    if (j < list.length) {
                      final m = list[list.length - 1 - j];
                      final bubble = MessageBubble(
                        key: ValueKey(m.id),
                        serverId: widget.serverId,
                        m: m,
                        kind: kind,
                        ownName: ownName,
                        onTap: () => _messageActions(m, kind, name),
                        onDetails: () => _openDetails(m, kind, name),
                        onRoute: caps.lacks(Cap.messageDetails)
                            ? null
                            : kind == ConversationKind.channel
                            ? () => _openRoute(m)
                            : hasDmRoute(m)
                                ? () => openDmRoute(context, widget.serverId, m)
                                : null,
                        onChannelLink: _openChannel,
                        onStopRetry: owner && !caps.lacks(Cap.cancelDmRetry) && kind == ConversationKind.direct
                            ? () => stopDmRetry(context, ref, widget.serverId, m)
                            : null,
                      );
                      if (m.id != _focusId) return bubble;
                      return KeyedSubtree(
                        key: _focusKey,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          decoration: BoxDecoration(
                            color: _highlightId == m.id
                                ? Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.6)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: bubble,
                        ),
                      );
                    }
                    return _OlderFooter(
                      loading: _loadingOlder,
                      hasOlder: _hasOlder,
                      onLoad: _loadOlder,
                    );
                  },
                );
                return Stack(children: [
                  listView,
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: AnimatedScale(
                      scale: _showJump ? 1 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: JumpToLatestButton(
                        unseen: unseen,
                        onPressed: _showJump ? _jumpToLatest : null,
                      ),
                    ),
                  ),
                ]);
              },
            ),
          ),
        ),
        // One hint at a time: off the radio comes first (a room login or an
        // answer of the contact needs it there).
        if (kind == ConversationKind.room && !offRadio)
          _RoomBanner(serverId: widget.serverId, conversationId: widget.conversationId),
        if (kind == ConversationKind.direct &&
            !offRadio &&
            !_mutualHintClosed &&
            ref.watch(contactsProvider(widget.serverId).select((a) => _isChatContact(a.value))) &&
            needsMutualHint(msgs.value))
          MaterialBanner(
            leading: const Icon(Icons.people_outline),
            content: Text(l10n.dmMutualHint),
            actions: [TextButton(onPressed: () => setState(() => _mutualHintClosed = true), child: Text(l10n.hideHint))],
          ),
        if (offRadio) _OffRadioHint(serverId: widget.serverId, publicKey: widget.conversationId.substring(2).toLowerCase()),
        _Composer(
          serverId: widget.serverId,
          conversationId: widget.conversationId,
          controller: _text,
          focus: _focus,
          max: max,
          channel: kind == ConversationKind.channel,
          busy: _sending,
          recentSenders: () {
            final l = msgs.value ?? const <ChatMessage>[];
            return [for (final m in l.reversed) if (!m.own && m.sender != null) m.sender!];
          },
          onSend: () => _send(max),
          onShare: () async {
            final token = await pickShare(context, ref, widget.serverId);
            if (token != null && mounted) _insertShare(token, max);
          },
        ),
      ]),
    );
  }
}

/// The contact's actions in a direct chat or a room (T20): the contact
/// screen's own, from [contactActions], without "Message" (this chat). Not
/// shown before the contact is known.
class _ContactMenu extends ConsumerWidget {
  const _ContactMenu({required this.serverId, required this.publicKey});
  final String serverId;
  final String publicKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contactProvider((serverId, publicKey.toLowerCase()))).value;
    if (c == null) return const SizedBox.shrink();
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final actions = [
      for (final a in contactActions(context, ref, serverId, c, owner: owner))
        if (a.id != ContactActionId.chat) a,
    ];
    return PopupMenuButton<ContactActionId>(
      tooltip: AppLocalizations.of(context).contactMenu,
      onSelected: (id) => actions.firstWhere((a) => a.id == id).run(),
      itemBuilder: (_) => [
        for (final a in actions)
          PopupMenuItem(
            value: a.id,
            child: ListTile(contentPadding: EdgeInsets.zero, leading: Icon(a.icon), title: Text(a.label)),
          ),
      ],
    );
  }
}

/// Whether a direct chat shows "both sides must add each other": nothing
/// came from the contact yet and nothing of ours was delivered, so it is not
/// known to work. Null (still loading): no.
bool needsMutualHint(List<ChatMessage>? messages) {
  if (messages == null) return false;
  return !messages.any((m) => !m.own || m.deliveryStatus == 'delivered');
}

/// Over the message field (T32): the contact is not on the radio, with the
/// action that puts it there. It goes away with the contact's change, from
/// here or from the sync; the page decides when it shows.
class _OffRadioHint extends ConsumerStatefulWidget {
  const _OffRadioHint({required this.serverId, required this.publicKey});
  final String serverId;
  final String publicKey;

  @override
  ConsumerState<_OffRadioHint> createState() => _OffRadioHintState();
}

class _OffRadioHintState extends ConsumerState<_OffRadioHint> {
  bool _busy = false;

  Future<void> _push() async {
    final contact = ref.read(contactProvider((widget.serverId, widget.publicKey))).value;
    if (_busy || contact == null) return;
    setState(() => _busy = true);
    try {
      final backend = await ref.read(backendProvider(widget.serverId).future);
      // Says how it went, also when it failed (no room on the radio, ...).
      if (mounted) {
        await pushContactToRadio(context, backend, contact,
            radio: ref.read(deviceProvider(widget.serverId)) != null);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      key: const Key('off-radio-hint'),
      color: theme.colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.fromLTRB(12, 2, 4, 2),
      child: Row(children: [
        SizedBox.square(
          dimension: 20,
          child: _busy
              ? const Padding(padding: EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(Icons.memory, size: 20, color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(width: 8),
        Expanded(flex: 3, child: Text(l10n.dmNotOnRadioHint, style: theme.textTheme.bodySmall)),
        const SizedBox(width: 4),
        // Flexible: large text wraps on a narrow phone.
        Flexible(
          flex: 2,
          child: TextButton(
            key: const Key('off-radio-push'),
            onPressed: _busy ? null : _push,
            child: Text(l10n.pushToRadio, textAlign: TextAlign.center),
          ),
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
    // A stale login of the phone's own radio still lets one post.
    final radio = isRadioNow(ref, serverId);
    return MaterialBanner(
      content: Text(r.loggedIn && (!r.stale || radio) ? roomStateText(l10n, r, radio: radio) : l10n.roomLoginToPost),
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

/// Region scope of a channel's sends (the web UI's region indicator).
final channelRegionProvider = FutureProvider.autoDispose.family<String?, (String, String)>((ref, key) async {
  final backend = await ref.watch(backendProvider(key.$1).future);
  return backend.channelRegion(key.$2);
});

class _Composer extends ConsumerStatefulWidget {
  const _Composer({
    required this.serverId,
    required this.conversationId,
    required this.controller,
    required this.focus,
    required this.max,
    required this.channel,
    required this.busy,
    required this.recentSenders,
    required this.onSend,
    required this.onShare,
  });

  final String serverId;
  final String conversationId;
  final TextEditingController controller;
  final FocusNode focus;
  final int? max;
  final bool channel;
  final bool busy;

  /// Senders of this conversation, newest first (first in @ suggestions).
  final List<String> Function() recentSenders;
  final VoidCallback onSend;
  final VoidCallback onShare;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> {
  ({int start, String query})? _mention;
  bool _askedContacts = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    widget.focus.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    widget.focus.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final v = widget.controller.value;
    final cursor = v.selection.isValid && v.selection.isCollapsed ? v.selection.baseOffset : -1;
    final q = widget.focus.hasFocus ? mentionQueryAt(v.text, cursor) : null;
    setState(() => _mention = q);
    if (q != null && !_askedContacts) {
      _askedContacts = true;
      // The names come from the contacts: load them once if none are here.
      ref.read(backendProvider(widget.serverId).future).then((b) async {
        final list = await b.watchContacts().first;
        if (list.isEmpty) await b.refreshContacts();
      }).catchError((Object _) {});
    }
  }

  void _pick(String name) {
    final q = _mention;
    if (q == null) return;
    final v = widget.controller.value;
    final cursor = v.selection.baseOffset;
    final (t, at) = applyMention(v.text, q.start, cursor, name);
    widget.controller.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: at));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = widget.controller.text.trim();
    final used = utf8.encode(text).length;
    final max = widget.max;
    final over = max != null && used > max;
    // With several servers and radios: as whom this one writes (B20).
    final ownName = ref.watch(ownRadioProvider(widget.serverId)).value?.name?.trim() ?? '';
    final small = Theme.of(context).textTheme.bodySmall;
    final q = _mention;
    // What the message will show as cards (the web UI's share preview):
    // edit a token and it stops being one, and the preview says so.
    final shares = parseShares(widget.controller.text);
    List<String>? names;
    if (q != null) {
      final contacts = ref.watch(contactsProvider(widget.serverId)).value ?? const <Contact>[];
      names = mentionCandidates(q.query, widget.recentSenders(), contacts.map((c) => c.name));
    }
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (names != null)
            Card(
              margin: const EdgeInsets.only(bottom: 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: names.isEmpty
                    ? Padding(padding: const EdgeInsets.all(12), child: Text(l10n.mentionsNone, style: small))
                    : ListView(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        children: [
                          for (final n in names)
                            ListTile(
                              dense: true,
                              leading: SenderAvatar(name: n, size: 26),
                              title: Text(n),
                              onTap: () => _pick(n),
                            ),
                        ],
                      ),
              ),
            ),
          if (shares.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.sharePreview, style: small),
                const SizedBox(height: 2),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 180),
                  child: SingleChildScrollView(
                    child: Wrap(spacing: 6, runSpacing: 6, children: [
                      for (final (_, t) in shares) ShareCard(share: t, own: true, serverId: widget.serverId),
                    ]),
                  ),
                ),
              ]),
            ),
          _ComposerState2(serverId: widget.serverId, conversationId: widget.conversationId, channel: widget.channel),
          if (over)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                widget.channel ? l10n.textTooLongChannel(max) : l10n.textTooLong(max),
                style: small?.copyWith(color: scheme.error),
              ),
            ),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: IconButton(
                tooltip: l10n.shareTitle,
                onPressed: widget.onShare,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focus,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: ownName.isEmpty ? l10n.composerHint : l10n.composerHintAs(ownName),
                  hintMaxLines: 1,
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

/// Connection to the server and, in a channel, the region its sends go to.
class _ComposerState2 extends ConsumerWidget {
  const _ComposerState2({required this.serverId, required this.conversationId, required this.channel});
  final String serverId;
  final String conversationId;
  final bool channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = ChatColors.of(context);
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12);
    final link = ref.watch(statusProvider(serverId)).value?.link ?? LinkState.offline;
    final (Color dot, String label) = switch (link) {
      LinkState.live => (colors.echo, l10n.linkLive),
      LinkState.connecting => (Colors.amber, l10n.linkConnecting),
      LinkState.offline => (colors.meta, l10n.linkOffline),
      LinkState.authRevoked => (scheme.error, l10n.linkRevoked),
    };
    final region = channel && !capabilitiesNow(ref, serverId).lacks(Cap.regions) ? ref.watch(channelRegionProvider((serverId, conversationId))) : null;
    final regionName = region?.value;
    // A radio of the phone's own then sends into its default region.
    final byDefault = region != null && regionName == null && isRadioNow(ref, serverId)
        ? ref.watch(regionsProvider(serverId)).value?.where((r) => r.isDefault).firstOrNull?.name
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
      child: Row(children: [
        Icon(Icons.circle, size: 9, color: dot),
        const SizedBox(width: 5),
        Text(label, style: style),
        const Spacer(),
        if (region != null && region.hasValue)
          Tooltip(
            message: l10n.regionTitle,
            child: InkWell(
              onTap: () => openChannelInfo(context, serverId, conversationId),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.place_outlined, size: 14, color: regionName == null ? colors.meta : scheme.primary),
              const SizedBox(width: 3),
              Text(regionName ?? byDefault ?? l10n.regionNone,
                  style: style?.copyWith(color: regionName == null ? colors.meta : scheme.primary)),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// The send failed because the radio does not have the recipient: 409
/// `not_on_device` (404 `recipient_unknown` in a prefix conversation), on a
/// server before revision 14 `not_found` for a contact it only has in its
/// cache (T27).
bool dmNotOnRadio(OutgoingMessage o, Contact? contact) =>
    o.conversationId.startsWith('d:') &&
    (o.error == 'not_on_device' ||
        o.error == 'recipient_unknown' ||
        (o.error == 'not_found' && contact != null && !contact.onDevice));

/// Why an own message did not go out (or may not have), in words; a code
/// nobody meets in daily use stays as it is.
///
/// [radio]: sent over a radio of the phone's own, no server.
String outgoingReason(AppLocalizations l10n, OutgoingMessage o, Contact? contact, {bool radio = false}) {
  if (dmNotOnRadio(o, contact)) return l10n.outNotOnRadio;
  final dm = o.conversationId.startsWith('d:');
  return switch (o.error) {
    null => '?',
    'not_found' when radio => dm ? l10n.outNotOnRadio : l10n.outChannelNotOnRadio,
    'not_found' => dm ? l10n.outContactUnknown : l10n.outChannelUnknown,
    'not_connected' => l10n.outNotConnected,
    'radio_offline' => l10n.outRadioOffline,
    'radio_timeout' => l10n.outRadioTimeout,
    'radio_rejected' => l10n.outRadioRejected,
    'scope_timeout' => l10n.outScopeTimeout,
    'radio_changed' => l10n.outRadioChanged,
    'login_required' => l10n.outLoginRequired,
    'read_only' => l10n.outReadOnly,
    'forbidden' => l10n.outForbidden,
    final code => code,
  };
}

class _OutgoingBubble extends ConsumerWidget {
  const _OutgoingBubble({required this.serverId, required this.o, required this.onTap});
  final String serverId;
  final OutgoingMessage o;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall;
    // Only an older server's not_found needs the contact.
    final contact = o.error == 'not_found' && o.conversationId.startsWith('d:')
        ? ref.watch(contactProvider((serverId, o.conversationId.substring(2).toLowerCase()))).value
        : null;
    final reason = outgoingReason(l10n, o, contact, radio: ref.watch(deviceProvider(serverId)) != null);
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
                    child: Text('${chatTime(context, o.createdAt ~/ 1000)} · $status',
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

/// The channel page of [conversationId]. A deleted channel leaves the list
/// with the sync, and its open conversation pages close then.
Future<void> openChannelInfo(BuildContext context, String serverId, String conversationId) =>
    Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => ChannelInfoPage(serverId: serverId, conversationId: conversationId),
    ));
