// The repeater's command line (WebView migration part 1, testing week T10),
// in place of the web UI's CLI pane. Like the web Console: commands go out
// as typed (custom firmware too), a history per repeater, and the transcript
// of the last commands, older ones faded above a line.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import 'op_runner.dart' show answerTime, opErrorText;
import 'repeater_console.dart';

class RepeaterConsolePage extends ConsumerStatefulWidget {
  const RepeaterConsolePage({super.key, required this.serverId, required this.publicKey, required this.name}) : own = false;

  /// The console of the phone's own radio.
  const RepeaterConsolePage.own({super.key, required this.serverId, required this.name})
      : publicKey = serverId,
        own = true;
  final bool own;
  final String serverId;
  final String publicKey;
  final String name;

  @override
  ConsumerState<RepeaterConsolePage> createState() => _RepeaterConsolePageState();
}

class _RepeaterConsolePageState extends ConsumerState<RepeaterConsolePage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();

  /// Where the entries from before this page was opened end, counted with
  /// the ones the transcript dropped since ([CliConsoleState.dropped]).
  int? _olderEnd;

  (String, String) get _key => (widget.serverId, widget.publicKey);

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  /// The name the server checks `confirm_name` against: the contact's.
  String _name(Contact? c) {
    final n = (c?.name ?? '').trim();
    return n.isNotEmpty ? n : widget.name.trim();
  }

  /// As it is now: a command may have changed it.
  Future<String> _ownName() async {
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      return (await b.radioDetails())?.name?.trim() ?? widget.name.trim();
    } catch (_) {
      return widget.name.trim();
    }
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final console = ref.read(cliConsoleProvider(_key).notifier);
    // The server drops the blanks around it; inside, it goes as typed.
    final command = _input.text.trim();
    if (command.isEmpty || ref.read(cliConsoleProvider(_key)).sending) return;
    if (cliBytes(command) > maxCliBytes) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.consoleTooLong(maxCliBytes))));
      return;
    }
    String? confirmName;
    if (widget.own ? ownLineNeedsName(command) : cliNeedsName(command)) {
      final name = widget.own ? await _ownName() : _name(ref.read(contactProvider(_key)).value);
      if (!mounted) return;
      if (name.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.consoleConfirmNoName)));
        return;
      }
      confirmName = await _askName(name, widget.own ? null : cliByButton(command));
      if (confirmName == null || !mounted) return;
    }
    _input.clear();
    await console.send(command, confirmName: confirmName);
  }

  /// The name to send along; null: not confirmed.
  Future<String?> _askName(String name, CliByButton? byButton) async {
    final l10n = AppLocalizations.of(context);
    final (title, body, ok) = switch (byButton) {
      CliByButton.ota => (l10n.consoleOtaTitle, l10n.consoleOtaBody(name), l10n.consoleOtaStart),
      CliByButton.tempRadio => (l10n.consoleTempRadioTitle, l10n.consoleTempRadioBody(name), l10n.send),
      CliByButton.clockReboot => (l10n.consoleClockRebootTitle, l10n.consoleClockRebootBody(name), l10n.send),
      null when !widget.own && !nameCanBeTyped(name) => (l10n.consoleRiskTitle, l10n.consoleRiskBody(name), l10n.send),
      null => (null, '', ''),
    };
    if (title != null) return await confirm(context, title, body, ok) ? name : null;
    return showDialog<String>(
      context: context,
      builder: (c) {
        final l10n = AppLocalizations.of(c);
        return ConfirmNameDialog(
          name: name,
          lenient: !widget.own,
          body: widget.own ? l10n.ownConsoleConfirmBody(name) : l10n.consoleConfirmBody(name),
          label: widget.own ? l10n.radioNameLabel : l10n.consoleNameLabel,
          action: l10n.send,
        );
      });
  }

  void _put(String command) {
    _input.text = command;
    _input.selection = TextSelection.collapsed(offset: command.length);
    _focus.requestFocus();
  }

  void _openFavorites() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => CliFavoritesPage(suggest: _input.text.trim()),
      ));

  Future<void> _clearHistory() async {
    final l10n = AppLocalizations.of(context);
    final body = widget.own ? l10n.ownConsoleClearHistoryBody : l10n.consoleClearHistoryBody;
    if (!await confirm(context, l10n.consoleClearHistory, body, l10n.clear)) return;
    if (!mounted) return;
    ref.read(cliConsoleProvider(_key).notifier).clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = widget.name.isEmpty ? (widget.own ? l10n.radioTitle : l10n.typeRepeater) : widget.name;
    // Watched so the name to confirm with is there before the first send.
    if (!widget.own) ref.watch(contactProvider(_key));
    ref.listen(cliConsoleProvider(_key), (was, now) {
      if (was?.memory.transcript.length != now.memory.transcript.length ||
          (was?.loaded != now.loaded) ||
          (was?.sending ?? false) != now.sending) {
        _toEnd();
      }
      if ((was?.sending ?? false) && !now.sending && mounted) _focus.requestFocus();
    });
    final st = ref.watch(cliConsoleProvider(_key));
    final t = st.memory.transcript;
    if (st.loaded) {
      if (_olderEnd == null) {
        _olderEnd = st.dropped + t.length - (st.sending ? 1 : 0);
        _toEnd();
      }
    }
    final older = ((_olderEnd ?? 0) - st.dropped).clamp(0, t.length);
    final op = st.op;
    final favorites = widget.own ? ownCliCommands : ref.watch(cliFavoritesProvider);
    final history = st.memory.history.reversed.toList();
    return Scaffold(
      appBar: AppBar(
        title: toolTitle(context, l10n.consoleTitle, name),
        actions: [
          PopupMenuButton<String>(
            key: const Key('cli-menu'),
            onSelected: (v) => switch (v) {
              'favorites' => _openFavorites(),
              'history' => _clearHistory(),
              _ => ref.read(cliConsoleProvider(_key).notifier).clearOutput(),
            },
            itemBuilder: (_) => [
              if (!widget.own) PopupMenuItem(value: 'favorites', child: Text(l10n.consoleFavorites)),
              PopupMenuItem(
                value: 'history',
                enabled: st.memory.history.isNotEmpty,
                child: Text(l10n.consoleClearHistory),
              ),
              PopupMenuItem(value: 'output', enabled: t.isNotEmpty, child: Text(l10n.consoleClearOutput)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: !st.loaded
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      key: const Key('cli-transcript'),
                      controller: _scroll,
                      padding: const EdgeInsets.all(12),
                      children: [
                        Text(widget.own ? l10n.ownConsoleIntro(name) : l10n.consoleIntro(name), style: theme.textTheme.bodySmall),
                        const SizedBox(height: 8),
                        for (final (i, e) in t.indexed) ...[
                          if (i == older && older > 0) const Divider(height: 24),
                          Opacity(
                            opacity: i < older ? 0.6 : 1,
                            child: _EntryView(
                              entry: e,
                              own: widget.own,
                              waiting: e.id == st.pending,
                              onCommandTap: () => _put(e.retype),
                              onCancel: op != null && op.cancellable && e.id == st.pending ? op.cancel : null,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              children: [
                for (final c in favorites)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(c, style: const TextStyle(fontFamily: 'monospace')),
                      onPressed: () => _put(c),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(children: [
              // As the companion's Console: the history right by the field.
              PopupMenuButton<String>(
                key: const Key('cli-history'),
                tooltip: l10n.consoleHistory,
                enabled: st.loaded,
                position: PopupMenuPosition.over,
                constraints: const BoxConstraints(minWidth: 240, maxWidth: 360),
                onSelected: _put,
                itemBuilder: (_) => history.isEmpty
                    ? [PopupMenuItem<String>(enabled: false, child: Text(l10n.consoleHistoryEmpty))]
                    : [
                        for (final c in history)
                          PopupMenuItem<String>(
                            value: c,
                            child: Text(c, style: const TextStyle(fontFamily: 'monospace'), overflow: TextOverflow.ellipsis),
                          ),
                      ],
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IgnorePointer(
                    child: IconButton.outlined(onPressed: st.loaded ? () {} : null, icon: const Icon(Icons.history)),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  key: const Key('cli-input'),
                  controller: _input,
                  focusNode: _focus,
                  enabled: st.loaded && !st.sending,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.none,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.send,
                  inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    hintText: l10n.consoleInputHint,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('cli-send'),
                tooltip: l10n.send,
                icon: st.sending
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                onPressed: st.loaded && !st.sending ? _send : null,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The favourite commands shown under every console window: add, remove,
/// reorder, back to the defaults.
class CliFavoritesPage extends ConsumerStatefulWidget {
  const CliFavoritesPage({super.key, this.suggest = ''});

  /// What is in the console's field: offered to add.
  final String suggest;

  @override
  ConsumerState<CliFavoritesPage> createState() => _CliFavoritesPageState();
}

class _CliFavoritesPageState extends ConsumerState<CliFavoritesPage> {
  late final _field = TextEditingController(text: widget.suggest);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _add() {
    final l10n = AppLocalizations.of(context);
    final c = _field.text.trim();
    if (c.isEmpty) return;
    if (cliBytes(c) > maxCliBytes) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.consoleTooLong(maxCliBytes))));
      return;
    }
    if (ref.read(cliFavoritesProvider.notifier).add(c)) {
      _field.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.consoleFavoriteNotAdded(maxCliFavorites))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(cliFavoritesProvider);
    final notifier = ref.read(cliFavoritesProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.consoleFavorites), actions: [
        PopupMenuButton<String>(
          onSelected: (_) => notifier.reset(),
          itemBuilder: (_) => [PopupMenuItem(value: 'reset', child: Text(l10n.consoleFavoritesReset))],
        ),
      ]),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(children: [
              Expanded(
                child: TextField(
                  key: const Key('cli-fav-input'),
                  controller: _field,
                  autocorrect: false,
                  enableSuggestions: false,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
                  style: const TextStyle(fontFamily: 'monospace'),
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: l10n.consoleInputHint,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(key: const Key('cli-fav-add'), onPressed: _add, child: Text(l10n.consoleFavoriteAdd)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(l10n.consoleFavoritesHint, style: theme.textTheme.bodySmall),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(child: Text(l10n.consoleFavoritesNone))
                : ReorderableListView(
                    onReorderItem: notifier.move,
                    children: [
                      for (final c in list)
                        ListTile(
                          key: ValueKey(c),
                          leading: const Icon(Icons.drag_handle),
                          title: Text(c, style: const TextStyle(fontFamily: 'monospace')),
                          trailing: IconButton(
                            tooltip: l10n.consoleFavoriteRemove,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => notifier.remove(c),
                          ),
                        ),
                    ],
                  ),
          ),
        ]),
      ),
    );
  }
}

/// The name of a node typed again, for what it may not come back from (as the
/// web UI's power-off). Gives what was typed.
class ConfirmNameDialog extends StatefulWidget {
  const ConfirmNameDialog(
      {super.key, required this.name, required this.body, required this.label, required this.action, this.title, this.lenient = false});
  final String name, body, label, action;

  /// Letters and digits are enough ([nameTyped]).
  final bool lenient;

  /// Null: "Confirm with the name".
  final String? title;

  @override
  State<ConfirmNameDialog> createState() => _ConfirmNameDialogState();
}

class _ConfirmNameDialogState extends State<ConfirmNameDialog> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = widget.name;
    final ok = widget.lenient ? nameTyped(_field.text, name) : _field.text.trim().toLowerCase() == name.toLowerCase();
    return AlertDialog(
      title: Text(widget.title ?? l10n.consoleConfirmTitle),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.body),
          const SizedBox(height: 12),
          TextField(
            key: const Key('cli-confirm-name'),
            controller: _field,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
                labelText: widget.label,
                hintText: name,
                helperText: widget.lenient ? l10n.confirmNameLenient : null,
                helperMaxLines: 3),
            onChanged: (_) => setState(() {}),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: ok ? () => Navigator.pop(context, widget.lenient ? name : _field.text.trim()) : null, child: Text(widget.action)),
      ],
    );
  }
}

class _EntryView extends StatelessWidget {
  const _EntryView({required this.entry, required this.own, required this.waiting, required this.onCommandTap, this.onCancel});
  final CliEntry entry;
  final bool own, waiting;
  final VoidCallback onCommandTap;
  final Future<void> Function()? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const mono = TextStyle(fontFamily: 'monospace');
    final e = entry;
    final meta = theme.textTheme.bodySmall;
    final when = answerTime(context, e.at);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: onCommandTap,
          child: Text('> ${e.command}',
              style: mono.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
        ),
        if (e.reply != null) ...[
          SelectableText(e.silent ? l10n.ownConsoleSilent : (e.reply!.isEmpty ? l10n.consoleEmptyReply : e.reply!), style: mono),
          Text(
            [when, if (e.elapsedMs != null) l10n.consoleElapsed((e.elapsedMs! / 1000).toStringAsFixed(1))].join(' · '),
            style: meta,
          ),
        ] else if (e.failed) ...[
          Text(_errorText(l10n, e, own: own), style: TextStyle(color: theme.colorScheme.error)),
          Text(when, style: meta),
        ] else if (waiting)
          Row(children: [
            const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Text(l10n.consoleWaiting, style: meta),
            if (onCancel != null) TextButton(onPressed: onCancel, child: Text(l10n.cancel)),
          ])
        else
          // Sent, and the page closed before the answer.
          Text('${l10n.consoleNotWaited} · $when', style: meta),
      ]),
    );
  }
}

String _errorText(AppLocalizations l10n, CliEntry e, {required bool own}) {
  final a = ActionFailed(e.errorCode!, maybeDone: e.maybeDone, message: e.errorMessage);
  if (own) return actionErrorText(l10n, a); // nothing went on air
  // A refusal of the server (length, region load, unknown kind) says why.
  final text = a.code == 'invalid_request' && a.message != null ? a.message! : opErrorText(l10n, a);
  return withMaybeDone(l10n, a, text);
}
