// The repeater's settings (WebView migration part 3, testing week T13), in
// place of the web UI's Settings pane: name, position, passwords, radio,
// adverts and flooding, repeating and the advanced timings. Nothing is read
// on opening (each field is one trip over the mesh): the screen shows what
// was read last, marked with when, and the read buttons ask the repeater.
// Only the fields changed here are written, after a confirmation that is
// stricter for what can cut the owner off (radio, admin password). The
// web UI's actions (adverts, clock, reboot, power off) are in the menu.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/cli_rules.dart' show nameCanBeTyped, nameTyped;
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import 'op_runner.dart' show answerTime, opErrorText;
import 'position_picker.dart';
import 'radio_providers.dart';
import 'repeater_neighbours_page.dart' show repeaterOutcomeText;
import 'repeater_settings.dart';

String settingGroupTitle(AppLocalizations l10n, SettingGroup g) => switch (g) {
      SettingGroup.identity => l10n.rsGroupIdentity,
      SettingGroup.passwords => l10n.rsGroupPasswords,
      SettingGroup.radio => l10n.rsGroupRadio,
      SettingGroup.adverts => l10n.rsGroupAdverts,
      SettingGroup.repeating => l10n.rsGroupRepeating,
      SettingGroup.advanced => l10n.rsGroupAdvanced,
    };

String settingLabel(AppLocalizations l10n, String key) => switch (key) {
      'name' => l10n.rsName,
      'lat' => l10n.rsLat,
      'lon' => l10n.rsLon,
      'owner.info' => l10n.rsOwnerInfo,
      'password' => l10n.rsPassword,
      'guest.password' => l10n.rsGuestPassword,
      'radio' => l10n.rsRadio,
      'tx' => l10n.rsTx,
      'radio.rxgain' => l10n.rsRxgain,
      'advert.interval' => l10n.rsAdvertInterval,
      'flood.advert.interval' => l10n.rsFloodAdvertInterval,
      'flood.max' => l10n.rsFloodMax,
      'flood.max.unscoped' => l10n.rsFloodMaxUnscoped,
      'flood.max.advert' => l10n.rsFloodMaxAdvert,
      'repeat' => l10n.rsRepeat,
      'allow.read.only' => l10n.rsAllowReadOnly,
      'multi.acks' => l10n.rsMultiAcks,
      'loop.detect' => l10n.rsLoopDetect,
      'dutycycle' => l10n.rsDutycycle,
      'path.hash.mode' => l10n.rsPathHashMode,
      'rxdelay' => l10n.rsRxdelay,
      'txdelay' => l10n.rsTxdelay,
      'direct.txdelay' => l10n.rsDirectTxdelay,
      'int.thresh' => l10n.rsIntThresh,
      'agc.reset.interval' => l10n.rsAgcReset,
      'cad' => l10n.rsCad,
      _ => key,
    };

String settingHelp(AppLocalizations l10n, String key) => switch (key) {
      'name' => l10n.rsNameHelp,
      'lat' || 'lon' => l10n.rsPositionHelp,
      'owner.info' => l10n.rsOwnerInfoHelp,
      'password' => l10n.rsPasswordHelp,
      'guest.password' => l10n.rsGuestPasswordHelp,
      'radio' => l10n.rsRadioHelp,
      'tx' => l10n.rsTxHelp,
      'radio.rxgain' => l10n.rsRxgainHelp,
      'advert.interval' => l10n.rsAdvertIntervalHelp,
      'flood.advert.interval' => l10n.rsFloodAdvertIntervalHelp,
      'flood.max' => l10n.rsFloodMaxHelp,
      'flood.max.unscoped' => l10n.rsFloodMaxUnscopedHelp,
      'flood.max.advert' => l10n.rsFloodMaxAdvertHelp,
      'repeat' => l10n.rsRepeatHelp,
      'allow.read.only' => l10n.rsAllowReadOnlyHelp,
      'multi.acks' => l10n.rsMultiAcksHelp,
      'loop.detect' => l10n.rsLoopDetectHelp,
      'dutycycle' => l10n.rsDutycycleHelp,
      'path.hash.mode' => l10n.rsPathHashModeHelp,
      'rxdelay' => l10n.rsRxdelayHelp,
      'txdelay' => l10n.rsTxdelayHelp,
      'direct.txdelay' => l10n.rsDirectTxdelayHelp,
      'int.thresh' => l10n.rsIntThreshHelp,
      'agc.reset.interval' => l10n.rsAgcResetHelp,
      'cad' => l10n.rsCadHelp,
      _ => '',
    };

