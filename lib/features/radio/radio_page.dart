// The server's own radio, or the phone's (baseline section 7, the 1.0 rows): identity,
// position, adverts, radio parameters, network defaults, telemetry policy,
// counters, clock and reboot. Every write says what it does to the radio
// before it runs, and shows per field what the radio took.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/add_contact.dart' show showContactShare, disposeLater;
import 'lpp_view.dart';
import 'op_runner.dart';
import 'own_radio_pages.dart';
import 'position_picker.dart';
import 'radio_params_page.dart';
import 'radio_providers.dart';
import 'repeater_console_page.dart';

class RadioPage extends ConsumerStatefulWidget {
  const RadioPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<RadioPage> createState() => _RadioPageState();
}

class _RadioPageState extends ConsumerState<RadioPage> {
  ClockState? _clock;
  DateTime? _clockAt;
  bool _clockBusy = false;
  bool _statsBusy = false;

  String get _id => widget.serverId;
  /// The phone talks to the radio itself: no server to speak of. For callbacks.
  bool get _direct => ref.read(deviceProvider(_id)) != null;

  Future<MeshBackend> _backend() => ref.read(backendProvider(_id).future);

  void _reload() {
    ref.invalidate(radioDetailsProvider(_id));
    ref.invalidate(ownRadioProvider(_id));
    ref.invalidate(limitsProvider(_id));
  }

