// LoRa parameters and TX power of the own radio. Wrong values take the
// radio off the mesh, so the change is spelled out and confirmed first.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import 'radio_page.dart' show configureErrorText, radioFieldLabel;

class RadioParamsPage extends ConsumerStatefulWidget {
  const RadioParamsPage({super.key, required this.serverId, required this.current});
  final String serverId;
  final RadioDetails current;

  @override
  ConsumerState<RadioParamsPage> createState() => _RadioParamsPageState();
}

/// The form's values checked against the firmware limits; null fields are invalid.
class RadioParamsInput {
  const RadioParamsInput({this.params, this.txPower, this.errors = const {}});
  final RadioParams? params;
  final int? txPower;
  final Map<String, String> errors;

  static RadioParamsInput check(AppLocalizations l10n,
      {required String freq, required double bw, required int sf, required int cr, required String tx, int? maxTx}) {
    final errors = <String, String>{};
    final f = double.tryParse(freq.trim().replaceAll(',', '.'));
    if (f == null || !f.isFinite || f < RadioLimitsFw.freqMin || f > RadioLimitsFw.freqMax) {
      errors['freq'] = l10n.paramsFreqInvalid(RadioLimitsFw.freqMin.toInt(), RadioLimitsFw.freqMax.toInt());
    }
    // Empty: not changed (a radio that never said its power).
    final t = tx.trim().isEmpty ? null : int.tryParse(tx.trim());
    final hi = maxTx ?? 30;
    if (tx.trim().isNotEmpty && (t == null || t < RadioLimitsFw.txMin || t > hi)) {
      errors['tx'] = l10n.paramsTxInvalid(RadioLimitsFw.txMin, hi);
    }
    return RadioParamsInput(
      params: errors.containsKey('freq') ? null : RadioParams(freq: f!, bw: bw, sf: sf, cr: cr),
      txPower: errors.containsKey('tx') ? null : t,
      errors: errors,
    );
  }
}

class _RadioParamsPageState extends ConsumerState<RadioParamsPage> {
  late final RadioParams? _was = widget.current.params;
  late final _freq = TextEditingController(text: _was == null ? '' : trimNum(_was.freq, 3));
  late double _bw = _nearestBw(_was?.bw ?? 62.5);
  late int _sf = (_was?.sf ?? 8).clamp(RadioLimitsFw.sfMin, RadioLimitsFw.sfMax);
  late int _cr = (_was?.cr ?? 8).clamp(RadioLimitsFw.crMin, RadioLimitsFw.crMax);
  late final _tx = TextEditingController(text: widget.current.txPower?.toString() ?? '');
  RadioPreset? _preset;
  bool _busy = false;

  /// The user changed a LoRa field: only then are they sent (a value the
  /// lists do not have is never "fixed" behind the user's back).
  bool _paramsTouched = false;

  static double _nearestBw(double v) =>
      radioBandwidths.reduce((a, b) => (a - v).abs() <= (b - v).abs() ? a : b);

  @override
  void dispose() {
    _freq.dispose();
    _tx.dispose();
    super.dispose();
  }

