// The repeater's regions (WebView migration part 4, 2026-12-15), in place of
// the web UI's Regions pane: which flood-scoped packets it passes on, its
// home region and the default scope of its own floods. Opening the page is
// the request for the tree (two round trips); every change is its own tap
// and one command, never retried by itself (replies get lost on air).
// Changes but the default live in the node's memory until Save.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import 'op_runner.dart' show OpRunner, answerTime, isNoReply, opErrorText;
import 'radio_providers.dart';
import 'repeater_neighbours_page.dart' show repeaterOutcomeText;

/// Whether a repeater (server id, public key) has region changes in its
/// memory that were not saved. Kept with the app, not the page: leaving and
/// coming back must not lose it.
class RegionsUnsaved extends Notifier<bool> {
  RegionsUnsaved(this.key);
  final (String, String) key;

  @override
  bool build() => false;

  void set(bool v) => state = v;
}

final regionsUnsavedProvider = NotifierProvider.family<RegionsUnsaved, bool, (String, String)>(RegionsUnsaved.new);

/// The name of a region on the screen: the root is the unscoped packets.
String regionLabel(AppLocalizations l10n, RepeaterRegion r) => r.isRoot ? l10n.rgWildcard : r.name;

String? regionNameErrorText(AppLocalizations l10n, String? code) => switch (code) {
      'empty' => l10n.rgNameEmpty,
      'long' => l10n.rgNameLong,
      'char' => l10n.rgNameChar,
      _ => null,
    };

/// The regions a name may be taken from for a parent or the default: in a
/// cut tree not the last one, whose name may be cut.
List<RepeaterRegion> regionTargets(RepeaterRegions t) => [
      for (final (i, e) in t.entries.indexed)
        if (!e.isRoot && !(t.truncated && i == t.entries.length - 1)) e,
    ];

enum _NoteKind { busy, done, failed }

class RepeaterRegionsPage extends ConsumerStatefulWidget {
  const RepeaterRegionsPage({
    super.key,
    required this.serverId,
    required this.publicKey,
    required this.name,
    this.isAdmin,
  });
  final String serverId;
  final String publicKey;
  final String name;

  /// For a repeater the server does not list: whether this page's login was
  /// an admin's; null not known (the actions are offered, the server checks).
  final bool? isAdmin;

  @override
  ConsumerState<RepeaterRegionsPage> createState() => _RepeaterRegionsPageState();
}

class _RepeaterRegionsPageState extends ConsumerState<RepeaterRegionsPage> {
  MeshOp<RepeaterRegions>? _op;
  bool _starting = false;
  bool _cancelling = false;
  RepeaterRegions? _last;
  DateTime? _lastAt;
  Object? _error;
  int _failures = 0;
  Timer? _tick;

  /// One region command running (never with the read).
  bool _acting = false;
  (String, _NoteKind)? _note;

  String get _id => widget.serverId;
  (String, String) get _key => (_id, widget.publicKey);
  Future<MeshBackend> _backend() => ref.read(backendProvider(_id).future);
  bool get _busy => _starting || _op != null || _acting;
  String get _name => widget.name.isEmpty ? AppLocalizations.of(context).typeRepeater : widget.name;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  bool? _admin(List<RepeaterInfo>? list) {
    for (final r in list ?? const <RepeaterInfo>[]) {
      if (r.publicKey == widget.publicKey && r.sessionKnown) return r.role?.isAdmin ?? false;
    }
    return widget.isAdmin;
  }

