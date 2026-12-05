import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';

/// Read-only view of one conversation (sending is stage 4.3).
class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key, required this.serverId, required this.conversation});

  final String serverId;
  final ConversationSummary conversation;

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  @override
  void initState() {
    super.initState();
    // Newest page from the server (when reachable); the list shows the local
    // database at once either way.
    ref
        .read(backendProvider(widget.serverId).future)
        .then((b) => b.loadConversation(widget.conversation.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final msgs = ref.watch(messagesProvider((widget.serverId, widget.conversation.id)));
    return Scaffold(
      appBar: AppBar(title: Text(widget.conversation.name)),
      body: Column(children: [
        Expanded(
          child: msgs.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (list) => list.isEmpty
                ? Center(child: Text(l10n.messagesEmpty))
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(8),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _Bubble(m: list[list.length - 1 - i]),
                  ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(l10n.readOnlyNote,
                style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.m});
  final ChatMessage m;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final small = Theme.of(context).textTheme.bodySmall;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.yMd(locale).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(m.ts * 1000));
    final meta = [
      time,
      if (m.hops != null && !m.own) l10n.hops(m.hops!),
      if (m.own && m.deliveryStatus != null)
        switch (m.deliveryStatus) {
          'delivered' => l10n.deliveryDelivered,
          'failed' => l10n.deliveryFailed,
          _ => l10n.deliveryPending,
        },
    ].join(' · ');
    return Align(
      alignment: m.own ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
        child: Card(
          color: m.own ? scheme.primaryContainer : scheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (!m.own && m.sender != null)
                Text(m.sender!, style: small?.copyWith(fontWeight: FontWeight.bold)),
              if (m.own) Text(l10n.you, style: small?.copyWith(fontWeight: FontWeight.bold)),
              SelectableText(m.text),
              const SizedBox(height: 4),
              Text(meta, style: small),
            ]),
          ),
        ),
      ),
    );
  }
}