/// The text of a [settingError] code.
String settingErrorText(AppLocalizations l10n, SettingSpec s, String code) => switch (code) {
      'empty' => l10n.rsErrEmpty,
      'control' => l10n.rsErrControl,
      'long' => l10n.rsErrLong(settingMaxBytes(s) ?? 0),
      'blank' => l10n.rsErrBlank,
      'number' => l10n.rsErrNumber,
      'integer' => l10n.rsErrInteger,
      'range' => s.max == null ? l10n.rsErrMin('${s.min}') : l10n.rsErrRange('${s.min}', '${s.max}'),
      'step' => l10n.rsErrStep(s.step ?? 1),
      'radio' => l10n.rsErrRadio,
      'command' => l10n.rsErrCommand,
      'mismatch' => l10n.rsErrMismatch,
      _ => code,
    };

/// The text of a [settingWarning] code.
String settingWarningText(AppLocalizations l10n, SettingSpec s, String code) =>
    l10n.rsWarnUnusual(code == 'range' || code == 'integer' || code == 'step' ? settingErrorText(l10n, s, code) : code);

/// A value as the list shows it.
String settingShown(AppLocalizations l10n, SettingSpec s, String value, {bool reveal = false}) {
  switch (s.kind) {
    case SettingKind.secret:
      return reveal ? value : '••••••';
    case SettingKind.onOff:
      return value == 'on' ? l10n.rsOn : l10n.rsOff;
    case SettingKind.zeroOne:
      return value == '1' ? l10n.rsOn : l10n.rsOff;
    case SettingKind.radio:
      final p = value.split(',');
      return p.length == 4 ? '${p[0]} MHz · ${p[1]} kHz · SF ${p[2]} · CR ${p[3]}' : value;
    case SettingKind.multiline:
      return value.isEmpty ? '—' : multilineFromWire(value);
    case SettingKind.number when s.key == 'dutycycle':
      return '$value %';
    case _:
      return value.isEmpty ? '—' : value;
  }
}

/// A code in words, for the brackets behind "not read"; one without words as it is.
String _reason(AppLocalizations l10n, String code) {
  final text = opErrorText(l10n, ActionFailed(code));
  return text == l10n.actionFailed(code) ? code : text.replaceFirst(RegExp(r'\.$'), '');
}

/// Why a field was not read.
String settingReadErrorText(AppLocalizations l10n, String code) => switch (code) {
      'radio_timeout' => l10n.rsReadNoReply,
      'not_tried' => l10n.rsReadNotTried,
      'cancelled' => l10n.rsReadCancelled,
      _ => l10n.rsReadFailed(_reason(l10n, code)),
    };

/// How a write of the field went.
String settingWrittenText(AppLocalizations l10n, String key, RepeaterSettingWritten w) => switch (w.status) {
      'applied' => l10n.rsWritten,
      'reboot_required' => l10n.rsWrittenReboot,
      'unsupported' => l10n.rsWriteUnsupported,
      _ => switch (w.error) {
          'radio_timeout' => key == 'password' ? l10n.rsWriteNoReplyPassword : l10n.rsWriteNoReply,
          'refused' => l10n.rsWriteRefused(w.message ?? '—'),
          'not_tried' || 'cancelled' => l10n.rsWriteNotTried,
          _ => l10n.rsWriteFailed(_reason(l10n, w.error ?? '—')),
        },
    };

