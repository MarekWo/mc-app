// Contact cleanup (T30): filters, a preview with ticks, then the deletion of
// exactly the ticked contacts with progress and cancel. Owners, with the
// server feature `contacts.cleanup`; without it the web page opens.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../radio/op_runner.dart' show opErrorText;
import '../webui/open_web_ui.dart';
import '../webui/web_links.dart';
import 'cleanup_controller.dart';
import 'contact_details_page.dart' show openContactDetails;

class ContactCleanupPage extends ConsumerStatefulWidget {
  const ContactCleanupPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<ContactCleanupPage> createState() => _ContactCleanupPageState();
}

class _ContactCleanupPageState extends ConsumerState<ContactCleanupPage> {
  final _name = TextEditingController();
  final _notName = TextEditingController();
  final _days = TextEditingController();
  final _km = TextEditingController();
  late CleanupScope _scope;
  late Set<NodeType> _types;
  late bool _noPosition, _oneDay, _sameName;

  ContactCleanup get _ctl => ref.read(contactCleanupProvider(widget.serverId).notifier);

  @override
  void initState() {
    super.initState();
    final s = ref.read(contactCleanupProvider(widget.serverId));
    final f = s.filters;
    _scope = s.scope;
    _name.text = f.nameContains;
    _notName.text = f.nameExcludes;
    _days.text = f.notHeardDays?.toString() ?? '';
    _km.text = f.fartherThanKm == null ? '' : _kmText(f.fartherThanKm!);
    _types = {...f.types};
    _noPosition = f.noPosition;
    _oneDay = f.heardOneDay;
    _sameName = f.sameName;
    for (final c in [_name, _notName, _days, _km]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _notName, _days, _km]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _daysValue => int.tryParse(_days.text.trim());
  double? get _kmValue => double.tryParse(_km.text.trim().replaceAll(',', '.'));
  bool get _daysBad =>
      _days.text.trim().isNotEmpty && ((_daysValue ?? 0) < 1 || _daysValue! > CleanupFilters.maxDays);
  bool get _kmBad {
    final v = _kmValue;
    return _km.text.trim().isNotEmpty && (v == null || !v.isFinite || v <= 0 || v > CleanupFilters.maxKm);
  }

  CleanupFilters get _filters => CleanupFilters(
        nameContains: _name.text,
        nameExcludes: _notName.text,
        types: _types,
        notHeardDays: _daysValue,
        fartherThanKm: _kmValue,
        noPosition: _noPosition,
        heardOneDay: _oneDay,
        sameName: _sameName,
      );

  Future<void> _delete(CleanupState s) async {
    final l10n = AppLocalizations.of(context);
    final preview = s.preview;
    if (preview == null || s.selected.isEmpty) return;
    final repeaters = preview.scope == CleanupScope.device
        ? 0
        : preview.contacts.where((c) => c.type == NodeType.repeater && s.selected.contains(c.publicKey)).length;
    final ok = await confirm(
      context,
      l10n.cleanupConfirmTitle(s.selected.length),
      [
        switch (preview.scope) {
          CleanupScope.device => l10n.cleanupConfirmDevice,
          CleanupScope.cache => l10n.cleanupConfirmCache,
          CleanupScope.all => l10n.cleanupConfirmAll,
        },
        if (repeaters > 0) l10n.cleanupConfirmRepeaters(repeaters),
        l10n.cleanupConfirmBackup,
      ].join('\n\n'),
      l10n.delete,
    );
    if (ok && mounted) await _ctl.run();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(contactCleanupProvider(widget.serverId));
    final preview = s.preview;
    return PopScope(
      // Back from the list returns to the filters.
      canPop: preview == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _ctl.backToFilters();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.webContactCleanup)),
        body: SafeArea(
          child: s.running
              ? _running(l10n, s)
              : s.ended
                  ? _ended(l10n, s)
                  : preview != null
                      ? _preview(l10n, s, preview)
                      : _filterForm(l10n, s),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- filters

  Widget _header(String text, [String? info]) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Row(children: [
          Text(text.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
          if (info != null) InfoHint(info),
        ]),
      );

  Widget _number(Key key, String title, String info, TextEditingController c, String? error, {bool enabled = true}) =>
      ListTile(
        key: key,
        enabled: enabled,
        title: Row(children: [Flexible(child: Text(title)), InfoHint(info)]),
        subtitle: error == null ? null : Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        trailing: SizedBox(
          width: 84,
          child: TextField(
            controller: c,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
            textAlign: TextAlign.end,
            decoration: const InputDecoration(isDense: true, border: OutlineInputBorder(), hintText: '—'),
          ),
        ),
      );

  Widget _text(Key key, String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: TextField(
          key: key,
          controller: c,
          maxLength: 64,
          decoration: InputDecoration(labelText: label, isDense: true, border: const OutlineInputBorder(), counterText: ''),
        ),
      );

  Widget _filterForm(AppLocalizations l10n, CleanupState s) {
    final hybrid = ref.watch(webUiSupportProvider(widget.serverId)).value?.hybrid ?? false;
    final filters = _filters;
    final bad = _daysBad || _kmBad;
    final error = s.searchError;
    return Column(children: [
      Expanded(
        child: ListView(children: [
          _header(l10n.cleanupWhere, l10n.cleanupWhereInfo),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<CleanupScope>(
              key: const Key('cleanup-scope'),
              segments: [
                ButtonSegment(value: CleanupScope.device, label: Text(l10n.cleanupScopeRadio)),
                ButtonSegment(value: CleanupScope.cache, label: Text(l10n.cleanupScopeCache)),
                ButtonSegment(value: CleanupScope.all, label: Text(l10n.cleanupScopeBoth)),
              ],
              selected: {_scope},
              onSelectionChanged: (v) => setState(() => _scope = v.first),
            ),
          ),
          _header(l10n.cleanupFilters, l10n.cleanupFiltersInfo),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (final t in const [NodeType.chat, NodeType.repeater, NodeType.room, NodeType.sensor])
                FilterChip(
                  label: Text(nodeTypeLabel(l10n, t)),
                  selected: _types.contains(t),
                  onSelected: (on) => setState(() => on ? _types.add(t) : _types.remove(t)),
                ),
            ]),
          ),
          _number(const Key('cleanup-days'), l10n.cleanupNotHeard, l10n.cleanupNotHeardInfo, _days,
              _daysBad ? l10n.valueRange(1, CleanupFilters.maxDays) : null),
          _number(const Key('cleanup-km'), l10n.cleanupFarther, l10n.cleanupFartherInfo, _km,
              _kmBad ? l10n.valueRange(1, CleanupFilters.maxKm) : null,
              enabled: !_noPosition),
          SwitchListTile(
            key: const Key('cleanup-no-position'),
            title: Text(l10n.cleanupNoPosition),
            value: _noPosition,
            // Nothing is both far away and without a position.
            onChanged: _km.text.trim().isEmpty ? (v) => setState(() => _noPosition = v) : null,
          ),
          SwitchListTile(
            key: const Key('cleanup-one-day'),
            title: Row(children: [Flexible(child: Text(l10n.cleanupOneDay)), InfoHint(l10n.cleanupOneDayInfo)]),
            value: _oneDay,
            onChanged: (v) => setState(() => _oneDay = v),
          ),
          SwitchListTile(
            key: const Key('cleanup-same-name'),
            title: Row(children: [Flexible(child: Text(l10n.cleanupSameName)), InfoHint(l10n.cleanupSameNameInfo)]),
            value: _sameName,
            onChanged: (v) => setState(() => _sameName = v),
          ),
          const SizedBox(height: 8),
          _text(const Key('cleanup-name'), l10n.cleanupNameContains, _name),
          _text(const Key('cleanup-not-name'), l10n.cleanupNameExcludes, _notName),
          if (hybrid) ...[
            const Divider(),
            ListTile(
              key: const Key('cleanup-nightly'),
              leading: const Icon(Icons.bedtime_outlined),
              title: Text(l10n.cleanupNightly),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => openWebLink(context, ref, widget.serverId, WebLink.contactCleanup, title: l10n.cleanupNightly),
            ),
          ],
        ]),
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            error is ActionFailed && error.code == 'own_position_unknown'
                ? l10n.cleanupNoOwnPosition
                : actionErrorText(l10n, error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('cleanup-search'),
            icon: s.searching
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.search),
            label: Text(filters.any || bad ? l10n.cleanupShow : l10n.cleanupPickFilter),
            onPressed: s.searching || bad || !filters.any
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    _ctl.search(_scope, filters);
                  },
          ),
        ),
      ),
    ]);
  }

  // ---------------------------------------------------------------- preview

  Widget _preview(AppLocalizations l10n, CleanupState s, CleanupPreview p) {
    final small = Theme.of(context).textTheme.bodySmall;
    final scheme = Theme.of(context).colorScheme;
    final kept = [
      for (final e in p.keptReasons.entries)
        if (e.value > 0) '${cleanupOutcomeText(l10n, e.key)}: ${e.value}',
    ];
    final tooMany = s.selected.length > cleanupMaxKeys;
    return Column(children: [
      if (p.keptBack > 0)
        ListTile(
          key: const Key('cleanup-kept'),
          dense: true,
          leading: const Icon(Icons.shield_outlined),
          title: Text(l10n.cleanupKept(p.keptBack)),
          subtitle: Text(kept.join(' · ')),
        ),
      if (p.contacts.isEmpty)
        Expanded(
          child: Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(l10n.cleanupNone))),
        )
      else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
          child: Row(children: [
            Expanded(child: Text(l10n.cleanupSelected(s.selected.length, p.contacts.length), style: small)),
            TextButton(
              key: const Key('cleanup-all'),
              onPressed: s.selected.length == p.contacts.length ? null : _ctl.selectAll,
              child: Text(l10n.cleanupSelectAll),
            ),
            TextButton(
              key: const Key('cleanup-none'),
              onPressed: s.selected.isEmpty ? null : _ctl.selectNone,
              child: Text(l10n.cleanupSelectNone),
            ),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: Scrollbar(
            child: ListView.builder(
              itemCount: p.contacts.length,
              itemBuilder: (_, i) => _row(l10n, p, p.contacts[i], s.selected.contains(p.contacts[i].publicKey)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            if (tooMany)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(l10n.cleanupTooMany(cleanupMaxKeys), style: TextStyle(color: scheme.error)),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('cleanup-delete'),
                style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.cleanupDelete(s.selected.length)),
                onPressed: s.selected.isEmpty || tooMany ? null : () => _delete(s),
              ),
            ),
          ]),
        ),
      ],
    ]);
  }

  Widget _row(AppLocalizations l10n, CleanupPreview p, CleanupContact c, bool ticked) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final facts = [
      agoText(l10n, c.lastSeen),
      if (c.distanceKm != null) l10n.distanceKm(_kmText(c.distanceKm!)),
      if (p.scope == CleanupScope.all) c.onDevice ? l10n.storedOnRadio : l10n.storedInCache,
    ];
    return ListTile(
      key: ValueKey(c.publicKey),
      contentPadding: const EdgeInsets.only(left: 4, right: 4),
      horizontalTitleGap: 4,
      leading: Checkbox(value: ticked, onChanged: (_) => _ctl.toggle(c.publicKey)),
      title: Row(children: [
        Icon(nodeIcon(c.type), size: 18),
        const SizedBox(width: 6),
        Flexible(
          child: Text(c.name.isEmpty ? c.publicKey.substring(0, 12) : c.name,
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ]),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(facts.join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          [for (final r in c.reasons) _reason(l10n, r, c, locale)].join(', '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ]),
      trailing: IconButton(
        tooltip: l10n.contactInfo,
        icon: const Icon(Icons.info_outline, size: 20),
        onPressed: () => openContactDetails(context, widget.serverId, c.publicKey),
      ),
      onTap: () => _ctl.toggle(c.publicKey),
    );
  }

  /// A filter the contact matched, with what it means for this contact.
  String _reason(AppLocalizations l10n, String r, CleanupContact c, String locale) => switch (r) {
        'not_heard_days' => l10n.cleanupReasonSilent,
        'farther_than_km' => l10n.cleanupReasonFar,
        'no_position' => l10n.cleanupReasonNoPosition,
        'heard_one_day' => c.lastSeen == null
            ? l10n.cleanupReasonOneDay
            : l10n.cleanupReasonOneDayOn(
                DateFormat.yMd(locale).format(DateTime.fromMillisecondsSinceEpoch(c.lastSeen! * 1000))),
        'same_name' => c.newerKey == null
            ? l10n.cleanupReasonSameName
            : l10n.cleanupReasonNewer(c.newerKey!.substring(0, 8), agoText(l10n, c.newerLastSeen)),
        'name_contains' || 'name_excludes' => l10n.cleanupReasonName,
        'types' => l10n.cleanupReasonType,
        _ => r,
      };

  // ----------------------------------------------------------- run and result

  Widget _running(AppLocalizations l10n, CleanupState s) {
    final p = s.progress;
    final total = p?.total ?? 0;
    final deleting = p?.phase == 'delete';
    final failed = p?.failed ?? 0;
    return Padding(
      key: const Key('cleanup-running'),
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(deleting ? l10n.cleanupProgress(p?.deleted ?? p?.done ?? 0, total) : l10n.cleanupBackup,
            style: Theme.of(context).textTheme.titleMedium),
        if (failed > 0) Text(l10n.cleanupFailed(failed)),
        const SizedBox(height: 16),
        LinearProgressIndicator(value: deleting && total > 0 ? (p?.done ?? 0) / total : null),
        const SizedBox(height: 16),
        Text(l10n.cleanupMayLeave, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        OutlinedButton(
          key: const Key('cleanup-cancel'),
          onPressed: s.op == null || !s.op!.cancellable || s.cancelling ? null : _ctl.cancel,
          child: Text(l10n.cancel),
        ),
      ]),
    );
  }

  Widget _ended(AppLocalizations l10n, CleanupState s) {
    final theme = Theme.of(context);
    final r = s.result;
    final e = s.runError;
    final before = s.progress?.deleted ?? 0;
    return Column(key: const Key('cleanup-ended'), children: [
      Expanded(
        child: ListView(children: [
          if (r != null)
            ListTile(
              leading: Icon(r.cancelled ? Icons.stop_circle_outlined : Icons.check_circle_outline),
              title: Text(r.cancelled ? l10n.cleanupCancelled(r.deleted) : l10n.cleanupDone(r.deleted)),
              subtitle: r.backup == null ? null : Text(l10n.cleanupBackupFile(r.backup!)),
            ),
          if (e != null)
            ListTile(
              leading: Icon(Icons.error_outline, color: theme.colorScheme.error),
              title: Text(opErrorText(l10n, e)),
              subtitle: before > 0 ? Text(l10n.cleanupDone(before)) : null,
            ),
          if (r != null && r.failed > 0) ...[
            _header(l10n.cleanupFailed(r.failed)),
            for (final f in r.failures)
              ListTile(
                dense: true,
                title: Text(f.name.isEmpty ? f.publicKey.substring(0, 12) : f.name),
                subtitle: Text(cleanupOutcomeText(l10n, f.outcome)),
              ),
          ],
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const Key('cleanup-close'),
            onPressed: _ctl.backToFilters,
            child: Text(l10n.close),
          ),
        ),
      ),
    ]);
  }
}

String _kmText(double km) => km == km.roundToDouble() || km >= 10 ? '${km.round()}' : km.toStringAsFixed(1);

/// Why a contact was kept back or not deleted.
String cleanupOutcomeText(AppLocalizations l10n, String outcome) => switch (outcome) {
      'protected' => l10n.cleanupKeptProtected,
      'direct_messages' => l10n.cleanupKeptMessages,
      'my_repeater' => l10n.cleanupKeptMyRepeater,
      'saved_path' => l10n.cleanupKeptSavedPath,
      'room' => l10n.cleanupKeptRoom,
      'blocked' => l10n.cleanupKeptBlocked,
      'not_found' => l10n.cleanupOutGone,
      'on_device' => l10n.cleanupOutOnRadio,
      'not_on_device' => l10n.cleanupOutNotOnRadio,
      'radio_timeout' => l10n.outRadioTimeout,
      'radio_rejected' => l10n.outRadioRejected,
      'not_connected' => l10n.outNotConnected,
      'radio_changed' => l10n.outRadioChanged,
      _ => outcome,
    };

void openContactCleanup(BuildContext context, String serverId) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ContactCleanupPage(serverId: serverId)),
    );