  RadioParamsInput _input(AppLocalizations l10n) => RadioParamsInput.check(l10n,
      freq: _freq.text, bw: _bw, sf: _sf, cr: _cr, tx: _tx.text, maxTx: widget.current.maxTxPower);

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context);
    final input = _input(l10n);
    if (input.errors.isNotEmpty) {
      setState(() {});
      return;
    }
    final newParams = input.params!;
    final paramsChanged = _paramsTouched && newParams != _was;
    final txChanged = input.txPower != null && input.txPower != widget.current.txPower;
    if (!paramsChanged && !txChanged) {
      Navigator.pop(context, false);
      return;
    }
    final lines = [
      if (paramsChanged) '${_was?.label ?? '—'}\n→ ${newParams.label}',
      if (txChanged) '${l10n.radioTxPower}: ${widget.current.txPower ?? '—'} → ${input.txPower} dBm',
    ];
    final body = [
      lines.join('\n\n'),
      if (paramsChanged) l10n.paramsWarning,
      if (txChanged) l10n.paramsTxWarning,
      l10n.paramsNoReboot,
    ].join('\n\n');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: Icon(Icons.warning_amber, color: Theme.of(c).colorScheme.error),
        title: Text(l10n.paramsConfirmTitle),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.paramsApply),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final out = await b.configureRadio(
        params: paramsChanged ? newParams : null,
        txPower: txChanged ? input.txPower : null,
      );
      final failed = [
        for (final e in out.fields.entries)
          if (!e.value.applied) '${radioFieldLabel(l10n, e.key)}: ${configureErrorText(l10n, e.value.error)}',
      ];
      if (failed.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.radioApplied)));
        if (mounted) Navigator.pop(context, true);
      } else {
        final repeatHint = out.fields['radio']?.error == 'radio_rejected' ? '\n${ref.read(deviceProvider(widget.serverId)) != null ? l10n.paramsRepeatHintRadio : l10n.paramsRepeatHint}' : '';
        messenger.showSnackBar(SnackBar(
          duration: const Duration(seconds: 12),
          content: Text('${l10n.radioNotApplied(failed.join('\n'))}$repeatHint'),
        ));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final input = _input(l10n);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.radioParams)),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        Card(
          color: theme.colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.warning_amber, color: theme.colorScheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l10n.paramsWarning, style: TextStyle(color: theme.colorScheme.onErrorContainer)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        if (_was != null) Text(l10n.paramsCurrent(_was.label), style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        DropdownButtonFormField<RadioPreset>(
          initialValue: _preset,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.paramsPreset),
          items: [
            for (final p in radioPresets)
              DropdownMenuItem(value: p, child: Text('${p.label} — ${p.params.label}', overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (p) {
            if (p == null) return;
            setState(() {
              _preset = p;
              _paramsTouched = true;
              _freq.text = trimNum(p.params.freq, 3);
              _bw = p.params.bw;
              _sf = p.params.sf;
              _cr = p.params.cr;
            });
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _freq,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.paramsFreq, suffixText: 'MHz', errorText: input.errors['freq']),
          onChanged: (_) => setState(() {
            _preset = null;
            _paramsTouched = true;
          }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<double>(
          initialValue: _bw,
          decoration: InputDecoration(labelText: l10n.paramsBw),
          items: [for (final b in radioBandwidths) DropdownMenuItem(value: b, child: Text('${trimNum(b, 2)} kHz'))],
          onChanged: (v) => setState(() {
            _bw = v ?? _bw;
            _preset = null;
            _paramsTouched = true;
          }),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              initialValue: _sf,
              decoration: InputDecoration(labelText: l10n.paramsSf),
              items: [
                for (var i = RadioLimitsFw.sfMin; i <= RadioLimitsFw.sfMax; i++)
                  DropdownMenuItem(value: i, child: Text('SF$i')),
              ],
              onChanged: (v) => setState(() {
                _sf = v ?? _sf;
                _preset = null;
            _paramsTouched = true;
              }),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<int>(
              initialValue: _cr,
              decoration: InputDecoration(labelText: l10n.paramsCr),
              items: [
                for (var i = RadioLimitsFw.crMin; i <= RadioLimitsFw.crMax; i++)
                  DropdownMenuItem(value: i, child: Text('4/$i')),
              ],
              onChanged: (v) => setState(() {
                _cr = v ?? _cr;
                _preset = null;
            _paramsTouched = true;
              }),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: _tx,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          decoration: InputDecoration(
            labelText: l10n.radioTxPower,
            suffixText: 'dBm',
            helperText: l10n.paramsTxRange(RadioLimitsFw.txMin, widget.current.maxTxPower ?? 30),
            errorText: input.errors['tx'],
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
          icon: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.warning_amber),
          label: Text(l10n.paramsApply),
          onPressed: _busy || input.errors.isNotEmpty ? null : _apply,
        ),
      ]),
    );
  }
}