class RepeaterSettingsPage extends ConsumerStatefulWidget {
  const RepeaterSettingsPage({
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
  /// an admin's; null not known (offered, the server checks).
  final bool? isAdmin;

  @override
  ConsumerState<RepeaterSettingsPage> createState() => _RepeaterSettingsPageState();
}

class _RepeaterSettingsPageState extends ConsumerState<RepeaterSettingsPage> {
  /// Edited values (as they would be sent), until written or dropped. Kept
  /// here only: a password typed is gone with the page.
  final _drafts = <String, String>{};
  bool _revealGuest = false;

  /// The elapsed time of what runs, whoever started it.
  late final Timer _tick = Timer.periodic(const Duration(seconds: 1), (_) {
    if (mounted && ref.read(repeaterSettingsProvider(_key)).busy) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    _tick;
    // Outcomes of an earlier visit are old news.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ctl.forgetOutcomes();
    });
  }

  (String, String) get _key => (widget.serverId, widget.publicKey);
  RepeaterSettings get _ctl => ref.read(repeaterSettingsProvider(_key).notifier);

  String get _name => widget.name.isEmpty ? AppLocalizations.of(context).typeRepeater : widget.name;

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  bool? _admin(List<RepeaterInfo>? list) {
    for (final r in list ?? const <RepeaterInfo>[]) {
      if (r.publicKey == widget.publicKey && r.sessionKnown) return r.role?.isAdmin ?? false;
    }
    return widget.isAdmin;
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _read(List<String> fields) => _ctl.read(fields);

  // ------------------------------------------------------------ editing

  Future<void> _edit(SettingSpec s, SettingState f) async {
    final l10n = AppLocalizations.of(context);
    final current = _drafts[s.key] ?? f.value ?? '';
    final String? v;
    switch (s.kind) {
      case SettingKind.onOff || SettingKind.zeroOne:
        final on = s.kind == SettingKind.onOff ? 'on' : '1';
        final off = s.kind == SettingKind.onOff ? 'off' : '0';
        v = current == on ? off : on;
      case SettingKind.choice:
        v = await _pickChoice(l10n, s, current);
      case SettingKind.radio:
        v = await showDialog<String>(
          context: context,
          builder: (_) => _RadioEditor(label: settingLabel(l10n, s.key), help: settingHelp(l10n, s.key), value: current),
        );
      case _:
        v = await showDialog<String>(
          context: context,
          builder: (_) => _TextEditor(
            spec: s,
            label: settingLabel(l10n, s.key),
            help: settingHelp(l10n, s.key),
            value: s.writeOnly ? '' : current,
          ),
        );
    }
    if (v == null || !mounted) return;
    setState(() {
      if (v == f.value && !s.writeOnly) {
        _drafts.remove(s.key);
      } else {
        _drafts[s.key] = v!;
      }
    });
  }

  Future<String?> _pickChoice(AppLocalizations l10n, SettingSpec s, String current) => showDialog<String>(
        context: context,
        builder: (c) => SimpleDialog(
          title: Text(settingLabel(l10n, s.key)),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(settingHelp(l10n, s.key), style: Theme.of(c).textTheme.bodySmall),
            ),
            RadioGroup<String>(
              groupValue: current,
              onChanged: (o) => Navigator.pop(c, o),
              child: Column(children: [
                for (final o in {...s.options, if (current.isNotEmpty) current})
                  RadioListTile<String>(key: Key('choice-$o'), value: o, title: Text(o)),
              ]),
            ),
          ],
        ),
      );

  Future<void> _pickPosition(RepeaterSettingsState st) async {
    final l10n = AppLocalizations.of(context);
    double? n(String k) => double.tryParse(_drafts[k] ?? st.field(k).value ?? '');
    final picked = await Navigator.of(context).push<PickedPosition>(MaterialPageRoute(
      builder: (_) => PositionPickerPage(
        serverId: widget.serverId,
        title: '$_name: ${l10n.rsPickOnMap}',
        lat: n('lat'),
        lon: n('lon'),
        saveLabel: l10n.rsUsePosition,
      ),
    ));
    if (picked == null || !mounted) return;
    setState(() {
      for (final (k, v) in [('lat', picked.lat), ('lon', picked.lon)]) {
        final t = v.toStringAsFixed(6);
        if (t == st.field(k).value) {
          _drafts.remove(k);
        } else {
          _drafts[k] = t;
        }
      }
    });
  }

  // ------------------------------------------------------------ writing

