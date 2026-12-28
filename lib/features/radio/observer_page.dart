// The MQTT observer of a server (API revision 10, feature observer; owner) or
// of a radio of the phone's own (lib/features/direct/observer): it publishes
// every packet the radio hears to MQTT brokers. Settings,
// state and brokers come in one read (GET /observer), read again every few
// seconds while the page is in front: the brokers reconnect in the
// background after a change, and the UI isolate's socket is in notify mode
// while the notification service runs (no observer_status frames).
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../direct/settings_library.dart' show LibraryKind;
import '../direct/ui/library_page.dart' show LibrarySourceNote;
import 'analyzers_page.dart' show settingsErrorText, settingsReasonText;

/// Empty or exactly three letters (the server lowercases it).
bool iataValid(String v) => RegExp(r'^([A-Za-z]{3})?$').hasMatch(v.trim());

/// The words for what a radio of the phone's own reports; a server sends text.
String observerReasonText(AppLocalizations l10n, String reason) => switch (reason) {
      'radio_away' => l10n.observerRadioAway,
      'no_brokers' => l10n.observerNoBrokers,
      'no_wifi' => l10n.observerNoWifi,
      'needs_iata' => l10n.observerNeedsIata,
      'cannot_sign' => l10n.observerCannotSign,
      'sign_failed' => l10n.observerSignFailed,
      'login_refused' => l10n.observerRefused,
      'unreachable' => l10n.observerUnreachable,
      'connection_lost' => l10n.observerLost,
      'needs_password' => l10n.observerNeedsPassword,
      'unknown_preset' => l10n.observerUnknownPreset,
      _ => reason,
    };

class ObserverPage extends ConsumerStatefulWidget {
  const ObserverPage({super.key, required this.serverId, this.pollEvery = const Duration(seconds: 5)});
  final String serverId;
  final Duration pollEvery;

  @override
  ConsumerState<ObserverPage> createState() => _ObserverPageState();
}

