// The phone's own radio: its Wi-Fi, its identity key and the way back to an
// empty radio. Only over a direct connection.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/cli_rules.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/secret_screen.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../direct/device_config.dart';
import '../direct/ui/device_actions.dart' show waitWith;
import '../home/server_home_page.dart';
import 'repeater_console_page.dart' show ConfirmNameDialog;

class RadioWifiPage extends ConsumerStatefulWidget {
  const RadioWifiPage({super.key, required this.deviceId});
  final String deviceId;

  @override
  ConsumerState<RadioWifiPage> createState() => _RadioWifiPageState();
}

class _RadioWifiPageState extends ConsumerState<RadioWifiPage> {
  final _ssid = TextEditingController(), _password = TextEditingController();
  bool _loading = true, _saving = false, _enabled = false, _open = false, _hidden = true;
  RadioWifi? _now;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await ref.read(backendProvider(widget.deviceId).future);
      final w = await b.radioWifi();
      if (!mounted) return;
      setState(() {
        _now = w;
        _ssid.text = w?.ssid ?? '';
        _enabled = w?.enabled ?? false;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _loading = false);
  }

  bool get _withPassword => _open || _password.text.isNotEmpty;
  bool get _otherNetwork => _ssid.text != _now!.ssid;

  /// Null: fine.
  String? _passwordError(AppLocalizations l10n) {
    if (_open) return null;
    if (_password.text.isEmpty) return _otherNetwork && _ssid.text.isNotEmpty ? l10n.wifiPasswordNew : null;
    return wifiPasswordFits(_password.text) ? null : l10n.wifiPasswordBad;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final overWifi = ref.read(deviceProvider(widget.deviceId))?.addresses.firstOrNull is TcpAddress;
    if (overWifi && !await confirm(context, l10n.wifiLoseTitle, l10n.wifiLoseBody, l10n.save)) return;
    if (!mounted) return;
    setState(() => _saving = true);
    final b = await ref.read(backendProvider(widget.deviceId).future);
    if (!mounted) return;
    final now = _now!;
    final ok = await runAction(
        context,
        () => b.setRadioWifi(
              // A password counts only with a stored network: the one shown may be
              // built into the firmware.
              ssid: _otherNetwork || _withPassword ? _ssid.text : null,
              password: _open ? '' : (_password.text.isEmpty ? null : _password.text),
              enabled: _enabled == now.enabled ? null : _enabled,
            ),
        done: l10n.wifiSaved);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) {
        _password.clear();
        _open = false;
        _now = RadioWifi(ssid: _ssid.text, enabled: _enabled, connected: now.connected, ip: now.ip);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = _now;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.wifiTitle)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListTile(
                    title: Text(actionErrorText(l10n, _error!)),
                    trailing: IconButton(tooltip: l10n.refresh, icon: const Icon(Icons.refresh), onPressed: _load),
                  )
                : now == null
                    ? Padding(padding: const EdgeInsets.all(32), child: Text(l10n.wifiNone))
                    : _form(l10n, now),
      ),
    );
  }

  Widget _form(AppLocalizations l10n, RadioWifi now) {
    final nameBad = _ssid.text.isNotEmpty && !wifiNameFits(_ssid.text);
    final passwordError = _passwordError(l10n);
    final changed = _otherNetwork || _enabled != now.enabled || _withPassword;
    // A network once set cannot be taken back to none here, only switched off.
    final ok = changed && !_saving && !nameBad && passwordError == null && (_ssid.text.isNotEmpty || !_otherNetwork && !_withPassword);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(now.connected ? l10n.wifiConnectedAs(now.ip ?? '?') : l10n.wifiNotConnected),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.wifiEnabled),
        value: _enabled,
        onChanged: (v) => setState(() => _enabled = v),
      ),
      TextField(
        key: const Key('wifi-ssid'),
        controller: _ssid,
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
        decoration: InputDecoration(labelText: l10n.wifiNetwork, errorText: nameBad ? l10n.wifiNetworkBad : null),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('wifi-password'),
        controller: _password,
        enabled: !_open,
        obscureText: _hidden,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          labelText: l10n.wifiPassword,
          helperText: l10n.wifiPasswordKept,
          helperMaxLines: 3,
          errorText: passwordError,
          suffixIcon: IconButton(
            icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
        onChanged: (_) => setState(() {}),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.wifiOpen),
        value: _open,
        onChanged: (v) => setState(() {
          _open = v ?? false;
          if (_open) _password.clear();
        }),
      ),
      const SizedBox(height: 12),
      FilledButton(key: const Key('wifi-save'), onPressed: ok ? _save : null, child: Text(l10n.save)),
    ]);
  }
}

class IdentityPage extends ConsumerStatefulWidget {
  const IdentityPage({super.key, required this.deviceId});
  final String deviceId;

  @override
  ConsumerState<IdentityPage> createState() => _IdentityPageState();
}

class _IdentityPageState extends ConsumerState<IdentityPage> {
  final _field = TextEditingController();
  late final AppLifecycleListener _life;

