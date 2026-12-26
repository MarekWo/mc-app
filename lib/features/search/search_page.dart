// Search in messages (stage 4.8): every conversation this device may read,
// or one conversation. The server searches (GET /search), for a radio the
// phone in what it has stored; a result opens
// its conversation scrolled to the message.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../conversations/conversation_title.dart';
import '../conversations/messages_page.dart';
import 'message_search.dart';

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
  late final _search = MessageSearch(
    backend: () => ref.read(backendProvider(widget.serverId).future),
    conversationId: widget.conversationId,
  );

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _search.addListener(_changed);
    if (_query.text.trim().isNotEmpty) _search.type(_query.text, now: true);
  }

  @override
  void dispose() {
    _search.dispose();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    // A short page with more behind it: fill the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients && _scroll.position.extentAfter < 300) _search.more();
    });
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 300) _search.more();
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
          onChanged: _search.type,
          onSubmitted: (q) => _search.type(q, now: true),
        ),
        actions: [
          if (_query.text.isNotEmpty)
            IconButton(
              tooltip: l10n.clear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _query.clear();
                _search.type('', now: true);
              },
            ),
        ],
      ),
      body: _search.shown.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                widget.conversationId == null ? l10n.searchMessagesIntro : l10n.searchInChatIntro,
                textAlign: TextAlign.center,
              ),
            )
          : ListView(
              controller: _scroll,
              children: searchResultTiles(context, widget.serverId, _search, byId, inChat: widget.conversationId != null),
            ),
    );
  }
}

/// The hits of [search] with its notes (cut short, busy, nothing found,
/// loading, more), as list rows.
List<Widget> searchResultTiles(
  BuildContext context,
  String serverId,
  MessageSearch search,
  Map<String, ConversationSummary> byId, {
  bool inChat = false,
}) {
  final l10n = AppLocalizations.of(context);
  final error = search.error;
  return [
    if (search.truncated)
      MaterialBanner(
        leading: const Icon(Icons.info_outline),
        content: Text(l10n.searchTruncated),
        actions: const [SizedBox.shrink()],
      ),
    for (final h in search.hits)
      SearchHitTile(
        serverId: serverId,
        hit: h,
        conv: byId[h.conversationId],
        // Searching one chat: the result goes back to that chat's page.
        inChat: inChat,
      ),
    if (search.loading) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
    if (error != null)
      ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(_errorText(l10n, error)),
        trailing: IconButton(tooltip: l10n.retry, icon: const Icon(Icons.refresh), onPressed: search.retry),
      ),
    if (!search.loading && error == null && search.hits.isEmpty)
      Padding(padding: const EdgeInsets.all(32), child: Text(l10n.searchNoResults, textAlign: TextAlign.center)),
    if (search.canLoadMore) Center(child: TextButton(onPressed: search.more, child: Text(l10n.searchMore))),
  ];
}

String _errorText(AppLocalizations l10n, Object e) => switch (e) {
      ActionFailed(code: 'busy') => l10n.searchBusy,
      ActionFailed(code: 'invalid_request') => l10n.searchInvalid,
      ActionFailed(code: 'no_words') => l10n.searchInvalidRadio,
      _ => actionErrorText(l10n, e),
    };

class SearchHitTile extends StatelessWidget {
  const SearchHitTile({super.key, required this.serverId, required this.hit, required this.conv, required this.inChat});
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