class _ObserverPageState extends ConsumerState<ObserverPage> {
  ObserverState? _state;
  Object? _error;
  bool _busy = false;
  Timer? _poll;
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    _load();
    _poll = Timer.periodic(widget.pollEvery, (_) {
      // Only while this page is in front and the app is on screen.
      final front = ModalRoute.of(context)?.isCurrent ?? true;
      final resumed = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      if (front && resumed) _load();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _settle?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final s = await b.observer();
      if (mounted) {
        setState(() {
          _state = s;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// After a write: now, and once more when the reconnect has settled.
  void _reloadSoon() {
    _load();
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 1500), _load);
  }

  Future<void> _write(Future<void> Function(MeshBackend b) f) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      await f(b);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(settingsErrorText(l10n, e))));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _reloadSoon();
      }
    }
  }

  Future<void> _editIata(ObserverConfig c) async {
    final l10n = AppLocalizations.of(context);
    final v = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: l10n.observerIata,
        initial: c.iata.toUpperCase(),
        hint: l10n.observerIataHint,
        helper: l10n.observerIataHelp,
        maxLength: 3,
        capitalization: TextCapitalization.characters,
        formatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z]'))],
        validate: (s) => iataValid(s) ? null : l10n.observerIataInvalid,
      ),
    );
    if (v == null || v.trim().toLowerCase() == c.iata) return;
    await _write((b) => b.updateObserver(iata: v.trim().toLowerCase()));
  }

  Future<void> _editAdvert(int now) async {
    final l10n = AppLocalizations.of(context);
    final v = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: l10n.observerAdvert,
        initial: '$now',
        helper: l10n.observerAdvertHelp,
        suffix: 'h',
        keyboard: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly],
        validate: (s) {
          final n = int.tryParse(s.trim());
          return n == null || n < 0 || n > 8760 ? l10n.observerAdvertInvalid : null;
        },
      ),
    );
    final n = v == null ? null : int.tryParse(v.trim());
    if (n == null || n == now) return;
    await _write((b) => b.updateObserver(advertIntervalHours: n));
  }

  Future<void> _editBroker(ObserverState s, ObserverBrokerInfo? broker) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => ObserverBrokerPage(serverId: widget.serverId, state: s, broker: broker),
    ));
    if (changed == true) _reloadSoon();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = _state;
    final radio = isRadioNow(ref, widget.serverId);
    final source = radio ? (ref.watch(librarySourcesProvider).value ?? const {})[LibraryKind.brokers] : null;
    // The list changed on the way (a refresh, or made the user's own).
    if (radio) ref.listen(librarySourcesProvider, (_, _) => _load());
    final advert = s?.config.advertIntervalHours;
    Widget header(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
          child: Text(t.toUpperCase(), style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.observerTitle),
        bottom: _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(2), child: LinearProgressIndicator(minHeight: 2))
            : null,
      ),
      floatingActionButton: s == null || s.brokersFromServer
          ? null
          : FloatingActionButton(
              tooltip: l10n.observerBrokerAdd,
              onPressed: () => _editBroker(s, null),
              child: const Icon(Icons.add),
            ),
      body: s == null
          ? (_error == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(children: [
                  ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(actionErrorText(l10n, _error!)),
                    trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
                  ),
                ]))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: listPadding(context, const EdgeInsets.only(bottom: 88)), children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(radio ? l10n.observerIntroRadio : l10n.observerIntro, style: theme.textTheme.bodySmall),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.cloud_upload_outlined),
                  title: radio
                      ? Row(children: [
                          Flexible(child: Text(l10n.observerEnable)),
                          InfoHint(l10n.observerInfoRadio),
                        ])
                      : Text(l10n.observerEnable),
                  subtitle: Text(_statusText(l10n, s.status)),
                  value: s.config.enabled,
                  onChanged: _busy ? null : (v) => _write((b) => b.updateObserver(enabled: v)),
                ),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(l10n.observerIata),
                  subtitle: Text(s.config.iata.isEmpty ? l10n.observerIataNone : s.config.iata.toUpperCase()),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: _busy ? null : () => _editIata(s.config),
                ),
                if (advert != null)
                  ListTile(
                    leading: const Icon(Icons.campaign_outlined),
                    title: Text(l10n.observerAdvert),
                    subtitle: Text(advert == 0 ? l10n.observerAdvertOff : l10n.observerAdvertEvery(advert)),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: _busy ? null : () => _editAdvert(advert),
                  ),
                if (s.config.wifiOnly case final wifiOnly?)
                  SwitchListTile(
                    secondary: const Icon(Icons.wifi),
                    title: Text(l10n.observerWifiOnly),
                    subtitle: Text(l10n.observerWifiOnlyHint),
                    value: wifiOnly,
                    onChanged: _busy ? null : (v) => _write((b) => b.updateObserver(wifiOnly: v)),
                  ),
                if (_error != null)
                  ListTile(
                    dense: true,
                    leading: Icon(Icons.sync_problem, color: theme.colorScheme.error),
                    title: Text(actionErrorText(l10n, _error!)),
                  ),
                header(l10n.observerBrokers),
                if (source != null)
                  LibrarySourceNote(deviceId: widget.serverId, kind: LibraryKind.brokers, source: source),
                if (s.brokers.isEmpty)
                  Padding(padding: const EdgeInsets.all(16), child: Text(l10n.observerBrokersEmpty, textAlign: TextAlign.center)),
                for (final b in s.brokers) _brokerTile(l10n, theme, s, b),
              ]),
            ),
    );
  }

  Widget _brokerTile(AppLocalizations l10n, ThemeData theme, ObserverState s, ObserverBrokerInfo b) {
    final (icon, color, state) = brokerState(l10n, theme, b,
        observerOn: s.config.enabled, waiting: isRadioNow(ref, widget.serverId) && s.status.reason != null);
    final tags = [
      if (b.useTls) 'TLS',
      if (b.tokenAuth) l10n.observerTokenTag,
    ];
    final user = !b.tokenAuth && b.username.isNotEmpty ? '${b.username}@' : '';
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        b.name,
        style: b.isDisabled ? TextStyle(color: theme.disabledColor, decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: Text(
        [
          [user + b.address, ...tags].join(' · '),
          state,
          if (!b.isDisabled && !b.connected && b.lastError != null) observerReasonText(l10n, b.lastError!),
        ].join('\n'),
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: true,
      trailing: Switch(
        value: !b.isDisabled,
        onChanged: _busy
            ? null
            : (on) => _write((be) => be.saveObserverBroker(ObserverBrokerWrite(isDisabled: !on), id: b.id)),
      ),
      onTap: () => _editBroker(s, b),
    );
  }
}

