// Contact cleanup (T30): filters, a preview with ticks, then the deletion of
// exactly the ticked contacts with progress and cancel. Owners, with the
// server feature `contacts.cleanup`; without it the web page opens.
import 'dart:math' as math;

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
import 'cleanup_filters.dart';
import 'cleanup_nightly_page.dart';
import 'contact_details_page.dart' show openContactDetails;

class ContactCleanupPage extends ConsumerStatefulWidget {
  const ContactCleanupPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<ContactCleanupPage> createState() => _ContactCleanupPageState();
}

class _ContactCleanupPageState extends ConsumerState<ContactCleanupPage> {
  late CleanupInput _input = () {
    final s = ref.read(contactCleanupProvider(widget.serverId));
    return CleanupInput(s.scope, s.filters);
  }();

  /// A radio of the phone's own: the memory is the phone's.
  bool get _radio => ref.read(deviceProvider(widget.serverId)) != null;

  ContactCleanup get _ctl => ref.read(contactCleanupProvider(widget.serverId).notifier);

  Future<void> _delete(CleanupState s) async {
    final l10n = AppLocalizations.of(context);
    final preview = s.preview;
    if (preview == null || s.selected.isEmpty) return;
    final repeaters =
        preview.contacts.where((c) => c.type == NodeType.repeater && s.selected.contains(c.publicKey)).length;
    final onRadio = preview.scope != CleanupScope.cache;
    final ok = await confirm(
      context,
      l10n.cleanupConfirmTitle(s.selected.length),
      [
        if (_radio)
          onRadio ? l10n.cleanupConfirmForgetRadio : l10n.cleanupConfirmForgetPhone
        else
          onRadio ? l10n.cleanupConfirmAll : l10n.cleanupConfirmCache,
        if (repeaters > 0) l10n.cleanupConfirmRepeaters(repeaters),
        if (!_radio) l10n.cleanupConfirmBackup,
      ].join('\n\n'),
      l10n.delete,
    );
    if (ok && mounted) await _ctl.run(CleanupAction.delete);
  }

  /// Off the radio, but not forgotten.
  Future<void> _moveOff(CleanupState s) async {
    final l10n = AppLocalizations.of(context);
    final n = s.selected.length;
    final ok = _radio
        ? await confirm(context, l10n.cleanupConfirmTitleRadio(n), l10n.cleanupConfirmRadio, l10n.cleanupMove)
        : await confirm(context, l10n.cleanupConfirmTitleCache(n),
            '${l10n.cleanupConfirmDevice}\n\n${l10n.cleanupConfirmBackup}', l10n.cleanupMove);
    if (ok && mounted) await _ctl.run(CleanupAction.moveOff);
  }

