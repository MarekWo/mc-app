import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';

/// Contacts waiting for approval, and how new contacts get onto the radio.
class PendingPage extends ConsumerStatefulWidget {
  const PendingPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<PendingPage> createState() => _PendingPageState();
}

class _PendingPageState extends ConsumerState<PendingPage> {
  final _selected = <String>{};
  bool _busy = false;

  Future<MeshBackend> get _b => ref.read(backendProvider(widget.serverId).future);

  Future<void> _approve(List<String> keys) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final b = await _b;
    Map<String, String> out = const {};
    if (!mounted) return;
    final ok = await runAction(context, () async => out = await b.approvePending(keys));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _selected.clear();
    });
    if (ok) {
      final approved = out.values.where((v) => v == 'approved' || v == 'on_device').length;
      final radio = ref.read(deviceProvider(widget.serverId)) != null;
      String why(String code) => radio ? actionErrorText(l10n, ActionFailed(code)) : code;
      final failed = out.values.where((v) => v != 'approved' && v != 'on_device').toSet();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(failed.isEmpty
            ? l10n.approvedCount(approved)
            : '${l10n.approvedCount(approved)} ${l10n.approveProblems(failed.map(why).join(', '))}'),
      ));
    }
    ref.invalidate(pendingProvider(widget.serverId));
    unawaited(b.refreshContacts().catchError((_) {}));
  }

  Future<void> _reject(List<String> keys) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final b = await _b;
    if (!mounted) return;
    await runAction(context, () => b.rejectPending(keys), done: l10n.rejectedCount(keys.length));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _selected.clear();
    });
    ref.invalidate(pendingProvider(widget.serverId));
  }

  /// Contacts of the phone only, for a radio of its own.
  Future<void> _keep(List<String> keys) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final b = await _b;
    if (!mounted) return;
    await runAction(context, () => b.keepPending(keys), done: l10n.keptOnPhoneCount(keys.length));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _selected.clear();
    });
    ref.invalidate(pendingProvider(widget.serverId));
  }

  /// What to do with the ticked ones. A radio of the phone's own leaves a
  /// choice of where they go.
  Widget _actions(AppLocalizations l10n) {
    final n = _selected.length;
    VoidCallback? on(Future<void> Function(List<String>) f) => _busy ? null : () => f(_selected.toList());
    final reject = OutlinedButton(onPressed: on(_reject), child: Text(l10n.rejectN(n)));
    if (!isRadioNow(ref, widget.serverId)) {
      return Row(children: [
        Expanded(child: reject),
        const SizedBox(width: 12),
        Expanded(child: FilledButton(onPressed: on(_approve), child: Text(l10n.approveN(n)))),
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(
          child: FilledButton.tonal(
              key: const Key('pending-to-phone'), onPressed: on(_keep), child: Text(l10n.toPhoneN(n), textAlign: TextAlign.center)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
              key: const Key('pending-to-radio'), onPressed: on(_approve), child: Text(l10n.toRadioN(n), textAlign: TextAlign.center)),
        ),
      ]),
      const SizedBox(height: 4),
      reject,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pending = ref.watch(pendingProvider(widget.serverId));
    final list = pending.value ?? const <PendingContact>[];
    // A radio's list changes while it is open.
    if (isRadioNow(ref, widget.serverId) && pending.hasValue) _selected.retainAll({for (final p in list) p.publicKey});
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pendingTitle),
        actions: [
          if (list.isNotEmpty)
            TextButton(
              onPressed: () => setState(() {
                if (_selected.length == list.length) {
                  _selected.clear();
                } else {
                  _selected.addAll(list.map((p) => p.publicKey));
                }
              }),
              child: Text(_selected.length == list.length ? l10n.selectNone : l10n.selectAll),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(pendingProvider(widget.serverId)),
        child: ListView(children: [
          _AutoAddCard(serverId: widget.serverId),
          if (_busy) const LinearProgressIndicator(minHeight: 2),
          if (pending.isLoading) const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
          if (pending.hasError) ListTile(title: Text(actionErrorText(l10n, pending.error!))),
          if (pending.hasValue && list.isEmpty)
            Padding(padding: const EdgeInsets.all(32), child: Text(l10n.noPending, textAlign: TextAlign.center)),
          for (final p in list)
            CheckboxListTile(
              value: _selected.contains(p.publicKey),
              onChanged: _busy
                  ? null
                  : (v) => setState(() => v == true ? _selected.add(p.publicKey) : _selected.remove(p.publicKey)),
              secondary: Icon(nodeIcon(p.type)),
              title: Text(p.name.isEmpty ? p.publicKey.substring(0, 12) : p.name),
              subtitle: Text('${nodeTypeLabel(l10n, p.type)} · ${l10n.advertAgo(agoText(l10n, p.lastAdvert))}'),
            ),
        ]),
      ),
      bottomNavigationBar: _selected.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _actions(l10n),
              ),
            ),
    );
  }
}