String _statusText(AppLocalizations l10n, ObserverRunState st) {
  if (!st.enabled) return l10n.observerOff;
  final state = st.running
      ? l10n.observerRunning
      : (st.reason == null ? l10n.observerWaiting : '${l10n.observerWaiting}: ${observerReasonText(l10n, st.reason!)}');
  return '$state\n${l10n.observerCounters(st.packetsSeen, st.packetsPublished)}';
}

/// Icon, colour and words for a broker's state.
(IconData, Color?, String) brokerState(AppLocalizations l10n, ThemeData theme, ObserverBrokerInfo b,
    {required bool observerOn, bool waiting = false}) {
  if (b.isDisabled) return (Icons.cloud_off_outlined, theme.disabledColor, l10n.observerBrokerOff);
  if (b.connected) return (Icons.cloud_done_outlined, Colors.green.shade700, l10n.observerBrokerConnected);
  if (b.lastError != null) return (Icons.error_outline, theme.colorScheme.error, l10n.observerBrokerError);
  return (Icons.cloud_outlined, null, !observerOn ? l10n.observerBrokerIdle : waiting ? l10n.observerWaiting : l10n.observerBrokerOffline);
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.validate,
    this.hint,
    this.helper,
    this.suffix,
    this.maxLength,
    this.keyboard,
    this.formatters,
    this.capitalization = TextCapitalization.none,
  });
  final String title;
  final String initial;
  final String? Function(String) validate;
  final String? hint;
  final String? helper;
  final String? suffix;
  final int? maxLength;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;
  final TextCapitalization capitalization;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _c = TextEditingController(text: widget.initial);
  String? _err;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok() {
    final e = widget.validate(_c.text);
    if (e != null) {
      setState(() => _err = e);
      return;
    }
    Navigator.pop(context, _c.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        maxLength: widget.maxLength,
        keyboardType: widget.keyboard,
        inputFormatters: widget.formatters,
        textCapitalization: widget.capitalization,
        decoration: InputDecoration(
          hintText: widget.hint,
          helperText: widget.helper,
          helperMaxLines: 4,
          suffixText: widget.suffix,
          errorText: _err,
          errorMaxLines: 2,
        ),
        onSubmitted: (_) => _ok(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _ok, child: Text(l10n.save)),
      ],
    );
  }
}

/// Adds or changes a broker (owner). Pops true when something changed.
class ObserverBrokerPage extends ConsumerStatefulWidget {
  const ObserverBrokerPage({super.key, required this.serverId, required this.state, this.broker});
  final String serverId;
  final ObserverState state;
  final ObserverBrokerInfo? broker;

  @override
  ConsumerState<ObserverBrokerPage> createState() => _ObserverBrokerPageState();
}

class _ObserverBrokerPageState extends ConsumerState<ObserverBrokerPage> {
  late final ObserverBrokerInfo? _was = widget.broker;

  /// '': typed in (custom). A new broker starts from the first preset.
  late String _preset = _was == null ? (widget.state.presets.firstOrNull?.id ?? '') : (_was.preset ?? '');
  late final _name = TextEditingController(text: _was?.name ?? (_was == null ? widget.state.presets.firstOrNull?.label : null) ?? '');
  late final _host = TextEditingController(text: _was?.preset == null ? (_was?.host ?? '') : '');
  late final _port = TextEditingController(text: '${_was?.preset == null ? (_was?.port ?? 1883) : 1883}');
  late final _user = TextEditingController(text: _was?.preset == null ? (_was?.username ?? '') : '');

  /// Never prefilled: the server does not send it.
  final _password = TextEditingController();
  late bool _tls = _was?.preset == null ? (_was?.useTls ?? false) : false;
  late bool _tlsVerify = _was?.preset == null ? (_was?.tlsVerify ?? true) : true;
  late bool _enabled = !(_was?.isDisabled ?? false);
  bool _clearPassword = false;
  bool _showPassword = false;
  bool _busy = false;
  bool _tried = false;
  final _serverErrors = <String, String>{};

  /// Only the switch and the password are the user's.
  late final bool _readOnly = widget.state.brokersFromServer;

