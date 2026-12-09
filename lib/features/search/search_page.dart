// Search in messages (stage 4.8): every conversation this device may read,
// or one conversation. The server searches (GET /search); a result opens
// its conversation scrolled to the message.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../conversations/conversation_title.dart';
import '../conversations/messages_page.dart';

class MessageSearchPage extends ConsumerStatefulWidget {
  const MessageSearchPage({super.key, required this.serverId, this.conversationId, this.initialQuery});
  final String serverId;

  /// Only this conversation; null: all of them.
  final String? conversationId;
  final String? initialQuery;

  @override
  ConsumerState<MessageSearchPage> createState() => _MessageSearchPageState();
}

class _MessageSearchPageState extends ConsumerState<MessageSearchPage> {
  late final _query = TextEditingController(text: widget.initialQuery ?? '');
  final _scroll = ScrollController();
  Timer? _debounce;

  /// The query the shown results are for; a newer search drops older answers.
  String _shown = '';
  int _generation = 0;
  List<SearchHit> _hits = const [];
  String? _next;
  bool _truncated = false;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    if (_query.text.trim().isNotEmpty) _search();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _search);
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 300) _more();
  }

  /// The server takes at most 200 characters; a lone short word finds too much.
  static String _clean(String q) {
    final t = q.trim();
    final r = t.runes;
    return r.length > 200 ? String.fromCharCodes(r.take(200)) : t;
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final q = _clean(_query.text);
    if (q == _shown && _error == null) return;
    final gen = ++_generation;
    setState(() {
      _shown = q;
      _hits = const [];
      _next = null;
      _truncated = false;
      _error = null;
      _loading = q.isNotEmpty;
    });
    if (q.isEmpty) return;
    await _page(gen, q, null);
  }

  Future<void> _more() async {
    // After a failure only the retry button asks again (not every scroll).
    if (_loading || _error != null || _next == null || _shown.isEmpty) return;
    setState(() => _loading = true);
    await _page(_generation, _shown, _next);
  }

  Future<void> _page(int gen, String q, String? before) async {
    try {
      final backend = await ref.read(backendProvider(widget.serverId).future);
      final r = await backend.searchMessages(q, conversationId: widget.conversationId, before: before);
      if (!mounted || gen != _generation) return;
      setState(() {
        _hits = [..._hits, ...r.hits];
        _next = r.next;
        _truncated = _truncated || r.truncated;
        _loading = false;
      });
      // A short page with more behind it: fill the screen.
      if (r.next != null && r.hits.length < 10) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _scroll.hasClients && _scroll.position.extentAfter < 300) _more();
        });
      }
    } catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final convs = ref.watch(conversationsProvider(widget.serverId)).value ?? const <ConversationSummary>[];
    final byId = {for (final c in convs) c.id: c};
    final scope = widget.conversationId == null ? null : byId[widget.conversationId];
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _query,
          autofocus: widget.initialQuery == null,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: scope == null ? l10n.searchMessagesHint : l10n.searchInChatHint(conversationTitle(l10n, scope)),
            border: InputBorder.none,
          ),
          onChanged: _changed,
          onSubmitted: (_) => _search(),
        ),
        actions: [
          if (_query.text.isNotEmpty)
            IconButton(
              tooltip: l10n.clear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _query.clear();
                _search();
              },
            ),
        ],
      ),
      body: _body(l10n, byId),
    );
  }

  Widget _body(AppLocalizations l10n, Map<String, ConversationSummary> byId) {
    if (_shown.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Text(l10n.searchMessagesIntro, textAlign: TextAlign.center),
      );
    }
    final children = <Widget>[
      if (_truncated)
        MaterialBanner(
          leading: const Icon(Icons.info_outline),
          content: Text(l10n.searchTruncated),
          actions: const [SizedBox.shrink()],
        ),
      for (final h in _hits)
        _HitTile(
          serverId: widget.serverId,
          hit: h,
          conv: byId[h.conversationId],
          // Searching one chat: the result goes back to that chat's page.
          inChat: widget.conversationId != null,
        ),
      if (_loading) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
      if (_error != null)
        ListTile(
          leading: const Icon(Icons.error_outline),
          title: Text(_errorText(l10n, _error!)),
          trailing: IconButton(
            tooltip: l10n.retry,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (_hits.isEmpty) {
                _shown = '';
                _search();
              } else {
                setState(() => _error = null);
                _more();
              }
            },
          ),
        ),
      if (!_loading && _error == null && _hits.isEmpty)
        Padding(padding: const EdgeInsets.all(32), child: Text(l10n.searchNoResults, textAlign: TextAlign.center)),
      if (!_loading && _error == null && _next != null)
        Center(child: TextButton(onPressed: _more, child: Text(l10n.searchMore))),
    ];
    return ListView(controller: _scroll, children: children);
  }

  static String _errorText(AppLocalizations l10n, Object e) => switch (e) {
        ActionFailed(code: 'busy') => l10n.searchBusy,
        ActionFailed(code: 'invalid_request') => l10n.searchInvalid,
        _ => actionErrorText(l10n, e),
      };
}

class _HitTile extends StatelessWidget {
  const _HitTile({required this.serverId, required this.hit, required this.conv, required this.inChat});
  final String serverId;
  final SearchHit hit;
  final ConversationSummary? conv;
  final bool inChat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final who = hit.own ? l10n.searchYou : (hit.sender ?? conv?.name ?? '');
    final where = !inChat ? (conv == null ? l10n.searchUnknownChat : conversationTitle(l10n, conv!)) : null;
    final t = DateTime.fromMillisecondsSinceEpoch(hit.ts * 1000);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final open = hit.conversationId;
    return ListTile(
      leading: Icon(switch (conv?.kind) {
        ConversationKind.channel => Icons.tag,
        ConversationKind.room => Icons.forum,
        ConversationKind.direct => Icons.person,
        _ => Icons.chat_bubble_outline,
      }),
      title: Text([?where, who].where((s) => s.isNotEmpty).join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text.rich(highlightedSnippet(hit, theme), maxLines: 3, overflow: TextOverflow.ellipsis),
      trailing: Text(DateFormat.yMd(locale).add_Hm().format(t), style: theme.textTheme.bodySmall),
      onTap: open == null
          ? null
          : inChat
              ? () => Navigator.pop(context, hit.messageId)
              : () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => MessagesPage(serverId: serverId, conversationId: open, focusMessageId: hit.messageId),
              )),
    );
  }
}

/// The snippet with the matched parts in bold. The ranges count Unicode code
/// points (the server's), Dart strings count UTF-16 units.
TextSpan highlightedSnippet(SearchHit hit, ThemeData theme) {
  final runes = hit.snippet.runes.toList();
  final style = TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary);
  final spans = <TextSpan>[];
  var at = 0;
  final ranges = [...hit.ranges]..sort((a, b) => a.$1.compareTo(b.$1));
  for (final (s0, e0) in ranges) {
    final s = s0.clamp(at, runes.length);
    final e = e0.clamp(s, runes.length);
    if (s > at) spans.add(TextSpan(text: String.fromCharCodes(runes.sublist(at, s))));
    if (e > s) spans.add(TextSpan(text: String.fromCharCodes(runes.sublist(s, e)), style: style));
    at = e;
  }
  if (at < runes.length) spans.add(TextSpan(text: String.fromCharCodes(runes.sublist(at))));
  return TextSpan(children: spans);
}
