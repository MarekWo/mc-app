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

/// Commands offered under the transcript (as the web pane).
const cliQuickCommands = ['ver', 'clock', 'get name', 'get radio', 'get tx', 'neighbors'];

class RepeaterConsolePage extends ConsumerStatefulWidget {
  const RepeaterConsolePage({super.key, required this.serverId, required this.publicKey, required this.name});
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
  CliMemory _memory = const CliMemory();

  /// Transcript entries from before this page was opened.
  int _older = 0;
  bool _loaded = false;
  MeshOp<RepeaterCliReply>? _op;
  bool _sending = false;
  late final CliMemoryStore _store = ref.read(cliMemoryStoreProvider);

  @override
  void initState() {
    super.initState();
    Future(() async {
      final m = await _store.load(widget.serverId, widget.publicKey);
      if (!mounted) return;
      setState(() {
        _memory = m;
        _older = m.transcript.length;
        _loaded = true;
      });
      _toEnd();
    });
  }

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

  Future<void> _keep(CliMemory m) async {
    setState(() => _memory = m);
    try {
      await _store.save(widget.serverId, widget.publicKey, m);
    } catch (_) {
      // the phone's storage: the console still works
    }
  }

  String get _name {
    final c = ref.read(contactProvider((widget.serverId, widget.publicKey))).value;
    final n = (c?.name ?? '').trim();
    return n.isNotEmpty ? n : widget.name.trim();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // The server drops the blanks around it; inside, it goes as typed.
    final command = _input.text.trim();
    if (command.isEmpty || _sending) return;
    if (cliBytes(command) > maxCliBytes) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.consoleTooLong(maxCliBytes))));
      return;
    }
    String? confirmName;
    if (cliNeedsName(command)) {
      final name = _name;
      if (name.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.consoleConfirmNoName)));
        return;
      }
      confirmName = await _askName(name);
      if (confirmName == null || !mounted) return;
    }
    final masked = cliMasked(command);
    final entry = CliEntry(command: masked ?? command, at: DateTime.now());
    _input.clear();
    setState(() => _sending = true);
    var m = masked == null ? _memory.remember(command) : _memory;
    m = m.withTranscript([...m.transcript, entry]);
    final dropped = _memory.transcript.length + 1 - m.transcript.length;
    if (dropped > 0) _older = (_older - dropped).clamp(0, m.transcript.length);
    await _keep(m);
    _toEnd();

    CliEntry done;
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final op = await b.repeaterCli(widget.publicKey, command, confirmName: confirmName);
      if (mounted) setState(() => _op = op);
      final r = await op.result;
      done = CliEntry(command: entry.command, at: entry.at, reply: r.reply, elapsedMs: r.elapsedMs);
    } catch (e) {
      final a = e is ActionFailed ? e : ActionFailed('$e');
      done = CliEntry(
        command: entry.command,
        at: entry.at,
        errorCode: a.code,
        errorMessage: a.message,
        maybeDone: a.maybeDone,
      );
    }
    if (!mounted) {
      // The page is gone: keep the answer for the next visit.
      final now = await _store.load(widget.serverId, widget.publicKey);
      await _store.save(widget.serverId, widget.publicKey, _replace(now, entry, done));
      return;
    }
    setState(() {
      _op = null;
      _sending = false;
    });
    await _keep(_replace(_memory, entry, done));
    _toEnd();
    _focus.requestFocus();
  }

  CliMemory _replace(CliMemory m, CliEntry was, CliEntry now) => m.withTranscript([
        for (final e in m.transcript) identical(e, was) || (e.at == was.at && e.command == was.command) ? now : e,
      ]);

  Future<String?> _askName(String name) =>
      showDialog<String>(context: context, builder: (_) => _ConfirmNameDialog(name: name));

  void _put(String command) {
    _input.text = command;
    _input.selection = TextSelection.collapsed(offset: command.length);
    _focus.requestFocus();
  }

  Future<void> _showHistory() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) {
        final h = _memory.history.reversed.toList();
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(c).size.height * 0.6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(title: Text(l10n.consoleHistory, style: Theme.of(c).textTheme.titleMedium)),
              if (h.isEmpty)
                Padding(padding: const EdgeInsets.all(16), child: Text(l10n.consoleHistoryEmpty))
              else
                Flexible(
                  child: ListView(shrinkWrap: true, children: [
                    for (final cmd in h)
                      ListTile(
                        dense: true,
                        title: Text(cmd, style: const TextStyle(fontFamily: 'monospace')),
                        onTap: () => Navigator.pop(c, cmd),
                      ),
                  ]),
                ),
            ]),
          ),
        );
      },
    );
    if (picked != null && mounted) _put(picked);
  }

  Future<void> _clearHistory() async {
    final l10n = AppLocalizations.of(context);
    if (!await confirm(context, l10n.consoleClearHistory, l10n.consoleClearHistoryBody, l10n.clear)) return;
    if (!mounted) return;
    await _keep(CliMemory(transcript: _memory.transcript));
  }

  Future<void> _clearOutput() async {
    // A command still waiting stays: its answer comes into it.
    final waiting = _memory.transcript.where((e) => e.reply == null && !e.failed).toList();
    _older = 0;
    await _keep(_memory.withTranscript(_sending ? waiting : const []));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = widget.name.isEmpty ? l10n.typeRepeater : widget.name;
    final t = _memory.transcript;
    final op = _op;
    return Scaffold(
      appBar: AppBar(
        title: Text('$name: ${l10n.consoleTitle}'),
        actions: [
          IconButton(tooltip: l10n.consoleHistory, icon: const Icon(Icons.history), onPressed: _showHistory),
          PopupMenuButton<String>(
            onSelected: (v) => v == 'history' ? _clearHistory() : _clearOutput(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'history',
                enabled: _memory.history.isNotEmpty,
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
              child: !_loaded
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      key: const Key('cli-transcript'),
                      controller: _scroll,
                      padding: const EdgeInsets.all(12),
                      children: [
                        Text(l10n.consoleIntro(name), style: theme.textTheme.bodySmall),
                        const SizedBox(height: 8),
                        for (final (i, e) in t.indexed) ...[
                          if (i == _older && _older > 0) const Divider(height: 24),
                          Opacity(
                            opacity: i < _older ? 0.6 : 1,
                            child: _EntryView(
                              entry: e,
                              waiting: e.reply == null && !e.failed && i >= _older,
                              onCommandTap: () => _put(e.command),
                              onCancel: op != null && op.cancellable && identical(e, t.last) ? op.cancel : null,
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
                for (final c in cliQuickCommands)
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
              Expanded(
                child: TextField(
                  key: const Key('cli-input'),
                  controller: _input,
                  focusNode: _focus,
                  enabled: !_sending,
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
                icon: _sending
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send),
                onPressed: _sending ? null : _send,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The repeater's name typed again, for commands it may not come back from
/// (as the web UI's power-off).
class _ConfirmNameDialog extends StatefulWidget {
  const _ConfirmNameDialog({required this.name});
  final String name;

  @override
  State<_ConfirmNameDialog> createState() => _ConfirmNameDialogState();
}

class _ConfirmNameDialogState extends State<_ConfirmNameDialog> {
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
    final ok = _field.text.trim().toLowerCase() == name.toLowerCase();
    return AlertDialog(
      title: Text(l10n.consoleConfirmTitle),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.consoleConfirmBody(name)),
          const SizedBox(height: 12),
          TextField(
            key: const Key('cli-confirm-name'),
            controller: _field,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(labelText: l10n.consoleNameLabel, hintText: name),
            onChanged: (_) => setState(() {}),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: ok ? () => Navigator.pop(context, _field.text.trim()) : null, child: Text(l10n.send)),
      ],
    );
  }
}

class _EntryView extends StatelessWidget {
  const _EntryView({required this.entry, required this.waiting, required this.onCommandTap, this.onCancel});
  final CliEntry entry;
  final bool waiting;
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
          SelectableText(e.reply!.isEmpty ? l10n.consoleEmptyReply : e.reply!, style: mono),
          Text(
            [when, if (e.elapsedMs != null) l10n.consoleElapsed((e.elapsedMs! / 1000).toStringAsFixed(1))].join(' · '),
            style: meta,
          ),
        ] else if (e.failed) ...[
          Text(_errorText(l10n, e), style: TextStyle(color: theme.colorScheme.error)),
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

String _errorText(AppLocalizations l10n, CliEntry e) {
  final a = ActionFailed(e.errorCode!, maybeDone: e.maybeDone, message: e.errorMessage);
  // A refusal of the server (length, region load, unknown kind) says why.
  final text = a.code == 'invalid_request' && a.message != null ? a.message! : opErrorText(l10n, a);
  return e.maybeDone && !text.contains(l10n.maybeDone) ? '$text ${l10n.maybeDone}' : text;
}