  ObserverPresetInfo? get _presetInfo => widget.state.presets.where((p) => p.id == _preset).firstOrNull;

  @override
  void dispose() {
    _name.dispose();
    _host.dispose();
    _port.dispose();
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Map<String, String> _errors(AppLocalizations l10n) {
    final e = <String, String>{..._serverErrors};
    if (!_tried) return e;
    // A preset's name may stay empty (the server takes its label).
    if (_preset.isEmpty && _name.text.trim().isEmpty) e.putIfAbsent('name', () => l10n.fieldRequired);
    if (_preset.isEmpty) {
      if (_host.text.trim().isEmpty) e.putIfAbsent('host', () => l10n.fieldRequired);
      final p = int.tryParse(_port.text.trim());
      if (p == null || p < 1 || p > 65535) e.putIfAbsent('port', () => l10n.observerPortInvalid);
    }
    return e;
  }

  ObserverBrokerWrite _body() {
    if (_readOnly) {
      return ObserverBrokerWrite(
        password: _clearPassword ? '' : (_password.text.isEmpty ? null : _password.text),
        isDisabled: !_enabled,
        seen: _was,
      );
    }
    final name = _name.text.trim();
    if (_preset.isNotEmpty) {
      // Unchanged: not sent (the server may have dropped a preset it no longer lists).
      return ObserverBrokerWrite(
        preset: _was?.preset == _preset ? null : _preset,
        name: name.isEmpty ? null : name,
        isDisabled: !_enabled,
      );
    }
    final typed = _password.text;
    return ObserverBrokerWrite(
      // A preset broker turned into a typed-in one.
      preset: _was?.preset != null ? '' : null,
      name: name,
      host: _host.text.trim(),
      port: int.parse(_port.text.trim()),
      username: _user.text.trim(),
      password: _clearPassword ? '' : (typed.isEmpty ? null : typed),
      useTls: _tls,
      tlsVerify: _tlsVerify,
      isDisabled: !_enabled,
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _tried = true;
      _serverErrors.clear();
    });
    if (_errors(l10n).isNotEmpty) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      await b.saveObserverBroker(_body(), id: _was?.id);
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      final field = e is ActionFailed ? e.field : null;
      final text = e is ActionFailed ? settingsReasonText(l10n, e.reason) : null;
      if (field != null && text != null && const {'name', 'host', 'port', 'preset'}.contains(field)) {
        setState(() => _serverErrors[field] = text);
      } else {
        messenger.showSnackBar(SnackBar(content: Text(settingsErrorText(l10n, e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final was = _was!;
    final radio = ref.read(deviceProvider(widget.serverId)) != null;
    final body = radio ? l10n.observerBrokerDeleteRadio : l10n.observerBrokerDeleteBody;
    if (!await confirm(context, l10n.observerBrokerDeleteTitle(was.name), body, l10n.delete)) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    final b = await ref.read(backendProvider(widget.serverId).future);
    if (!mounted) return;
    final ok = await runAction(context, () => b.deleteObserverBroker(was.id), done: l10n.observerBrokerDeleted(was.name));
    if (mounted) setState(() => _busy = false);
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final errors = _errors(l10n);
    final preset = _presetInfo;
    final was = _was;
    final editing = was != null;
    final iata = widget.state.config.iata;
    final originId = widget.state.status.originId;
    final radio = isRadioNow(ref, widget.serverId);
    final locked = _busy || _readOnly;
    void edited(String field) => setState(() => _serverErrors.remove(field));
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? l10n.observerBrokerEdit : l10n.observerBrokerAdd),
        actions: [
          if (editing && !_readOnly)
            IconButton(tooltip: l10n.delete, icon: const Icon(Icons.delete_outline), onPressed: _busy ? null : _delete),
        ],
      ),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        if (was != null && !was.connected && was.lastError != null && !was.isDisabled)
          Card(
            color: theme.colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer),
              title: Text(l10n.observerBrokerError, style: TextStyle(color: theme.colorScheme.onErrorContainer)),
              subtitle: Text(observerReasonText(l10n, was.lastError!), style: TextStyle(color: theme.colorScheme.onErrorContainer)),
            ),
          ),
        if (_readOnly)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(l10n.libraryBrokersNote, style: theme.textTheme.bodySmall)),
        DropdownButtonFormField<String>(
          initialValue: _preset,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.observerBrokerType, errorText: errors['preset']),
          items: [
            for (final p in widget.state.presets) DropdownMenuItem(value: p.id, child: Text(p.label, overflow: TextOverflow.ellipsis)),
            // A preset this server no longer lists: still the broker's type.
            if (_preset.isNotEmpty && _presetInfo == null) DropdownMenuItem(value: _preset, child: Text(_preset)),
            DropdownMenuItem(value: '', child: Text(l10n.observerBrokerCustom)),
          ],
          onChanged: locked
              ? null
              : (v) => setState(() {
                    // A name that was only the old preset's label follows the type.
                    final wasLabel = widget.state.presets.any((p) => p.label == _name.text.trim());
                    _preset = v ?? '';
                    _serverErrors.remove('preset');
                    final p = _presetInfo;
                    if (_name.text.trim().isEmpty || wasLabel) _name.text = p?.label ?? '';
                  }),
        ),
        if (preset != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SelectableText(preset.address, style: theme.textTheme.bodyMedium?.copyWith(fontFamily: 'monospace')),
                if (preset.url != null) SelectableText(preset.url!, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                if (preset.auth == 'token') Text(radio ? l10n.observerPresetTokenRadio : l10n.observerPresetToken, style: theme.textTheme.bodySmall),
                if (preset.requiresIata && iata.isEmpty) ...[
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.warning_amber, size: 18, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l10n.observerPresetIataRequired, style: theme.textTheme.bodySmall)),
                  ]),
                ],
                if (preset.approvalContact != null) ...[
                  const SizedBox(height: 8),
                  Text(l10n.observerPresetApproval(preset.approvalContact!), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  if (originId == null)
                    Text(l10n.observerPresetKeyUnknown, style: theme.textTheme.bodySmall)
                  else
                    Row(children: [
                      Expanded(
                        child: SelectableText(originId,
                            style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
                      ),
                      IconButton(
                        tooltip: l10n.copy,
                        icon: const Icon(Icons.copy, size: 18),
                        onPressed: () => copyText(context, originId),
                      ),
                    ]),
                ],
              ]),
            ),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _name,
          maxLength: 60,
          enabled: !locked,
          decoration: InputDecoration(
            labelText: l10n.observerBrokerName,
            hintText: preset?.label ?? l10n.observerBrokerNameHint,
            errorText: errors['name'],
          ),
          onChanged: (_) => edited('name'),
        ),
        if (_preset.isEmpty) ...[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _host,
                enabled: !locked,
                keyboardType: TextInputType.url,
                autocorrect: false,
                inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                decoration: InputDecoration(labelText: l10n.observerHost, hintText: 'mqtt.example.com', errorText: errors['host']),
                onChanged: (_) => edited('host'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _port,
                enabled: !locked,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l10n.observerPort, errorText: errors['port'], errorMaxLines: 2),
                onChanged: (_) => edited('port'),
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(l10n.observerPortsHint, style: theme.textTheme.bodySmall),
          ),
          TextField(
            controller: _user,
            enabled: !locked,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.observerUsername),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _password,
            enabled: !_busy && !_clearPassword,
            obscureText: !_showPassword,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: l10n.observerPassword,
              helperText: (_was?.hasPassword ?? false) && _was?.preset == null ? l10n.observerPasswordKeep : null,
              helperMaxLines: 2,
              suffixIcon: IconButton(
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
          if ((_was?.hasPassword ?? false) && _was?.preset == null)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.observerPasswordClear),
              value: _clearPassword,
              onChanged: _busy
                  ? null
                  : (v) => setState(() {
                        _clearPassword = v ?? false;
                        if (_clearPassword) _password.clear();
                      }),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.observerUseTls),
            value: _tls,
            onChanged: locked ? null : (v) => setState(() => _tls = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.observerVerifyTls),
            value: _tlsVerify,
            onChanged: locked || !_tls ? null : (v) => setState(() => _tlsVerify = v),
          ),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.observerBrokerEnabled),
          value: _enabled,
          onChanged: _busy ? null : (v) => setState(() => _enabled = v),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_outlined),
          label: Text(l10n.save),
          onPressed: _busy ? null : _save,
        ),
      ]),
    );
  }
}