  Future<void> _load() async {
    if (!mounted || _busy) return;
    setState(() {
      _starting = true;
      _error = null;
    });
    MeshOp<RepeaterRegions> op;
    try {
      op = await (await _backend()).repeaterRegions(widget.publicKey);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _error = e;
        _failures++;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _starting = false;
      _op = op;
      _cancelling = false;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    try {
      final r = await op.result;
      if (!mounted) return;
      setState(() {
        _last = r;
        _lastAt = DateTime.now();
        _failures = 0;
      });
    } catch (e) {
      if (!mounted) return;
      final cancelled = e is ActionFailed && (e.code == 'cancelled' || e.code == 'OperationCancelled');
      setState(() {
        _error = e;
        if (!cancelled) _failures++;
      });
    } finally {
      _tick?.cancel();
      if (mounted) setState(() => _op = null);
    }
  }

  /// Runs one region command. [local] updates the list as the command
  /// leaves it when that is certain (no read needed); [reload] reads the
  /// tree again after it was done. True when the repeater said it did it.
  Future<bool> _edit(
    RegionEdit action, {
    String? name,
    String? parent,
    required String busy,
    required String done,
    RepeaterRegions Function(RepeaterRegions r)? local,
    bool reload = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (_busy) return false;
    final unsaved = ref.read(regionsUnsavedProvider(_key).notifier);
    setState(() {
      _acting = true;
      _note = (busy, _NoteKind.busy);
    });
    var applied = false;
    try {
      final b = await _backend();
      final r = await (await b.editRepeaterRegion(widget.publicKey, action, name: name, parent: parent)).result;
      // Recorded before anything else: a lost read after it must not lose it.
      if (r.unsaved) unsaved.set(true);
      if (action == RegionEdit.save && r.applied) unsaved.set(false);
      applied = r.applied;
      if (!mounted) return applied;
      setState(() {
        if (r.applied) {
          final lost = r.floodRestored == false;
          _note = lost ? (l10n.rgMovedFloodLost(name ?? ''), _NoteKind.failed) : (done, _NoteKind.done);
          final last = _last;
          if (local != null && last != null) _last = local(last);
        } else {
          _note = (repeaterOutcomeText(l10n, r.asOutcome), _NoteKind.failed);
        }
      });
    } catch (e) {
      final maybe = e is ActionFailed && e.maybeDone;
      // Not answered: it may sit in the node's memory now, unsaved.
      if (maybe && action != RegionEdit.save && action != RegionEdit.setDefault && action != RegionEdit.clearDefault) {
        unsaved.set(true);
      }
      if (mounted) {
        var text = withMaybeDone(l10n, e, opErrorText(l10n, e));
        if (maybe) text = '$text ${l10n.rgReadAgain}';
        setState(() => _note = (text, _NoteKind.failed));
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
    if (applied && reload && mounted) await _load();
    return applied;
  }

  // ---------------------------------------------------------------- actions

  Future<void> _flood(RepeaterRegion r, bool allow) => _edit(
        allow ? RegionEdit.allowFlood : RegionEdit.denyFlood,
        name: r.name,
        busy: AppLocalizations.of(context).rgWorking,
        done: AppLocalizations.of(context).rgDone,
        local: (t) => t.copyWith(entries: [
          for (final e in t.entries) e.name == r.name ? e.copyWith(floodAllowed: allow) : e,
        ]),
      );

  Future<void> _home(RepeaterRegion r) {
    final l10n = AppLocalizations.of(context);
    return _edit(
      RegionEdit.setHome,
      name: r.name,
      busy: l10n.rgWorking,
      done: l10n.rgHomeSet(regionLabel(l10n, r)),
      local: (t) => t.copyWith(entries: [for (final e in t.entries) e.copyWith(isHome: e.name == r.name)]),
    );
  }

  Future<void> _remove(RepeaterRegion r) async {
    final l10n = AppLocalizations.of(context);
    if (!await confirm(context, l10n.rgRemoveTitle(r.name), l10n.rgRemoveBody, l10n.rgRemove)) return;
    if (!mounted) return;
    await _edit(RegionEdit.remove,
        name: r.name, busy: l10n.rgWorking, done: l10n.rgRemoved(r.name), reload: true);
  }

  Future<void> _save() {
    final l10n = AppLocalizations.of(context);
    return _edit(RegionEdit.save, busy: l10n.rgSaving, done: l10n.rgSaved);
  }

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final tree = _last;
    if (tree == null) return;
    final picked = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _AddRegionDialog(tree: tree),
    );
    if (picked == null || !mounted) return;
    final (name, parent) = picked;
    await _edit(
      RegionEdit.add,
      name: name,
      parent: parent,
      busy: l10n.rgWorking,
      done: parent.isEmpty ? l10n.rgAdded(name) : l10n.rgAddedUnder(name, parent),
      reload: true,
    );
  }

  Future<void> _move(RepeaterRegion r) async {
    final l10n = AppLocalizations.of(context);
    final tree = _last;
    if (tree == null) return;
    final blocked = tree.descendantsOf(r.name);
    final targets = [
      for (final e in regionTargets(tree))
        if (e.name != r.name && !blocked.contains(e.name)) e,
    ];
    final to = await showDialog<String>(
      context: context,
      builder: (_) => _PickDialog(
        title: l10n.rgMoveTitle(r.name),
        info: l10n.rgMoveInfo,
        options: [('', l10n.rgTopLevel, 0), for (final e in targets) (e.name, e.name, e.depth)],
        initial: r.parentName,
        ok: l10n.rgMoveOk,
      ),
    );
    if (to == null || !mounted || to == r.parentName) return; // already there
    await _edit(
      RegionEdit.move,
      name: r.name,
      parent: to,
      busy: l10n.rgWorking,
      done: to.isEmpty ? l10n.rgMovedTop(r.name) : l10n.rgMoved(r.name, to),
      reload: true,
    );
  }

  Future<void> _default() async {
    final l10n = AppLocalizations.of(context);
    final tree = _last;
    if (tree == null) return;
    final to = await showDialog<String>(
      context: context,
      builder: (_) => _PickDialog(
        title: l10n.rgDefaultTitle,
        info: l10n.rgDefaultInfo,
        options: [('', l10n.rgDefaultNone, 0), for (final e in regionTargets(tree)) (e.name, e.name, 0)],
        // Unread: nothing chosen, so nothing is applied by mistake.
        initial: tree.defaultKnown ? (tree.defaultScope ?? '') : null,
        ok: l10n.rgApply,
      ),
    );
    if (to == null || !mounted) return;
    if (tree.defaultKnown && to == (tree.defaultScope ?? '')) return;
    await _edit(
      to.isEmpty ? RegionEdit.clearDefault : RegionEdit.setDefault,
      name: to.isEmpty ? null : to,
      busy: l10n.rgWorking,
      done: to.isEmpty ? l10n.rgDefaultCleared : l10n.rgDefaultSet(to),
      // The firmware allows flood for it as well.
      local: (t) => t.copyWith(
          entries: [for (final e in t.entries) e.name == to ? e.copyWith(floodAllowed: true) : e],
          defaultKnown: true,
          defaultScope: () => to.isEmpty ? null : to),
    );
  }

  Future<void> _actions(RepeaterRegion r, {required bool last}) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // The last name of a cut tree may be cut too: the firmware would take it
    // for any region it begins.
    final cut = last && (_last?.truncated ?? false);
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (s) => SafeArea(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: Icon(Icons.signpost_outlined, color: theme.colorScheme.primary),
              title: Text(regionLabel(l10n, r), style: theme.textTheme.titleMedium),
              subtitle: Text(
                  [r.floodAllowed ? l10n.rgFloodAllowed : l10n.rgFloodDenied, if (r.isHome) l10n.rgHome].join(' · ')),
            ),
            if (cut)
              ListTile(leading: const Icon(Icons.content_cut), title: Text(l10n.rgLastCut))
            else ...[
              ListTile(
                key: const Key('region-flood'),
                leading: Icon(r.floodAllowed ? Icons.block : Icons.check_circle_outline),
                title: Text(r.floodAllowed ? l10n.rgDenyFlood : l10n.rgAllowFlood),
                onTap: () => Navigator.pop(s, 'flood'),
              ),
              if (!r.isHome)
                ListTile(
                  key: const Key('region-home'),
                  leading: const Icon(Icons.home_outlined),
                  title: Text(l10n.rgSetHome),
                  onTap: () => Navigator.pop(s, 'home'),
                ),
              if (!r.isRoot) ...[
                ListTile(
                  key: const Key('region-move'),
                  leading: const Icon(Icons.account_tree_outlined),
                  title: Text(l10n.rgMove),
                  onTap: () => Navigator.pop(s, 'move'),
                ),
                ListTile(
                  key: const Key('region-remove'),
                  leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  title: Text(l10n.rgRemove, style: TextStyle(color: theme.colorScheme.error)),
                  onTap: () => Navigator.pop(s, 'remove'),
                ),
              ],
            ],
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'flood':
        await _flood(r, !r.floodAllowed);
      case 'home':
        await _home(r);
      case 'move':
        await _move(r);
      case 'remove':
        await _remove(r);
    }
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canAct = _admin(ref.watch(repeatersProvider(_id)).value) ?? true;
    final unsaved = ref.watch(regionsUnsavedProvider(_key));
    final data = _last;
    final op = _op;
    final loading = _starting || op != null;
    final children = <Widget>[];

    if (loading) {
      final secs = op == null ? 0 : DateTime.now().difference(op.startedAt).inSeconds;
      children.add(ListTile(
        key: const Key('regions-loading'),
        leading: const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        title: Text(l10n.opWaiting(secs)),
        trailing: op != null && op.cancellable
            ? TextButton(
                onPressed: _cancelling
                    ? null
                    : () {
                        setState(() => _cancelling = true);
                        op.cancel();
                      },
                child: Text(l10n.cancel),
              )
            : null,
      ));
    }
    final err = _error;
    if (err != null && !loading) {
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            '${opErrorText(l10n, err)}${_failures > 1 ? ' ${l10n.opFailedTimes(_failures)}' : ''}',
            key: const Key('regions-error'),
            style: TextStyle(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.refresh),
            label: Text(l10n.opTryAgain),
            onPressed: _busy ? null : _load,
          ),
        ]),
      ));
    }
    if (unsaved) {
      children.add(Card(
        key: const Key('regions-unsaved'),
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        color: theme.colorScheme.tertiaryContainer,
        child: ListTile(
          leading: const Icon(Icons.warning_amber_rounded),
          title: Text(l10n.rgUnsaved),
          trailing: FilledButton(
            key: const Key('regions-save'),
            onPressed: _busy || !canAct ? null : _save,
            child: Text(l10n.rgSave),
          ),
        ),
      ));
    }
    final note = _note;
    if (note != null) {
      final (text, kind) = note;
      children.add(Card(
        key: const Key('regions-note'),
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        color: kind == _NoteKind.failed ? theme.colorScheme.errorContainer : null,
        child: ListTile(
          leading: kind == _NoteKind.busy
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(kind == _NoteKind.done ? Icons.check_circle_outline : Icons.error_outline),
          title: Text(text),
          trailing: kind == _NoteKind.busy
              ? null
              : IconButton(
                  tooltip: l10n.close,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _note = null),
                ),
        ),
      ));
    }
    if (data != null) {
      if (_lastAt != null && (err != null || loading)) {
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(l10n.opShowingOlder(answerTime(context, _lastAt!)), style: theme.textTheme.bodySmall),
        ));
      }
      if (data.truncated) {
        children.add(ListTile(
          key: const Key('regions-truncated'),
          leading: const Icon(Icons.content_cut),
          title: Text(l10n.rgTruncated),
          trailing: InfoHint(l10n.rgTruncatedInfo),
        ));
      }
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(children: [
          Expanded(
            child: Text(l10n.rgListTitle.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
          ),
          InfoHint(l10n.rgInfo),
        ]),
      ));
      if (data.entries.where((e) => !e.isRoot).isEmpty) {
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(l10n.rgNone, style: theme.textTheme.bodyMedium),
        ));
      }
      for (final (i, r) in data.entries.indexed) {
        children.add(ListTile(
          key: Key('region-${r.name}'),
          contentPadding: EdgeInsetsDirectional.only(start: 16.0 + 20 * r.depth.clamp(0, 4), end: 16),
          leading: Icon(
            r.floodAllowed ? Icons.check_circle : Icons.block,
            color: r.floodAllowed ? Colors.green : theme.disabledColor,
          ),
          title: Row(children: [
            if (r.isRoot) ...[
              const Text('*  ', style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold)),
            ],
            Flexible(child: Text(regionLabel(l10n, r), overflow: TextOverflow.ellipsis)),
            if (r.isHome) ...[
              const SizedBox(width: 6),
              Chip(
                label: Text(l10n.rgHome),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
                labelStyle: theme.textTheme.labelSmall,
              ),
            ],
          ]),
          subtitle: Text(r.floodAllowed ? l10n.rgFloodAllowed : l10n.rgFloodDenied),
          trailing: canAct ? const Icon(Icons.more_vert) : null,
          enabled: canAct && !_busy,
          onTap: () => _actions(r, last: i == data.entries.length - 1),
        ));
      }
      final scope = !data.defaultKnown
          ? l10n.rgDefaultUnknown
          : data.defaultScope ?? l10n.rgDefaultNone;
      children.add(const Divider(height: 24));
      children.add(ListTile(
        key: const Key('regions-default'),
        leading: const Icon(Icons.broadcast_on_personal_outlined),
        title: Text(l10n.rgDefaultTitle),
        subtitle: Text(scope, style: data.defaultKnown ? null : TextStyle(color: theme.colorScheme.error)),
        trailing: InfoHint(l10n.rgDefaultInfo),
        enabled: canAct && !_busy,
        onTap: _default,
      ));
    }

    return PopScope(
      canPop: !unsaved,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirm(context, l10n.rgLeaveTitle, l10n.rgLeaveBody, l10n.rgLeave) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: toolTitle(context, l10n.rgTitle, _name),
          actions: [
            IconButton(
              key: const Key('regions-refresh'),
              tooltip: l10n.refresh,
              icon: const Icon(Icons.refresh),
              onPressed: _busy ? null : _load,
            ),
          ],
        ),
        floatingActionButton: data != null && canAct
            ? FloatingActionButton.extended(
                key: const Key('regions-add'),
                onPressed: _busy ? null : _add,
                icon: const Icon(Icons.add),
                label: Text(l10n.rgAdd),
              )
            : null,
        body: RefreshIndicator(
          onRefresh: () async {
            if (!_busy) unawaited(_load());
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: listPadding(context, const EdgeInsets.only(bottom: 96)),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// A new region: (name, parent or '' for the top level).
class _AddRegionDialog extends StatefulWidget {
  const _AddRegionDialog({required this.tree});
  final RepeaterRegions tree;

  @override
  State<_AddRegionDialog> createState() => _AddRegionDialogState();
}

class _AddRegionDialogState extends State<_AddRegionDialog> {
  final _name = TextEditingController();
  String _parent = '';
  bool _touched = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _error(AppLocalizations l10n) {
    final n = _name.text.trim();
    final code = regionNameError(n);
    if (code != null) return regionNameErrorText(l10n, code);
    // `region put` of a name that is there moves it and allows its flood
    // again, with none of the move's care.
    if (widget.tree.entries.any((e) => e.name == n)) return l10n.rgNameTaken;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final err = _error(l10n);
    final parents = regionTargets(widget.tree);
    return AlertDialog(
      title: Text(l10n.rgAdd),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Past the cut a name may be there already: `region put` would
          // then move it.
          if (widget.tree.truncated)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.rgAddTruncated, key: const Key('region-add-cut'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          TextField(
            key: const Key('region-name'),
            controller: _name,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() => _touched = true),
            decoration: InputDecoration(
              labelText: l10n.rgName,
              hintText: 'pl',
              errorText: _touched ? err : null,
              suffixIcon: InfoHint(l10n.rgNameInfo),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('region-parent'),
            initialValue: _parent,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.rgParent),
            items: [
              DropdownMenuItem(value: '', child: Text(l10n.rgTopLevel)),
              for (final e in parents)
                DropdownMenuItem(value: e.name, child: Text('${'  ' * (e.depth - 1).clamp(0, 8)}${e.name}')),
            ],
            onChanged: (v) => setState(() => _parent = v ?? ''),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('region-add-ok'),
          onPressed: err == null ? () => Navigator.pop(context, (_name.text.trim(), _parent)) : null,
          child: Text(l10n.rgAddOk),
        ),
      ],
    );
  }
}

/// One choice of a list: (value, label, indent). [initial] null: nothing
/// chosen yet (OK stays off until one is).
class _PickDialog extends StatefulWidget {
  const _PickDialog({required this.title, required this.info, required this.options, this.initial, required this.ok});
  final String title;
  final String info;
  final List<(String, String, int)> options;
  final String? initial;
  final String ok;

  @override
  State<_PickDialog> createState() => _PickDialogState();
}

class _PickDialogState extends State<_PickDialog> {
  late String? _picked = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Row(children: [Expanded(child: Text(widget.title)), InfoHint(widget.info)]),
      content: SizedBox(
        width: double.maxFinite,
        child: RadioGroup<String>(
          groupValue: _picked,
          onChanged: (v) => setState(() => _picked = v),
          child: ListView(shrinkWrap: true, children: [
            for (final (value, label, indent) in widget.options)
              RadioListTile<String>(
                key: Key('pick-$value'),
                value: value,
                contentPadding: EdgeInsetsDirectional.only(start: 16.0 * (indent - 1).clamp(0, 4)),
                title: Text(label),
              ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('pick-ok'),
          onPressed: _picked == null ? null : () => Navigator.pop(context, _picked),
          child: Text(widget.ok),
        ),
      ],
    );
  }
}

/// T19: the regions a repeater floods for, for a login below admin or none:
/// its anonymous request 0x01 (`repeater.regions.anonymous`). A flat list
/// of names, read only; opening the page is the request.
class RepeaterRegionNamesPage extends ConsumerWidget {
  const RepeaterRegionNamesPage({super.key, required this.serverId, required this.publicKey, required this.name});
  final String serverId;
  final String publicKey;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: toolTitle(context, l10n.rgTitle, name.isEmpty ? l10n.typeRepeater : name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InfoHint(l10n.rgAnonInfo, key: const Key('regions-anon-info')),
          ),
        ],
      ),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        OpRunner<RepeaterRegionNames>(
          autoStart: true,
          actionLabel: l10n.rgAnonRead,
          icon: Icons.signpost_outlined,
          // Anonymous on air: a timeout says nothing of a session.
          failureExtra: (context, e, failures) => isNoReply(e) ? Text(l10n.rpOwnerAnonNoReply) : null,
          start: () async => (await ref.read(backendProvider(serverId).future)).repeaterRegionsAnonymous(publicKey),
          resultBuilder: (context, r) => r.regions.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(l10n.rgAnonNone, key: const Key('regions-anon-none')),
                )
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 8),
                  for (final n in r.regions)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(Icons.check_circle_outline, color: theme.colorScheme.primary),
                      title: Text(n == '*' ? l10n.rgWildcard : n),
                    ),
                ]),
        ),
      ]),
    );
  }
}
