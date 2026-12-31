// The filters of a contact cleanup (T30), shared by the cleanup screen and
// the nightly job's settings.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';

/// What the fields say; [bad]: a number out of range.
class CleanupInput {
  const CleanupInput(this.scope, this.filters, {this.bad = false});
  final CleanupScope scope;
  final CleanupFilters filters;
  final bool bad;
}

String cleanupKmText(double km) => km == km.roundToDouble() || km >= 10 ? '${km.round()}' : km.toStringAsFixed(1);


class CleanupHeader extends StatelessWidget {
  const CleanupHeader(this.text, {super.key, this.info});
  final String text;
  final String? info;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Row(children: [
          Text(text.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
          if (info != null) InfoHint(info!),
        ]),
      );
}

class CleanupFilterFields extends StatefulWidget {
  const CleanupFilterFields({super.key, required this.initial, required this.onChanged, this.radio = false, this.nightly = false});

  /// Read once.
  final CleanupInput initial;
  final ValueChanged<CleanupInput> onChanged;

  /// A radio of the phone's own: the memory is the phone's.
  final bool radio;

  /// The server's job, which only deletes.
  final bool nightly;

  @override
  State<CleanupFilterFields> createState() => _CleanupFilterFieldsState();
}

class _CleanupFilterFieldsState extends State<CleanupFilterFields> {
  final _name = TextEditingController();
  final _notName = TextEditingController();
  final _days = TextEditingController();
  final _km = TextEditingController();
  late CleanupScope _scope;
  late Set<NodeType> _types;
  late bool _noPosition, _oneDay, _sameName;

  @override
  void initState() {
    super.initState();
    final f = widget.initial.filters;
    _scope = widget.initial.scope;
    _name.text = f.nameContains;
    _notName.text = f.nameExcludes;
    _days.text = f.notHeardDays?.toString() ?? '';
    _km.text = f.fartherThanKm == null ? '' : cleanupKmText(f.fartherThanKm!);
    _types = {...f.types};
    _noPosition = f.noPosition;
    _oneDay = f.heardOneDay;
    _sameName = f.sameName;
    for (final c in [_name, _notName, _days, _km]) {
      c.addListener(() => _set(() {}));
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

  void _set(VoidCallback change) {
    setState(change);
    widget.onChanged(CleanupInput(_scope, _filters, bad: _daysBad || _kmBad));
  }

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CleanupHeader(l10n.cleanupWhere,
          info: widget.nightly
              ? l10n.cleanupWhereInfo
              : widget.radio
                  ? l10n.cleanupWhereRadio
                  : l10n.cleanupWhereManual),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SegmentedButton<CleanupScope>(
          key: const Key('cleanup-scope'),
          segments: [
            ButtonSegment(value: CleanupScope.device, label: Text(l10n.cleanupScopeRadio)),
            ButtonSegment(value: CleanupScope.cache, label: Text(widget.radio ? l10n.cleanupScopePhone : l10n.cleanupScopeCache)),
            ButtonSegment(value: CleanupScope.all, label: Text(l10n.cleanupScopeBoth)),
          ],
          selected: {_scope},
          onSelectionChanged: (v) => _set(() => _scope = v.first),
        ),
      ),
      CleanupHeader(l10n.cleanupFilters, info: widget.radio ? l10n.cleanupFiltersInfoRadio : l10n.cleanupFiltersInfo),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in const [NodeType.chat, NodeType.repeater, NodeType.room, NodeType.sensor])
            FilterChip(
              label: Text(nodeTypeLabel(l10n, t)),
              selected: _types.contains(t),
              onSelected: (on) => _set(() => on ? _types.add(t) : _types.remove(t)),
            ),
        ]),
      ),
      _number(const Key('cleanup-days'), l10n.cleanupNotHeard,
          widget.radio ? l10n.cleanupNotHeardInfoRadio : l10n.cleanupNotHeardInfo, _days,
          _daysBad ? l10n.valueRange(1, CleanupFilters.maxDays) : null),
      _number(const Key('cleanup-km'), l10n.cleanupFarther, l10n.cleanupFartherInfo, _km,
          _kmBad ? l10n.valueRange(1, CleanupFilters.maxKm) : null,
          enabled: !_noPosition),
      SwitchListTile(
        key: const Key('cleanup-no-position'),
        title: Text(l10n.cleanupNoPosition),
        value: _noPosition,
        // Nothing is both far away and without a position.
        onChanged: _km.text.trim().isEmpty ? (v) => _set(() => _noPosition = v) : null,
      ),
      SwitchListTile(
        key: const Key('cleanup-one-day'),
        title: Row(children: [Flexible(child: Text(l10n.cleanupOneDay)), InfoHint(l10n.cleanupOneDayInfo)]),
        value: _oneDay,
        onChanged: (v) => _set(() => _oneDay = v),
      ),
      SwitchListTile(
        key: const Key('cleanup-same-name'),
        title: Row(children: [Flexible(child: Text(l10n.cleanupSameName)), InfoHint(l10n.cleanupSameNameInfo)]),
        value: _sameName,
        onChanged: (v) => _set(() => _sameName = v),
      ),
      const SizedBox(height: 8),
      _text(const Key('cleanup-name'), l10n.cleanupNameContains, _name),
      _text(const Key('cleanup-not-name'), l10n.cleanupNameExcludes, _notName),
    ]);
  }
}