  Future<void> _apply(RepeaterSettingsState st) async {
    final l10n = AppLocalizations.of(context);
    final values = {
      for (final g in settingGroups.values)
        for (final s in g)
          if (_drafts.containsKey(s.key)) s.key: _drafts[s.key]!,
    };
    for (final e in values.entries) {
      final s = settingSpecs[e.key]!;
      final err = settingError(s, e.value);
      if (err != null) {
        _snack('${settingLabel(l10n, s.key)}: ${settingErrorText(l10n, s, err)}');
        return;
      }
    }
    if (values.isEmpty) return;
    final radio = ref.read(deviceProvider(widget.serverId)) != null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _ApplyDialog(name: widget.name, values: values, known: st, onRadio: radio),
    );
    if (ok != true || !mounted) return;
    _ctl.clearWritten();
    final res = await _ctl.write(values);
    if (!mounted) return;
    if (res == null) {
      final e = ref.read(repeaterSettingsProvider(_key)).error;
      final text = e == null ? l10n.rsWriteAllFailed : opErrorText(l10n, e);
      _snack(withMaybeDone(l10n, e, text));
      return;
    }
    var done = 0, failed = 0, unsupported = 0;
    setState(() {
      for (final f in values.keys) {
        final w = res.fields[f];
        if (w == null) {
          failed++;
        } else if (w.done) {
          done++;
          _drafts.remove(f);
        } else if (w.status == 'unsupported') {
          unsupported++;
          _drafts.remove(f);
        } else {
          failed++;
        }
      }
    });
    _snack([
      if (done > 0) l10n.rsWroteCount(done),
      if (unsupported > 0) l10n.rsUnsupportedCount(unsupported),
      if (failed > 0) l10n.rsFailedCount(failed),
    ].join(' · '));
  }

  // ------------------------------------------------------------ actions

  Future<void> _action(RepeaterAction a) async {
    final l10n = AppLocalizations.of(context);
    String? confirmName;
    switch (a) {
      case RepeaterAction.floodAdvert:
        if (!await confirm(context, l10n.rsActFlood, l10n.rsActFloodBody, l10n.rsActSend)) return;
      case RepeaterAction.reboot:
        if (!await confirm(context, l10n.rsRebootTitle(_name), l10n.rsRebootBody, l10n.rsActRebootButton)) return;
      case RepeaterAction.poweroff:
        if (widget.name.trim().isEmpty) {
          _snack(l10n.rsPoweroffNoName);
          return;
        }
        if (!nameCanBeTyped(widget.name)) {
          if (!await confirm(context, l10n.rsActPoweroff, l10n.rsPoweroffBody, l10n.rsActPoweroffButton)) return;
          confirmName = widget.name.trim();
          break;
        }
        confirmName = await showDialog<String>(
          context: context,
          builder: (_) => _NameConfirmDialog(
            name: widget.name,
            title: l10n.rsActPoweroff,
            body: l10n.rsPoweroffBody,
            ok: l10n.rsActPoweroffButton,
          ),
        );
        if (confirmName == null) return;
      case _:
        break;
    }
    if (!mounted) return;
    final out = await _ctl.action(a, confirmName: confirmName);
    if (!mounted) return;
    if (out == null) {
      final e = ref.read(repeaterSettingsProvider(_key)).error;
      final text = e == null ? l10n.rsWriteAllFailed : opErrorText(l10n, e);
      _snack(withMaybeDone(l10n, e, text));
      return;
    }
    _snack(switch (out.outcome) {
      'applied' => out.message == null ? l10n.rsActDone : '${l10n.rsActDone} ${out.message}',
      'sent' => a == RepeaterAction.poweroff ? l10n.rsPoweroffSent : l10n.rsRebootSent,
      _ => repeaterOutcomeText(l10n, out),
    });
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final st = ref.watch(repeaterSettingsProvider(_key));
    final radio = isRadioNow(ref, widget.serverId);
    final admin = _admin(ref.watch(repeatersProvider(widget.serverId)).value) ?? true;
    final can = admin && !st.busy;
    final failedReads = [
      for (final s in settingSpecs.values)
        if (!s.writeOnly && st.field(s.key).readError != null) s.key,
    ];
    Widget header(SettingGroup g) {
      final fields = readableFields(settingGroups[g]!);
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 4, 0),
        child: Row(children: [
          Expanded(
            child: Text(settingGroupTitle(l10n, g).toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
          ),
          TextButton.icon(
            key: Key('read-group-${g.name}'),
            icon: const Icon(Icons.download, size: 18),
            label: Text(l10n.rsReadGroup),
            onPressed: can && fields.isNotEmpty ? () => _read(fields) : null,
          ),
        ]),
      );
    }

    return PopScope(
      // A write that runs goes on without the page; its outcome lands.
      canPop: _drafts.isEmpty || st.task == SettingsTask.write,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirm(context, l10n.rsLeaveTitle, l10n.rsLeaveBody, l10n.discard) && context.mounted) {
          setState(_drafts.clear);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: toolTitle(context, l10n.rsTitle, _name),
          actions: [
            IconButton(
              key: const Key('settings-read-all'),
              tooltip: l10n.rsReadAll,
              icon: const Icon(Icons.download),
              onPressed: can ? () => _read(readableFields(settingSpecs.values)) : null,
            ),
            PopupMenuButton<RepeaterAction>(
              key: const Key('settings-menu'),
              enabled: can,
              onSelected: _action,
              itemBuilder: (_) => [
                PopupMenuItem(value: RepeaterAction.zerohopAdvert, child: Text(l10n.rsActZerohop)),
                PopupMenuItem(value: RepeaterAction.floodAdvert, child: Text(l10n.rsActFlood)),
                PopupMenuItem(value: RepeaterAction.clockSync, child: Text(radio ? l10n.rsActClockSyncRadio : l10n.rsActClockSync)),
                const PopupMenuDivider(),
                PopupMenuItem(value: RepeaterAction.reboot, child: Text(l10n.rsActReboot)),
                PopupMenuItem(
                  value: RepeaterAction.poweroff,
                  child: Text(l10n.rsActPoweroff, style: TextStyle(color: theme.colorScheme.error)),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: _drafts.isEmpty
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(children: [
                    TextButton(
                      key: const Key('settings-discard'),
                      onPressed: st.busy ? null : () => setState(_drafts.clear),
                      child: Text(l10n.discard),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      key: const Key('settings-apply'),
                      icon: const Icon(Icons.check),
                      label: Text(l10n.rsApply(_drafts.length)),
                      onPressed: can ? () => _apply(st) : null,
                    ),
                  ]),
                ),
              ),
        body: ListView(children: [
          if (!admin)
            _Banner(icon: Icons.lock_outline, text: l10n.rsAdminOnly, color: theme.colorScheme.error),
          if (st.busy) _busy(l10n, theme, st),
          if (!st.busy && st.error != null)
            _Banner(
              icon: Icons.error_outline,
              color: theme.colorScheme.error,
              text: withMaybeDone(l10n, st.error, opErrorText(l10n, st.error!)),
            ),
          if (st.rebootNeeded)
            _Banner(
              key: const Key('settings-reboot-banner'),
              icon: Icons.restart_alt,
              text: l10n.rsRebootNeeded,
              action: TextButton(
                onPressed: can ? () => _action(RepeaterAction.reboot) : null,
                child: Text(l10n.rsActRebootButton),
              ),
            ),
          if (st.lastWrite != null) ..._passwordNotes(l10n, st.lastWrite!),
          if (failedReads.isNotEmpty && !st.busy)
            _Banner(
              icon: Icons.sync_problem,
              text: l10n.rsReadFailedSome(failedReads.length),
              action: TextButton(
                key: const Key('settings-read-failed'),
                onPressed: can ? () => _read(failedReads) : null,
                child: Text(l10n.rsReadAgain),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(l10n.rsIntro, style: theme.textTheme.bodySmall),
          ),
          for (final g in SettingGroup.values) ...[
            header(g),
            if (g == SettingGroup.radio)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.rsRadioNote, style: theme.textTheme.bodySmall),
              ),
            for (final s in settingGroups[g]!) _row(l10n, theme, st, s, admin),
            if (g == SettingGroup.identity)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const Key('settings-pick-position'),
                    icon: const Icon(Icons.place_outlined),
                    label: Text(l10n.rsPickOnMap),
                    onPressed: can && st.field('lat').known && st.field('lon').known ? () => _pickPosition(st) : null,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _busy(AppLocalizations l10n, ThemeData theme, RepeaterSettingsState st) {
    final p = st.progress;
    final total = p?.total ?? st.taskFields.length;
    final done = p?.done ?? 0;
    final text = switch (st.task!) {
      SettingsTask.read => total > 0 && p != null
          ? l10n.rsReadingStep(done, total, settingLabel(l10n, p.field ?? ''))
          : l10n.rsReading(st.taskFields.length),
      SettingsTask.write => total > 0 && p != null
          ? l10n.rsWritingStep(done, total, settingLabel(l10n, p.field ?? ''))
          : l10n.rsWriting(st.taskFields.length),
      SettingsTask.action => l10n.rsActing,
    };
    final op = st.op;
    final secs = op == null ? null : DateTime.now().difference(op.startedAt).inSeconds;
    return Card(
      key: const Key('settings-busy'),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LinearProgressIndicator(value: p != null && total > 0 ? done / total : null),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text(secs == null ? text : '$text · ${secs}s')),
            if (op != null && op.cancellable && st.task != SettingsTask.action)
              TextButton(
                key: const Key('settings-cancel'),
                onPressed: () => _ctl.cancel(),
                child: Text(l10n.cancel),
              ),
          ]),
          if (st.task == SettingsTask.read)
            Text(l10n.rsReadingHint, style: theme.textTheme.bodySmall),
        ]),
      ),
    );
  }

  List<Widget> _passwordNotes(AppLocalizations l10n, RepeaterSettingsWritten w) => [
        if (w.savedPassword == 'updated') _Banner(icon: Icons.key, text: isRadioNow(ref, widget.serverId) ? l10n.rsSavedPasswordUpdatedRadio : l10n.rsSavedPasswordUpdated),
        if (w.savedPassword == 'not_stored')
          _Banner(icon: Icons.key_off, text: isRadioNow(ref, widget.serverId) ? l10n.rsSavedPasswordNotStoredRadio : l10n.rsSavedPasswordNotStored, color: Theme.of(context).colorScheme.error),
        if (w.roomPassword == 'updated') _Banner(icon: Icons.key, text: l10n.rsRoomPasswordUpdated),
        if (w.warning == 'auto_login_off') _Banner(icon: Icons.key_off, text: l10n.rsAutoLoginOff),
        if (w.warning == 'auto_login_left_on')
          _Banner(icon: Icons.key_off, text: l10n.rsAutoLoginLeftOn, color: Theme.of(context).colorScheme.error),
      ];

  Widget _row(AppLocalizations l10n, ThemeData theme, RepeaterSettingsState st, SettingSpec s, bool admin) {
    final f = st.field(s.key);
    final draft = _drafts[s.key];
    // In the order asked for: those not done yet (all of them without progress).
    final i = st.taskFields.indexOf(s.key);
    final reading = st.task == SettingsTask.read && i >= 0 && i >= (st.progress?.done ?? 0);
    final writing = st.task == SettingsTask.write && st.taskFields.contains(s.key);
    final editable = admin && !st.busy && !f.unsupported && (s.writeOnly || f.known);
    final reveal = s.key == 'guest.password' && _revealGuest;
    final lines = <Widget>[];
    final small = theme.textTheme.bodySmall;
    if (draft != null) {
      final from = s.writeOnly ? null : (f.value == null ? '—' : settingShown(l10n, s, f.value!, reveal: reveal));
      lines.add(Text(
        from == null ? l10n.rsChangedTo(settingShown(l10n, s, draft, reveal: reveal)) : '$from → ${settingShown(l10n, s, draft, reveal: reveal)}',
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
      ));
    } else if (s.writeOnly) {
      lines.add(Text(l10n.rsWriteOnly));
    } else if (f.unsupported) {
      lines.add(Text(l10n.rsUnsupported, style: TextStyle(color: theme.hintColor)));
    } else if (f.known) {
      lines.add(Text(settingShown(l10n, s, f.value!, reveal: reveal)));
    } else {
      lines.add(Text(l10n.rsNotRead, style: TextStyle(color: theme.hintColor)));
    }
    if (f.at != null && !f.fresh && (f.known || f.unsupported)) {
      lines.add(Text(l10n.rsReadEarlier(answerTime(context, f.at!)), style: small?.copyWith(color: Colors.orange)));
    }
    if (f.readError != null) {
      lines.add(Text(settingReadErrorText(l10n, f.readError!), style: small?.copyWith(color: theme.colorScheme.error)));
    }
    final w = f.written;
    if (w != null) {
      lines.add(Text(settingWrittenText(l10n, s.key, w),
          style: small?.copyWith(
              color: w.done
                  ? Colors.green
                  : w.status == 'unsupported'
                      ? theme.hintColor
                      : theme.colorScheme.error)));
    }
    final isSwitch = s.kind == SettingKind.onOff || s.kind == SettingKind.zeroOne;
    final shownValue = draft ?? f.value;
    return ListTile(
      key: Key('setting-${s.key}'),
      title: Text(settingLabel(l10n, s.key)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines),
      isThreeLine: lines.length > 1,
      onTap: editable ? () => _edit(s, f) : null,
      onLongPress: () => _help(l10n, s),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (reading || writing)
          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
        else if (draft != null)
          IconButton(
            key: Key('undo-${s.key}'),
            tooltip: l10n.rsUndo,
            icon: const Icon(Icons.undo),
            onPressed: () => setState(() => _drafts.remove(s.key)),
          ),
        if (s.key == 'guest.password' && (f.known || draft != null))
          IconButton(
            tooltip: reveal ? l10n.rsHide : l10n.rsShow,
            icon: Icon(reveal ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _revealGuest = !_revealGuest),
          ),
        if (isSwitch && shownValue != null && !f.unsupported)
          Switch(
            key: Key('switch-${s.key}'),
            value: shownValue == 'on' || shownValue == '1',
            onChanged: editable ? (_) => _edit(s, f) : null,
          ),
        if (!s.writeOnly)
          IconButton(
            key: Key('read-${s.key}'),
            tooltip: l10n.rsReadField,
            icon: const Icon(Icons.download, size: 20),
            onPressed: admin && !st.busy ? () => _read([s.key]) : null,
          ),
      ]),
    );
  }

  void _help(AppLocalizations l10n, SettingSpec s) => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(settingLabel(l10n, s.key)),
          content: Text('${settingHelp(l10n, s.key)}\n\n${l10n.rsCliName(s.key)}'),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.close))],
        ),
      );
}