  /// Shown until the page or the app is left.
  String? _key;

  @override
  void initState() {
    super.initState();
    unawaited(SecretScreen.enter());
    _life = AppLifecycleListener(onHide: () => setState(() => _key = null));
  }

  @override
  void dispose() {
    unawaited(SecretScreen.leave());
    _life.dispose();
    _field.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    if (!await confirm(context, l10n.identityExport, l10n.identityExportConfirm, l10n.identityShow) || !mounted) return;
    final b = await ref.read(backendProvider(widget.deviceId).future);
    if (!mounted) return;
    await runAction(context, () async {
      final key = await b.exportIdentity();
      if (mounted) setState(() => _key = key);
    });
  }

  /// As typed or pasted, often in groups.
  String get _typed => _field.text.replaceAll(RegExp(r'\s'), '');

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final key = _typed;
    if (!await confirm(context, l10n.identityImport, l10n.identityImportConfirm, l10n.identityImportButton) || !mounted) {
      return;
    }
    // The page may go while the radio changes: the new entry is made all the same.
    final notifier = ref.read(configProvider.notifier);
    final nav = Navigator.of(context), messenger = ScaffoldMessenger.of(context);
    final device = ref.read(deviceProvider(widget.deviceId));
    final b = await ref.read(backendProvider(widget.deviceId).future);
    if (!mounted || device == null) return;
    final String now;
    try {
      now = await waitWith(context, () async {
        final now = await b.importIdentity(key);
        if (now != device.id) {
          // Its history starts anew; one of an earlier time is taken up again.
          await notifier.putDevice(DeviceConfig(
              publicKey: now, name: '${device.name} (${now.substring(0, 8)})', addresses: device.addresses, connect: true, muted: device.muted));
        }
        return now;
      }());
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
      return;
    }
    if (mounted) _field.clear();
    if (now == device.id) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.identitySame)));
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.identityChanged(now.substring(0, 8)))));
    if (!nav.mounted) return;
    nav.popUntil((r) => r.isFirst);
    unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => ServerHomePage(serverId: now))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final key = _key;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.identityTitle)),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(l10n.identityExport, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.identityExportHint),
          const SizedBox(height: 8),
          if (key == null)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const Key('identity-export'),
                icon: const Icon(Icons.visibility_outlined),
                label: Text(l10n.identityShow),
                onPressed: _export,
              ),
            )
          else ...[
            Text(key, key: const Key('identity-key'), style: const TextStyle(fontFamily: 'monospace')),
            const SizedBox(height: 8),
            Text(l10n.identityCopyHint, style: theme.textTheme.bodySmall),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.copy),
                label: Text(l10n.copy),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await SecretScreen.copy(key);
                  messenger.showSnackBar(SnackBar(content: Text(l10n.copied)));
                },
              ),
            ),
          ],
          const Divider(height: 32),
          Text(l10n.identityImport, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.identityImportHint),
          const SizedBox(height: 8),
          TextField(
            key: const Key('identity-field'),
            controller: _field,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            maxLines: 4,
            minLines: 2,
            style: const TextStyle(fontFamily: 'monospace'),
            decoration: InputDecoration(
              labelText: l10n.identityField,
              counterText: '${_typed.length} / 128',
              errorText: _typed.length >= 128 && !isPrivateKeyHex(_typed) ? l10n.errInvalidKey : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              key: const Key('identity-import'),
              style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error, foregroundColor: theme.colorScheme.onError),
              onPressed: isPrivateKeyHex(_typed) ? _import : null,
              child: Text(l10n.identityImportButton),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Asks for the radio's [name], then wipes it. The app lets go of it once it came
/// back with another key.
Future<void> factoryResetRadio(BuildContext context, WidgetRef ref, String deviceId, String name) async {
  final l10n = AppLocalizations.of(context);
  final typed = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmNameDialog(
          title: l10n.resetTitle, name: name, body: l10n.resetBody(name), label: l10n.radioNameLabel, action: l10n.resetButton));
  if (typed == null || !context.mounted) return;
  final notifier = ref.read(configProvider.notifier);
  final nav = Navigator.of(context), messenger = ScaffoldMessenger.of(context);
  final b = await ref.read(backendProvider(deviceId).future);
  if (!context.mounted) return;
  final bool sure;
  try {
    sure = await waitWith(context, () async {
      final sure = await b.factoryReset(typed);
      // Else it stays: should the radio come back under it, it was not wiped.
      if (sure) await notifier.connectDevice(deviceId, false);
      return sure;
    }());
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    return;
  }
  if (!nav.mounted) return;
  nav.popUntil((r) => r.isFirst);
  await showDialog<void>(
    context: nav.context,
    builder: (c) => AlertDialog(
      title: Text(sure ? l10n.resetDoneTitle : l10n.resetUnsureTitle),
      content: Text(sure ? l10n.resetDoneBody : l10n.resetUnsureBody),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(MaterialLocalizations.of(c).okButtonLabel))],
    ),
  );
}