  /// Runs a radio write and reports per field what the radio took.
  Future<void> _configure(Future<ConfigureOutcome> Function(MeshBackend b) write) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final b = await _backend();
    messenger.showSnackBar(SnackBar(content: Text(l10n.radioWriting), duration: const Duration(seconds: 30)));
    try {
      final out = await write(b);
      messenger.hideCurrentSnackBar();
      final failed = [
        for (final e in out.fields.entries)
          if (!e.value.applied) '${radioFieldLabel(l10n, e.key)}: ${configureErrorText(l10n, e.value.error)}',
      ];
      messenger.showSnackBar(SnackBar(
        duration: Duration(seconds: failed.isEmpty ? 4 : 10),
        content: Text(failed.isEmpty ? l10n.radioApplied : l10n.radioNotApplied(failed.join('\n'))),
      ));
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    }
    if (mounted) _reload();
  }


  Future<void> _editName(RadioDetails r) async {
    final l10n = AppLocalizations.of(context);
    final ctl = TextEditingController(text: r.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) {
          final bytes = utf8.encode(ctl.text.trim()).length;
          final ok = ctl.text.trim().isNotEmpty && bytes <= RadioLimitsFw.nameMaxBytes;
          return AlertDialog(
            title: Text(l10n.radioName),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(
                controller: ctl,
                autofocus: true,
                onChanged: (_) => set(() {}),
                decoration: InputDecoration(
                  counterText: '$bytes / ${RadioLimitsFw.nameMaxBytes}',
                  errorText: bytes > RadioLimitsFw.nameMaxBytes ? l10n.radioNameTooLong : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.radioNameHint, style: Theme.of(c).textTheme.bodySmall),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
              FilledButton(onPressed: ok ? () => Navigator.pop(c, ctl.text.trim()) : null, child: Text(l10n.save)),
            ],
          );
        },
      ),
    );
    disposeLater(ctl);
    if (name == null || name == r.name || !mounted) return;
    await _configure((b) => b.configureRadio(name: name));
  }

  Future<void> _editPosition(RadioDetails r) async {
    final l10n = AppLocalizations.of(context);
    final picked = await Navigator.of(context).push<PickedPosition>(MaterialPageRoute(
      builder: (_) => PositionPickerPage(
        serverId: _id,
        title: l10n.radioPosition,
        lat: r.lat,
        lon: r.lon,
        canRemove: _direct,
      ),
    ));
    if (picked == null || !mounted) return;
    final share = r.advertLocation != null && r.advertLocation != AdvertLocation.none;
    if (share && validPosition(picked.lat, picked.lon) &&
        !await confirm(context, l10n.radioPosition, l10n.radioPositionShared, l10n.save)) {
      return;
    }
    await _configure((b) => b.configureRadio(lat: picked.lat, lon: picked.lon));
  }

  Future<T?> _choose<T>(String title, List<(T, String)> options, T? current, {String? note}) =>
      showDialog<T>(
        context: context,
        builder: (c) => SimpleDialog(
          title: Text(title),
          children: [
            if (note != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(note, style: Theme.of(c).textTheme.bodySmall),
              ),
            for (final (v, label) in options)
              ListTile(
                leading: Icon(v == current ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                title: Text(label),
                onTap: () => Navigator.pop(c, v),
              ),
          ],
        ),
      );

  Future<void> _editAdvertLocation(RadioDetails r) async {
    final l10n = AppLocalizations.of(context);
    final v = await _choose(
      l10n.radioAdvertLocation,
      [
        for (final a in AdvertLocation.values)
          // A radio itself knows only yes and no.
          if (!_direct || a != AdvertLocation.prefs) (a, advertLocationLabel(l10n, a)),
      ],
      r.advertLocation,
      note: l10n.radioAdvertLocationHint,
    );
    if (v == null || v == r.advertLocation || !mounted) return;
    await _configure((b) => b.configureRadio(advertLocation: v));
  }

  Future<void> _editHashSize(RadioDetails r) async {
    final l10n = AppLocalizations.of(context);
    final v = await _choose(
      l10n.radioHashSize,
      [for (final n in const [1, 2, 3]) (n, l10n.hashSizeBytes(n))],
      r.hashSize,
      note: l10n.radioHashSizeHint,
    );
    if (v == null || v == r.hashSize || !mounted) return;
    await _configure((b) => b.configureRadio(hashSize: v));
  }

  Future<void> _editRegion(List<RegionInfo> regions, String? unlisted) async {
    final l10n = AppLocalizations.of(context);
    // -2: one that is not in the list, so "none" is a change.
    final current = regions.where((r) => r.isDefault).firstOrNull?.id ?? (unlisted == null ? -1 : -2);
    final v = await _choose<int>(
      l10n.radioDefaultScope,
      [(-1, l10n.radioNoScope), for (final r in regions) (r.id, r.name)],
      current,
      note: isRadioNow(ref, _id) ? l10n.radioDefaultScopeHintRadio : l10n.radioDefaultScopeHint,
    );
    if (v == null || v == current || !mounted) return;
    final b = await _backend();
    if (!mounted) return;
    String? warning;
    final ok = await runAction(context, () async => warning = await b.setDefaultRegion(v < 0 ? null : v));
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(warning == null ? l10n.radioApplied : l10n.radioScopeWarning(warning!)),
      ));
    }
    ref.invalidate(regionsProvider(_id));
    if (unlisted != null) ref.invalidate(radioDetailsProvider(_id));
  }

  Future<void> _editTelemetry(RadioDetails r, String field) async {
    final l10n = AppLocalizations.of(context);
    final current = switch (field) {
      'base' => r.telemetryBase,
      'location' => r.telemetryLocation,
      _ => r.telemetryEnvironment,
    };
    final v = await _choose(
      telemetryKindLabel(l10n, field),
      [for (final m in TelemetryMode.values) (m, telemetryModeLabel(l10n, m))],
      current,
      note: l10n.telemetryPolicyHint,
    );
    if (v == null || v == current || !mounted) return;
    await _configure((b) => b.configureRadio(
          telemetryBase: field == 'base' ? v : null,
          telemetryLocation: field == 'location' ? v : null,
          telemetryEnvironment: field == 'environment' ? v : null,
        ));
  }

  Future<void> _editPin(RadioDetails r) async {
    final l10n = AppLocalizations.of(context);
    final ctl = TextEditingController();
    final pin = await showDialog<int>(
      context: context,
      builder: (c) => StatefulBuilder(builder: (c, set) {
        final ok = RegExp(r'^[1-9][0-9]{5}$').hasMatch(ctl.text);
        return AlertDialog(
          title: Text(l10n.pinTitle),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              controller: ctl,
              autofocus: true,
              maxLength: 6,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => set(() {}),
              decoration: InputDecoration(errorText: ctl.text.length == 6 && !ok ? l10n.pinInvalid : null),
            ),
            Text(l10n.pinHint, style: Theme.of(c).textTheme.bodySmall),
          ]),
          actions: [
            if (r.ownPin != false) TextButton(onPressed: () => Navigator.pop(c, 0), child: Text(l10n.pinUseRadios)),
            TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
            FilledButton(onPressed: ok ? () => Navigator.pop(c, int.parse(ctl.text)) : null, child: Text(l10n.save)),
          ],
        );
      }),
    );
    disposeLater(ctl);
    if (pin == null || !mounted) return;
    final b = await _backend();
    if (!mounted) return;
    await runAction(context, () => b.setBluetoothPin(pin == 0 ? null : pin), done: l10n.pinSaved);
    if (mounted) _reload();
  }

  Future<void> _advert(bool flood) async {
    final l10n = AppLocalizations.of(context);
    if (flood && !await confirm(context, l10n.advertFlood, l10n.advertFloodConfirm, l10n.send)) return;
    if (!mounted) return;
    final b = await _backend();
    if (!mounted) return;
    await runAction(context, () => b.sendAdvert(flood: flood), done: l10n.advertSentOwn);
  }

  Future<void> _reboot() async {
    final l10n = AppLocalizations.of(context);
    if (!await confirm(context, l10n.rebootTitle, _direct ? l10n.rebootConfirmRadio : l10n.rebootConfirm, l10n.rebootTitle)) return;
    if (!mounted) return;
    final b = await _backend();
    if (!mounted) return;
    await runAction(context, b.rebootRadio, done: l10n.rebootSent);
  }

  Future<void> _readClock({bool sync = false}) async {
    final l10n = AppLocalizations.of(context);
    final direct = _direct;
    if (sync &&
        !await confirm(
            context, l10n.clockSync, direct ? l10n.clockSyncConfirmRadio : l10n.clockSyncConfirm, l10n.clockSync)) {
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _clockBusy = true);
    try {
      final b = await _backend();
      final c = sync ? await b.syncRadioClock() : await b.radioClock();
      if (!mounted) return;
      setState(() {
        _clock = c;
        _clockAt = DateTime.now();
      });
      if (sync) {
        messenger.showSnackBar(SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(switch (c.outcome) {
            'set' => direct ? l10n.clockOutcomeSetRadio : l10n.clockOutcomeSet,
            'in_sync' => l10n.clockOutcomeInSync,
            'ahead' => direct ? l10n.clockOutcomeAheadRadio : l10n.clockOutcomeAhead,
            _ => l10n.radioApplied,
          }),
        ));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    } finally {
      if (mounted) setState(() => _clockBusy = false);
    }
  }

  Future<void> _refreshStats() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _statsBusy = true);
    final container = ProviderScope.containerOf(context);
    try {
      final b = await _backend();
      await b.radioStats(fresh: true);
      container.invalidate(radioStatsProvider(_id));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    } finally {
      if (mounted) setState(() => _statsBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(radioDetailsProvider(_id));
    final owner = ref.watch(roleProvider(_id)).value == DeviceRole.owner;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.radioTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          _reload();
          ref.invalidate(radioStatsProvider(_id));
          if (!lacksNow(ref, _id, Cap.regions)) ref.invalidate(regionsProvider(_id));
          await ref.read(radioDetailsProvider(_id).future).catchError((_) => null);
        },
        child: details.when(
          // A new session reads them again: the spinner would lose the place in the list.
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            ListTile(
              title: Text(actionErrorText(l10n, e)),
              trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
            ),
          ]),
          data: (r) => r == null
              ? ListView(children: [Padding(padding: const EdgeInsets.all(32), child: Text(isRadioNow(ref, _id) ? l10n.radioUnknownRadio : l10n.radioUnknown))])
              : _body(context, r, owner),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, RadioDetails r, bool owner) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final direct = isRadioNow(ref, _id);
    final caps = capabilitiesNow(ref, _id);
    final regions = caps.lacks(Cap.regions) ? null : ref.watch(regionsProvider(_id));
    final stats = ref.watch(radioStatsProvider(_id)).value;
    final scope = regions?.value?.where((x) => x.isDefault).firstOrNull;
    Widget header(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(t.toUpperCase(), style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
        );
    ListTile row(String title, String value, {VoidCallback? onTap, IconData? icon}) => ListTile(
          dense: true,
          leading: icon == null ? null : Icon(icon),
          title: Text(title, style: theme.textTheme.bodySmall),
          subtitle: Text(value, style: theme.textTheme.bodyLarge),
          trailing: onTap == null ? null : const Icon(Icons.edit_outlined, size: 20),
          onTap: onTap,
        );
    ListTile tool(String key, IconData icon, String title, String hint, Widget Function() page) => ListTile(
          key: Key('radio-$key'),
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(hint),
          trailing: const Icon(Icons.chevron_right),
          enabled: owner && r.connected,
          onTap: () async {
            await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page()));
            if (mounted) _reload();
          },
        );
    final key = r.publicKey ?? '';
    final pos = validPosition(r.lat, r.lon)
        ? '${r.lat!.toStringAsFixed(6)}, ${r.lon!.toStringAsFixed(6)}'
        : l10n.noPosition;
    final edit = owner && r.connected;
    final p = r.params;
    return ListView(children: [
      if (!r.connected)
        MaterialBanner(
          content: Text(direct ? l10n.radioNotConnectedRadio : l10n.radioNotConnected),
          backgroundColor: theme.colorScheme.errorContainer,
          actions: [TextButton(onPressed: _reload, child: Text(l10n.refresh))],
        ),
      header(l10n.radioIdentity),
      row(l10n.radioName, r.name ?? '—', onTap: edit ? () => _editName(r) : null),
      ListTile(
        dense: true,
        title: Text(l10n.publicKey, style: theme.textTheme.bodySmall),
        subtitle: Text(key, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: const Icon(Icons.copy, size: 20), onPressed: () => copyText(context, key)),
          IconButton(
            tooltip: l10n.share,
            icon: const Icon(Icons.qr_code),
            onPressed: key.isEmpty
                ? null
                : () => showContactShare(context, r.name ?? l10n.myContact,
                    ContactLink(uri: ContactInvite.linkFor(key, r.name ?? '', NodeType.chat))),
          ),
        ]),
      ),
      row(l10n.radioModel, [r.model, if (r.firmware != null) 'fw ${r.firmware}'].nonNulls.join(' · ')),
      if (caps.has(Cap.bluetoothPin))
        row(l10n.pinTitle, switch (r.ownPin) { null => '—', true => l10n.pinOwn, false => l10n.pinRadios },
            onTap: edit ? () => _editPin(r) : null),
      header(l10n.radioPositionSection),
      row(l10n.radioPosition, pos, onTap: edit ? () => _editPosition(r) : null),
      if (direct)
        SwitchListTile(
          key: const Key('map-from-phone'),
          title: Row(children: [
            Flexible(child: Text(l10n.mapFromPhone)),
            InfoHint(l10n.mapFromPhoneHint),
          ]),
          value: ref.watch(deviceProvider(_id).select((d) => d?.mapFromPhone ?? true)),
          onChanged: (v) => ref.read(configProvider.notifier).setMapFromPhone(_id, v),
        ),
      row(l10n.radioAdvertLocation, r.advertLocation == null ? '—' : advertLocationLabel(l10n, r.advertLocation!),
          onTap: edit ? () => _editAdvertLocation(r) : null),
      header(l10n.radioAdverts),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.campaign_outlined),
            label: Text(l10n.advertZeroHop),
            onPressed: edit ? () => _advert(false) : null,
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.campaign),
            label: Text(l10n.advertFlood),
            onPressed: edit ? () => _advert(true) : null,
          ),
        ]),
      ),
      header(l10n.radioParams),
      row(l10n.radioParams, p == null ? '—' : p.label),
      row(l10n.radioTxPower, r.txPower == null ? '—' : '${r.txPower} / ${r.maxTxPower ?? '?'} dBm'),
      if (edit)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.warning_amber),
              label: Text(l10n.radioParamsChange),
              onPressed: () async {
                final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
                  builder: (_) => RadioParamsPage(serverId: _id, current: r),
                ));
                if (changed == true && mounted) _reload();
              },
            ),
          ),
        ),
      header(l10n.radioNetwork),
      row(l10n.radioHashSize, r.hashSize == null ? '—' : l10n.hashSizeBytes(r.hashSize!),
          onTap: edit ? () => _editHashSize(r) : null),
      if (regions != null)
        row(l10n.radioDefaultScope, regions.isLoading ? '…' : (scope?.name ?? r.unlistedScope ?? l10n.radioNoScope),
          onTap: (direct ? edit : owner) && regions.hasValue ? () => _editRegion(regions.value!, r.unlistedScope) : null),
      header(l10n.telemetryPolicy),
      for (final f in const ['base', 'location', 'environment'])
        row(
          telemetryKindLabel(l10n, f),
          (switch (f) {
                'base' => r.telemetryBase,
                'location' => r.telemetryLocation,
                _ => r.telemetryEnvironment,
              }) ==
                  null
              ? '—'
              : telemetryModeLabel(
                  l10n,
                  switch (f) {
                    'base' => r.telemetryBase!,
                    'location' => r.telemetryLocation!,
                    _ => r.telemetryEnvironment!,
                  }),
          onTap: edit ? () => _editTelemetry(r, f) : null,
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Text(l10n.telemetryPolicyHint, style: theme.textTheme.bodySmall),
      ),
      header(l10n.ownTelemetry),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: OpRunner<List<LppValue>>(
          actionLabel: l10n.telemetryRead,
          icon: Icons.sensors,
          enabled: owner && r.connected,
          start: () async {
            final b = await _backend();
            final f = b.ownTelemetry();
            return MeshOp(id: '', result: f, cancellable: false, cancel: () async {});
          },
          resultBuilder: (_, v) => LppView(values: v),
        ),
      ),
      InfoSection(
        title: l10n.radioStatus,
        trailing: _statsBusy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : IconButton(
                tooltip: l10n.refresh,
                icon: const Icon(Icons.refresh),
                onPressed: owner && r.connected ? _refreshStats : null,
              ),
        rows: _statsRows(l10n, r, stats),
      ),
      InfoSection(
        title: l10n.clockTitle,
        trailing: _clockBusy
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : (direct ? InfoHint(l10n.clockAutoHint) : null),
        rows: _clockRows(l10n, direct),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(spacing: 8, children: [
          OutlinedButton(onPressed: owner && r.connected && !_clockBusy ? _readClock : null, child: Text(l10n.clockRead)),
          OutlinedButton(
            onPressed: edit && !_clockBusy ? () => _readClock(sync: true) : null,
            child: Text(l10n.clockSync),
          ),
        ]),
      ),
      if (caps.has(Cap.radioConsole) && r.hasConsole || caps.has(Cap.radioIdentity)) header(l10n.radioAdvanced),
      if (caps.has(Cap.radioConsole) && r.hasConsole) ...[
        tool('console', Icons.terminal, l10n.consoleTitle, l10n.ownConsoleHint,
            () => RepeaterConsolePage.own(serverId: _id, name: r.name ?? '')),
        tool('wifi', Icons.wifi, l10n.wifiTitle, l10n.wifiHint, () => RadioWifiPage(deviceId: _id)),
      ],
      if (caps.has(Cap.radioIdentity)) ...[
        tool('identity', Icons.key, l10n.identityTitle, l10n.identityHint, () => IdentityPage(deviceId: _id)),
        ListTile(
          key: const Key('radio-reset'),
          leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
          title: Text(l10n.resetTitle),
          subtitle: Text(l10n.resetHint),
          enabled: edit && (r.name ?? '').trim().isNotEmpty,
          onTap: () => factoryResetRadio(context, ref, _id, r.name!.trim()),
        ),
      ],
      header(l10n.rebootTitle),
      ListTile(
        title: Text(l10n.rebootHint),
        trailing: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
          icon: const Icon(Icons.restart_alt),
          label: Text(l10n.rebootTitle),
          onPressed: edit ? _reboot : null,
        ),
      ),
      const SizedBox(height: 32),
    ]);
  }

  List<(String, String)> _statsRows(AppLocalizations l10n, RadioDetails r, RadioStatsInfo? s) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final air = s?.airtimePercent;
    String split(num? flood, num? direct) => '(flood ${numText(flood)} · direct ${numText(direct)})';
    return [
      if (s?.readAt != null)
        (l10n.statsReadAt, DateFormat.yMd(locale).add_Hms().format(DateTime.fromMillisecondsSinceEpoch(s!.readAt! * 1000))),
      (l10n.statsBattery, voltsText(s?.batteryMv)),
      (l10n.statsStorage, s?.storageUsedKb == null ? '—' : '${numText(s!.storageUsedKb)} / ${numText(s.storageTotalKb)} kB'),
      (l10n.statsUptime, durationText(s?.uptimeSecs)),
      (l10n.statsContacts, r.contactsUsed == null ? '—' : '${r.contactsUsed} / ${r.contactsMax ?? '?'}'),
      (l10n.statsChannels, r.channelsUsed == null ? '—' : '${r.channelsUsed} / ${r.channelsMax ?? '?'}'),
      (l10n.statsRssi, numText(s?.lastRssi, unit: 'dBm')),
      (l10n.statsSnr, numText(s?.lastSnr, unit: 'dB', decimals: 2)),
      (l10n.statsNoise, numText(s?.noiseFloor, unit: 'dBm')),
      (l10n.statsAirtime, air == null ? '—' : '${durationText(s?.txAirSecs)} TX · ${durationText(s?.rxAirSecs)} RX · ${air.toStringAsFixed(2)} %'),
      (l10n.statsSent, '${numText(s?.sent)} ${split(s?.floodTx, s?.directTx)}'),
      (l10n.statsReceived, '${numText(s?.recv)} ${split(s?.floodRx, s?.directRx)}'),
      if (s?.recvErrors != null) (l10n.statsRxErrors, numText(s!.recvErrors)),
      (l10n.statsQueue, numText(s?.queueLen)),
      (l10n.statsErrors, numText(s?.errors)),
    ];
  }

  List<(String, String)> _clockRows(AppLocalizations l10n, bool direct) {
    final c = _clock;
    if (c == null) return [(l10n.clockRadio, l10n.clockNotRead)];
    final locale = Localizations.localeOf(context).toLanguageTag();
    String t(int? ts) => ts == null
        ? '—'
        : DateFormat.yMd(locale).add_Hms().format(DateTime.fromMillisecondsSinceEpoch(ts * 1000));
    final off = c.offset;
    return [
      (l10n.clockRadio, t(c.radioTime)),
      (direct ? l10n.clockPhone : l10n.clockServer, t(c.serverTime)),
      (
        l10n.clockOffset,
        off == null
            ? '—'
            : off.abs() <= 2
                ? l10n.clockInSync
                : off > 0
                    ? l10n.clockAheadBy(durationShort(off))
                    : l10n.clockBehindBy(durationShort(-off))
      ),
      if (_clockAt != null) (l10n.clockReadAt, DateFormat.Hms().format(_clockAt!)),
    ];
  }
}