class _Banner extends StatelessWidget {
  const _Banner({super.key, required this.icon, required this.text, this.color, this.action});
  final IconData icon;
  final String text;
  final Color? color;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: TextStyle(color: color))),
            ?action,
          ]),
        ),
      );
}

/// One text, number, password or multi-line value; pops what would be sent.
class _TextEditor extends StatefulWidget {
  const _TextEditor({required this.spec, required this.label, required this.help, required this.value});
  final SettingSpec spec;
  final String label;
  final String help;
  final String value;

  @override
  State<_TextEditor> createState() => _TextEditorState();
}

class _TextEditorState extends State<_TextEditor> {
  late final _ctl = TextEditingController(
      text: widget.spec.kind == SettingKind.multiline ? multilineFromWire(widget.value) : widget.value);
  final _again = TextEditingController();
  bool _hide = true;

  SettingSpec get _s => widget.spec;
  bool get _secret => _s.kind == SettingKind.secret;
  bool get _twice => _s.key == 'password';

  @override
  void dispose() {
    _ctl.dispose();
    _again.dispose();
    super.dispose();
  }

  String get _value => switch (_s.kind) {
        SettingKind.multiline => multilineToWire(_ctl.text),
        SettingKind.secret => _ctl.text,
        SettingKind.number => numberText(_ctl.text),
        _ => _ctl.text.trim(),
      };