  Future<void> _push(CleanupState s) async {
    final l10n = AppLocalizations.of(context);
    final n = s.selected.length;
    int? free;
    try {
      final d = await (await ref.read(backendProvider(widget.serverId).future)).radioDetails();
      if (d?.contactsMax case final max? when max > 0 && d?.contactsUsed != null) free = math.max(0, max - d!.contactsUsed!);
    } catch (_) {
      // Not known: the radio says itself when it is full.
    }
    if (!mounted) return;
    if (free != null && n > free) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.cleanupNoRoom(free, n))));
      return;
    }
    final ok = await confirm(context, l10n.cleanupConfirmTitlePush(n),
        [if (free != null) l10n.cleanupFreePlaces(free), l10n.cleanupConfirmPush].join('\n\n'), l10n.cleanupPush);
    if (ok && mounted) await _ctl.run(CleanupAction.push);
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

  Widget _filterForm(AppLocalizations l10n, CleanupState s) {
    final hybrid = ref.watch(webUiSupportProvider(widget.serverId)).value?.hybrid ?? false;
    final nightly = ref.watch(capabilitiesProvider(widget.serverId)).value?.has(Cap.cleanupNightly) ?? false;
    final filters = _input.filters;
    final error = s.searchError;
    return Column(children: [
      Expanded(
        child: ListView(children: [
          CleanupFilterFields(
            key: const Key('cleanup-filters'),
            initial: _input,
            radio: _radio,
            onChanged: (v) => setState(() => _input = v),
          ),
          if (nightly || hybrid) ...[
            const Divider(),
            ListTile(
              key: const Key('cleanup-nightly'),
              leading: const Icon(Icons.bedtime_outlined),
              title: Text(l10n.cleanupNightly),
              trailing: nightly ? const Icon(Icons.chevron_right) : const Icon(Icons.open_in_new, size: 18),
              onTap: () => nightly
                  ? Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => CleanupNightlyPage(serverId: widget.serverId),
                    ))
                  : openWebLink(context, ref, widget.serverId, WebLink.contactCleanup, title: l10n.cleanupNightly),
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
            label: Text(filters.any || _input.bad || _radio ? l10n.cleanupShow : l10n.cleanupPickFilter),
            onPressed: s.searching || _input.bad || !(filters.any || _radio)
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    _ctl.search(_input.scope, filters);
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
            if (CleanupAction.moveFrom(p.scope) case final move?)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('cleanup-move'),
                  icon: Icon(move == CleanupAction.push
                      ? Icons.cell_tower
                      : _radio
                          ? Icons.phone_android
                          : Icons.dns_outlined),
                  label: Text(move == CleanupAction.push
                      ? l10n.cleanupPushTicked(s.selected.length)
                      : _radio
                          ? l10n.cleanupMoveTicked(s.selected.length)
                          : l10n.cleanupMoveTickedCache(s.selected.length)),
                  onPressed: s.selected.isEmpty || tooMany
                      ? null
                      : () => move == CleanupAction.push ? _push(s) : _moveOff(s),
                ),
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
      if (c.distanceKm != null) l10n.distanceKm(cleanupKmText(c.distanceKm!)),
      if (p.scope == CleanupScope.all) c.onDevice ? l10n.storedOnRadio : (_radio ? l10n.storedOnPhone : l10n.storedInCache),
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
    final going = p?.phase == 'delete' || p?.phase == 'push';
    final push = s.action == CleanupAction.push;
    final failed = p?.failed ?? 0;
    return Padding(
      key: const Key('cleanup-running'),
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            !_radio && !push && !going
                ? l10n.cleanupBackup
                : switch (s.action) {
                    CleanupAction.push => l10n.cleanupProgressPush(p?.deleted ?? 0, total),
                    CleanupAction.moveOff => l10n.cleanupProgressRadio(p?.deleted ?? 0, total),
                    CleanupAction.delete => l10n.cleanupProgress(p?.deleted ?? 0, total),
                  },
            style: Theme.of(context).textTheme.titleMedium),
        if (failed > 0) Text(_failed(l10n, s.action, failed)),
        const SizedBox(height: 16),
        LinearProgressIndicator(value: going && total > 0 ? (p?.done ?? 0) / total : null),
        const SizedBox(height: 16),
        Text(push ? l10n.cleanupMayLeavePush : (_radio ? l10n.cleanupMayLeaveRadio : l10n.cleanupMayLeave), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        OutlinedButton(
          key: const Key('cleanup-cancel'),
          onPressed: s.op == null || !s.op!.cancellable || s.cancelling ? null : _ctl.cancel,
          child: Text(l10n.cancel),
        ),
      ]),
    );
  }

  String _failed(AppLocalizations l10n, CleanupAction a, int n) => switch (a) {
        CleanupAction.moveOff => l10n.cleanupFailedRadio(n),
        CleanupAction.push => l10n.cleanupFailedPush(n),
        CleanupAction.delete => l10n.cleanupFailed(n),
      };

  String _done(AppLocalizations l10n, CleanupAction a, int n) => switch (a) {
        CleanupAction.moveOff => _radio ? l10n.cleanupDoneRadio(n) : l10n.cleanupDoneCache(n),
        CleanupAction.push => l10n.cleanupDonePush(n),
        CleanupAction.delete => l10n.cleanupDone(n),
      };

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
              title: Text(!r.cancelled
                  ? _done(l10n, s.action, r.deleted)
                  : (s.action != CleanupAction.delete ? l10n.cleanupCancelledRadio(r.deleted) : l10n.cleanupCancelled(r.deleted))),
              subtitle: r.backup == null ? null : Text(l10n.cleanupBackupFile(r.backup!)),
            ),
          if (e != null)
            ListTile(
              leading: Icon(Icons.error_outline, color: theme.colorScheme.error),
              title: Text(opErrorText(l10n, e)),
              subtitle: before > 0 ? Text(_done(l10n, s.action, before)) : null,
            ),
          if (r != null && r.failed > 0) ...[
            CleanupHeader(_failed(l10n, s.action, r.failed)),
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

/// Why a contact was kept back or not deleted.
String cleanupOutcomeText(AppLocalizations l10n, String outcome) => switch (outcome) {
      'protected' => l10n.cleanupKeptProtected,
      'favourite' => l10n.cleanupKeptFavourite,
      'own_paths' => l10n.cleanupKeptOwnPaths,
      'direct_messages' => l10n.cleanupKeptMessages,
      'my_repeater' => l10n.cleanupKeptMyRepeater,
      'saved_path' => l10n.cleanupKeptSavedPath,
      'room' => l10n.cleanupKeptRoom,
      'blocked' => l10n.cleanupKeptBlocked,
      'not_found' => l10n.cleanupOutGone,
      'on_device' => l10n.cleanupOutOnRadio,
      'not_on_device' => l10n.cleanupOutNotOnRadio,
      'contacts_full' => l10n.errContactsFull,
      'radio_timeout' => l10n.outRadioTimeout,
      'radio_rejected' => l10n.outRadioRejected,
      'not_connected' => l10n.outNotConnected,
      'radio_offline' || 'unreachable' || 'network' || 'timeout' => l10n.linkOffline,
      'radio_changed' => l10n.outRadioChanged,
      // `failed`, or a reason of a newer server.
      _ => l10n.cleanupKeptOther,
    };

void openContactCleanup(BuildContext context, String serverId) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ContactCleanupPage(serverId: serverId)),
    );