/// 75 -> "1 min 15 s", 3700 -> "1 h 1 min".
String durationShort(int secs) {
  if (secs < 60) return '$secs s';
  if (secs < 3600) return '${secs ~/ 60} min ${secs % 60} s';
  if (secs < 86400) return '${secs ~/ 3600} h ${(secs % 3600) ~/ 60} min';
  return '${secs ~/ 86400} d ${(secs % 86400) ~/ 3600} h';
}

String advertLocationLabel(AppLocalizations l10n, AdvertLocation a) => switch (a) {
      AdvertLocation.none => l10n.advertLocNone,
      AdvertLocation.share => l10n.advertLocShare,
      AdvertLocation.prefs => l10n.advertLocPrefs,
    };

String telemetryModeLabel(AppLocalizations l10n, TelemetryMode m) => switch (m) {
      TelemetryMode.nobody => l10n.telemetryNobody,
      TelemetryMode.contacts => l10n.telemetryContacts,
      TelemetryMode.everyone => l10n.telemetryEveryone,
    };

String telemetryKindLabel(AppLocalizations l10n, String field) => switch (field) {
      'base' => l10n.telemetryBase,
      'location' => l10n.telemetryLocation,
      _ => l10n.telemetryEnvironment,
    };

String radioFieldLabel(AppLocalizations l10n, String field) => switch (field) {
      'name' => l10n.radioName,
      'lat' || 'lon' => l10n.radioPosition,
      'advert_location' => l10n.radioAdvertLocation,
      'tx_power' => l10n.radioTxPower,
      'radio' => l10n.radioParams,
      'hash_size' => l10n.radioHashSize,
      'telemetry' => l10n.telemetryPolicy,
      _ => field,
    };

String configureErrorText(AppLocalizations l10n, String? code) => switch (code) {
      'radio_rejected' => l10n.cfgRejected,
      'radio_timeout' => l10n.cfgTimeout,
      'not_stored' => l10n.cfgNotStored,
      'not_connected' => l10n.errNotConnected,
      'radio_offline' => l10n.errRadioOffline,
      'radio_changed' => l10n.errRadioChanged,
      _ => l10n.actionFailed(code ?? '?'),
    };