  String? get _error {
    final e = settingError(_s, _value);
    if (e != null) return e;
    if (_twice && _again.text != _ctl.text) return 'mismatch';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final err = _error;
    // An empty field says nothing yet; the button stays off all the same.
    final shown = _ctl.text.isEmpty && err == 'empty' ? null : err;
    final warning = err == null ? settingWarning(_s, _value) : null;
    final max = settingMaxBytes(_s);
    final number = _s.kind == SettingKind.number;
    InputDecoration deco(String label, {String? error, bool counter = true, String? helper}) => InputDecoration(
          labelText: label,
          errorText: error,
          errorMaxLines: 3,
          helperText: helper,
          helperMaxLines: 3,
          helperStyle: helper == null ? null : const TextStyle(color: Colors.orange),
          counterText: counter && max != null ? '${utf8.encode(_ctl.text).length} / $max' : null,
          suffixIcon: _secret
              ? IconButton(
                  icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _hide = !_hide),
                )
              : null,
        );
    return AlertDialog(
      title: Text(widget.label),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.help, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          TextField(
            key: const Key('setting-editor'),
            controller: _ctl,
            autofocus: true,
            obscureText: _secret && _hide,
            autocorrect: !_secret && !number,
            enableSuggestions: !_secret && !number,
            minLines: _s.kind == SettingKind.multiline ? 3 : 1,
            maxLines: _s.kind == SettingKind.multiline ? 6 : 1,
            keyboardType: number
                ? const TextInputType.numberWithOptions(signed: true, decimal: true)
                : _s.kind == SettingKind.multiline
                    ? TextInputType.multiline
                    : TextInputType.text,
            onChanged: (_) => setState(() {}),
            decoration: deco(widget.label,
                error: shown == 'mismatch' ? null : (shown == null ? null : settingErrorText(l10n, _s, shown)),
                helper: warning == null ? null : settingWarningText(l10n, _s, warning)),
          ),
          if (_twice)
            TextField(
              key: const Key('setting-editor-again'),
              controller: _again,
              obscureText: _hide,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) => setState(() {}),
              decoration: deco(l10n.rsPasswordAgain,
                  counter: false,
                  error: shown == 'mismatch' && _again.text.isNotEmpty ? l10n.rsErrMismatch : null),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('setting-editor-ok'),
          onPressed: err == null ? () => Navigator.pop(context, _value) : null,
          child: Text(l10n.rsSetValue),
        ),
      ],
    );
  }
}