/// Manual approval, auto-ignore and the firmware's auto-add rules.
class _AutoAddCard extends ConsumerStatefulWidget {
  const _AutoAddCard({required this.serverId});
  final String serverId;

  @override
  ConsumerState<_AutoAddCard> createState() => _AutoAddCardState();
}

class _AutoAddCardState extends ConsumerState<_AutoAddCard> {
  AutoAddPolicy? _p;
  String? _error;
  bool _busy = false;

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final p = await b.autoAddPolicy();
      if (mounted) setState(() => _p = p);
    } catch (e) {
      if (mounted) setState(() => _error = actionErrorText(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _set({bool? manual, Map<String, bool>? types, bool? overwrite, bool setHops = false, int? hops, bool? ignore}) async {
    setState(() => _busy = true);
    final b = await ref.read(backendProvider(widget.serverId).future);
    if (!mounted) return;
    await runAction(context, () async {
      final p = await b.setAutoAddPolicy(
        manual: manual,
        types: types,
        overwriteOldest: overwrite,
        setHopLimit: setHops,
        hopLimit: hops,
        autoIgnore: ignore,
      );
      if (mounted) setState(() => _p = p);
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = _p;
    final radio = isRadioNow(ref, widget.serverId);
    // Over a radio the types work together with approval: some nodes may be
    // left out while others are added.
    final leavesOut = p != null && (p.manual || (radio && (p.types.values.contains(false) || p.hopLimit != null)));
    return Card(
      margin: const EdgeInsets.all(12),
      child: ExpansionTile(
        leading: const Icon(Icons.rule),
        title: Text(l10n.autoAddTitle),
        subtitle: Text(switch (p) {
          null => l10n.autoAddTap,
          AutoAddPolicy(manual: true, autoIgnore: true) when radio => l10n.newNodesPhone,
          AutoAddPolicy(manual: true) => l10n.autoAddManual,
          _ => l10n.autoAddAuto,
        }),
        onExpansionChanged: (open) {
          if (open && _p == null && !_busy) _load();
        },
        children: [
          if (_busy) const LinearProgressIndicator(minHeight: 2),
          if (_error != null) ListTile(title: Text(_error!), trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: _load)),
          if (p != null) ...[
            SwitchListTile(
              title: Text(l10n.manualApproval),
              subtitle: Text(radio ? l10n.manualApprovalHintRadio : l10n.manualApprovalHint),
              value: p.manual,
              onChanged: _busy ? null : (v) => _set(manual: v),
            ),
            if (leavesOut)
              SwitchListTile(
                title: Text(radio ? l10n.autoIgnoreRadio : l10n.autoIgnore),
                subtitle: Text(radio ? l10n.newNodesPhoneHint : l10n.autoIgnoreHint),
                value: p.autoIgnore,
                onChanged: _busy ? null : (v) => _set(ignore: v),
              ),
            if (leavesOut && radio)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(l10n.newNodesFirstMessage, style: Theme.of(context).textTheme.bodySmall),
              ),
            if (p.supported && (radio || !p.manual)) ...[
              ListTile(title: Text(l10n.autoAddTypes)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(spacing: 6, children: [
                  for (final e in const {'chat': NodeType.chat, 'repeater': NodeType.repeater, 'room': NodeType.room, 'sensor': NodeType.sensor}.entries)
                    FilterChip(
                      label: Text(nodeTypeLabel(l10n, e.value)),
                      selected: p.types[e.key] ?? false,
                      onSelected: _busy ? null : (v) => _set(types: {e.key: v}),
                    ),
                ]),
              ),
              SwitchListTile(
                title: Text(l10n.overwriteOldest),
                subtitle: Text(l10n.overwriteOldestHint),
                value: p.overwriteOldest ?? false,
                onChanged: _busy ? null : (v) => _set(overwrite: v),
              ),
              ListTile(
                title: Text(l10n.hopLimit),
                trailing: DropdownButton<int>(
                  value: p.hopLimit ?? -1,
                  items: [
                    DropdownMenuItem(value: -1, child: Text(l10n.hopLimitNone)),
                    DropdownMenuItem(value: 0, child: Text(l10n.hopLimitDirect)),
                    for (final h in {1, 2, 3, 4, 5, 8, ?p.hopLimit}.where((h) => h > 0).toList()..sort())
                      DropdownMenuItem(value: h, child: Text(l10n.hopLimitN(h))),
                  ],
                  onChanged: _busy ? null : (v) => _set(setHops: true, hops: v == -1 ? null : v),
                ),
              ),
            ],
            if (!p.supported && !p.manual) ListTile(subtitle: Text(l10n.autoAddUnsupported)),
          ],
        ],
      ),
    );
  }
}