/// Frequency, bandwidth, SF and CR; pops `freq,bw,sf,cr`.
class _RadioEditor extends StatefulWidget {
  const _RadioEditor({required this.label, required this.help, required this.value});
  final String label;
  final String help;
  final String value;

  @override
  State<_RadioEditor> createState() => _RadioEditorState();
}

class _RadioEditorState extends State<_RadioEditor> {
  late final List<TextEditingController> _ctl = [
    for (var i = 0; i < 4; i++)
      TextEditingController(text: () {
        final p = widget.value.split(',');
        return p.length == 4 ? p[i].trim() : '';
      }()),
  ];

  @override
  void dispose() {
    for (final c in _ctl) {
      c.dispose();
    }
    super.dispose();
  }

  String get _value => _ctl.map((c) => numberText(c.text)).join(',');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ok = radioParts(_value) != null;
    final labels = [l10n.rsFreq, l10n.rsBw, l10n.rsSf, l10n.rsCr];
    return AlertDialog(
      title: Text(widget.label),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.help, style: Theme.of(context).textTheme.bodySmall),
          for (var i = 0; i < 4; i++)
            TextField(
              key: Key('radio-part-$i'),
              controller: _ctl[i],
              keyboardType: TextInputType.numberWithOptions(decimal: i < 2),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: labels[i]),
            ),
          if (!ok) ...[
            const SizedBox(height: 8),
            Text(l10n.rsErrRadio, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('setting-editor-ok'),
          onPressed: ok ? () => Navigator.pop(context, _value) : null,
          child: Text(l10n.rsSetValue),
        ),
      ],
    );
  }
}

/// What will be written, with the warnings of what can cut the owner off.
/// A change of the radio asks for the repeater's name, as the console does
/// for `set radio`.
class _ApplyDialog extends StatefulWidget {
  const _ApplyDialog({required this.name, required this.values, required this.known, required this.onRadio});

  /// Over a radio of the phone's own, without a server.
  final bool onRadio;
  final String name;
  final Map<String, String> values;
  final RepeaterSettingsState known;

  @override
  State<_ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends State<_ApplyDialog> {
  final _typed = TextEditingController();
  bool _understood = false;

  bool get _radio => widget.values.containsKey('radio');
  bool get _nameNeeded => _radio && nameCanBeTyped(widget.name);

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  bool get _ok {
    if (_nameNeeded) return nameTyped(_typed.text, widget.name);
    if (_radio || widget.values.containsKey('password')) return _understood;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = widget.values;
    Widget warn(String t) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.warning_amber, color: theme.colorScheme.error, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(t, style: TextStyle(color: theme.colorScheme.error))),
          ]),
        );
    return AlertDialog(
      title: Text(l10n.rsApplyTitle(v.length)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final e in v.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(() {
                final s = settingSpecs[e.key]!;
                final old = widget.known.field(e.key).value;
                final to = settingShown(l10n, s, e.value);
                return s.kind == SettingKind.secret || old == null
                    ? '${settingLabel(l10n, e.key)}: $to'
                    : '${settingLabel(l10n, e.key)}: ${settingShown(l10n, s, old)} → $to';
              }()),
            ),
          if (_radio) warn(l10n.rsApplyRadioWarning),
          if (v.containsKey('password')) warn(widget.onRadio ? l10n.rsApplyPasswordWarningRadio : l10n.rsApplyPasswordWarning),
          if (v.containsKey('name')) warn(widget.onRadio ? l10n.rsApplyNameNoteRadio : l10n.rsApplyNameNote),
          if (v['repeat'] == 'off') warn(l10n.rsApplyRepeatOffWarning),
          if (v.containsKey('lat') || v.containsKey('lon')) warn(l10n.rsApplyPositionNote),
          if (_nameNeeded) ...[
            const SizedBox(height: 12),
            Text(l10n.rsTypeName(widget.name)),
            TextField(
              key: const Key('apply-confirm-name'),
              controller: _typed,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: widget.name, helperText: l10n.confirmNameLenient, helperMaxLines: 3),
            ),
          ] else if (_radio || v.containsKey('password'))
            CheckboxListTile(
              key: const Key('apply-understood'),
              contentPadding: EdgeInsets.zero,
              value: _understood,
              onChanged: (x) => setState(() => _understood = x ?? false),
              title: Text(l10n.rsUnderstood),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('apply-confirm'),
          onPressed: _ok ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.rsWrite),
        ),
      ],
    );
  }
}

/// Asks for the node's name; pops what was typed once it matches.
class _NameConfirmDialog extends StatefulWidget {
  const _NameConfirmDialog({required this.name, required this.title, required this.body, required this.ok});
  final String name;
  final String title;
  final String body;
  final String ok;

  @override
  State<_NameConfirmDialog> createState() => _NameConfirmDialogState();
}

class _NameConfirmDialogState extends State<_NameConfirmDialog> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ok = nameTyped(_typed.text, widget.name);
    return AlertDialog(
      title: Text(widget.title),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.body, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 12),
        Text(l10n.rsTypeName(widget.name)),
        TextField(
          key: const Key('confirm-name'),
          controller: _typed,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: widget.name, helperText: l10n.confirmNameLenient, helperMaxLines: 3),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: const Key('confirm-name-ok'),
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: ok ? () => Navigator.pop(context, widget.name.trim()) : null,
          child: Text(widget.ok),
        ),
      ],
    );
  }
}
