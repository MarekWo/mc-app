import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../core/backend/mesh_backend.dart' show ActionFailed;
import '../../../core/log.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/ui_helpers.dart' show actionErrorText, listPadding;
import '../device_config.dart';
import '../link_trouble.dart';
import '../radio_phone.dart';
import '../radio_probe.dart' show ProbeCancelled;
import 'device_actions.dart';

/// Finds a radio over Bluetooth, USB or the network and reads which one it
/// is. Pops with its profile; nothing is stored here.
class AddDevicePage extends ConsumerStatefulWidget {
  const AddDevicePage({super.key, this.forDevice});

  /// Another address of this radio is wanted: only it is accepted.
  final DeviceConfig? forDevice;

  @override
  ConsumerState<AddDevicePage> createState() => _AddDevicePageState();
}

class _AddDevicePageState extends ConsumerState<AddDevicePage> {
  final _host = TextEditingController();
  final _port = TextEditingController(text: '5000');
  final _found = <String, FoundRadio>{};
  StreamSubscription<FoundRadio>? _search;
  Timer? _searchEnd;
  bool _busy = false, _searched = false, _bluetoothOff = false;
  String? _error;

  RadioPhone get _phone => ref.read(radioPhoneProvider);

  @override
  void dispose() {
    _searchEnd?.cancel();
    unawaited(_search?.cancel());
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  Future<void> _stopSearch() async {
    _searchEnd?.cancel();
    final s = _search;
    _search = null;
    await s?.cancel();
    if (mounted) setState(() {});
  }

  /// One tap at a time: the steps ask Android, and a second run would ask
  /// again over the first.
  Future<void> _once(Future<void> Function() work) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } catch (e) {
      Log('add-device').i('failed', {'err': e.runtimeType});
      if (mounted) setState(() => _error = actionErrorText(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startSearch() => _once(() async {
        final l10n = AppLocalizations.of(context);
        await _stopSearch();
        if (!mounted) return;
        if (!await ensureBluetoothAllowed(context, ref)) {
          if (mounted) setState(() => _error = l10n.linkNoPermission);
          return;
        }
        if (!await _phone.bluetoothOn()) {
          if (mounted) setState(() => _bluetoothOff = true);
          return;
        }
        if (!mounted) return;
        setState(() {
          _bluetoothOff = false;
          _searched = true;
          _found.clear();
          _search = _phone.search().listen((r) => setState(() => _found[r.id] = r), onError: (Object e) {
            Log('add-device').i('search_failed', {'err': e.runtimeType});
            unawaited(_stopSearch());
            if (mounted) setState(() => _error = l10n.deviceSearchFailed);
          });
        });
        _searchEnd = Timer(const Duration(seconds: 30), _stopSearch);
      });

  Future<void> _turnOn() async {
    if (await _phone.turnBluetoothOn() && mounted) await _startSearch();
  }

  Future<void> _use(RadioAddress address) => _once(() async {
        final l10n = AppLocalizations.of(context);
        await _stopSearch();
        if (!mounted) return;
        final cancel = Completer<void>();
        final nav = Navigator.of(context, rootNavigator: true);
        final waiting = DialogRoute<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _Connecting(ble: address is BleAddress, onCancel: () {
            if (!cancel.isCompleted) cancel.complete();
          }),
        );
        unawaited(nav.push(waiting));
        final DeviceConfig d;
        try {
          d = await _phone.probe(address, cancel: cancel.future);
        } on ProbeCancelled {
          return;
        } on ActionFailed catch (e) {
          if (mounted) setState(() => _error = linkTroubleText(l10n, e.code) ?? actionErrorText(l10n, e));
          return;
        } finally {
          if (waiting.isActive) nav.removeRoute(waiting);
        }
        if (!mounted) return;
        final wanted = widget.forDevice;
        if (wanted != null && d.id != wanted.id) {
          setState(() => _error = l10n.deviceOtherRadio(d.name, wanted.name));
          return;
        }
        final cfg = await ref.read(configProvider.future);
        if (!mounted) return;
        final go = wanted != null || await confirmSharedRadio(context, cfg, d);
        if (mounted && go) Navigator.of(context).pop(d);
      });

  void _useNetwork() {
    final l10n = AppLocalizations.of(context);
    final a = parseTcpAddress(_host.text, _port.text);
    if (a == null) return setState(() => _error = l10n.deviceBadAddress);
    FocusScope.of(context).unfocus();
    unawaited(_use(a));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final found = _found.values.toList()..sort((a, b) => (b.rssi ?? -999).compareTo(a.rssi ?? -999));
    return Scaffold(
      appBar: AppBar(title: Text(widget.forDevice == null ? l10n.addDevice : l10n.deviceAddAddress)),
      body: ListView(padding: listPadding(context, const EdgeInsets.only(bottom: 24)), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(l10n.deviceAddIntro, style: theme.textTheme.bodyMedium),
        ),
        if (_error != null)
          Card(
            key: const Key('add-device-error'),
            color: theme.colorScheme.errorContainer,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ListTile(leading: const Icon(Icons.error_outline), title: Text(_error!)),
          ),
        _Header(Icons.bluetooth, l10n.deviceBluetooth),
        if (_bluetoothOff)
          ListTile(
            title: Text(l10n.linkBluetoothOff),
            trailing: FilledButton.tonal(onPressed: _busy ? null : _turnOn, child: Text(l10n.bluetoothTurnOn)),
          )
        else ...[
          ListTile(
            leading: _search == null
                ? const Icon(Icons.search)
                : const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
            title: Text(_search == null ? l10n.deviceSearch : l10n.deviceSearching),
            subtitle: Text(l10n.deviceSearchHint),
            onTap: _busy ? null : (_search == null ? _startSearch : _stopSearch),
          ),
          for (final r in found)
            ListTile(
              key: ValueKey('found-${r.id}'),
              leading: const Icon(Icons.router),
              title: Text(r.name.isEmpty ? r.id : r.name.replaceFirst(RegExp('^MeshCore-'), '')),
              subtitle: r.rssi == null ? null : Text(l10n.deviceSignal(r.rssi!)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _busy ? null : () => _use(BleAddress(r.id)),
            ),
          if (_searched && _search == null && found.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(l10n.deviceNoneFound, style: theme.textTheme.bodySmall),
            ),
        ],
        const Divider(),
        _Header(Icons.usb, l10n.deviceUsb),
        ListTile(
          leading: const Icon(Icons.cable),
          title: Text(l10n.deviceUsbConnect),
          subtitle: Text(l10n.deviceUsbHint),
          onTap: _busy ? null : () => _use(const UsbAddress()),
        ),
        const Divider(),
        _Header(Icons.wifi, l10n.deviceNetwork),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.deviceNetworkHint, style: theme.textTheme.bodySmall),
            TcpFields(host: _host, port: _port, onSubmitted: _useNetwork),
            const SizedBox(height: 12),
            FilledButton(onPressed: _busy ? null : _useNetwork, child: Text(l10n.deviceConnect)),
          ]),
        ),
      ]),
    );
  }
}

class TcpFields extends StatelessWidget {
  const TcpFields({super.key, required this.host, required this.port, this.onSubmitted});
  final TextEditingController host, port;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        flex: 3,
        child: TextField(
          key: const Key('radio-host'),
          controller: host,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(labelText: l10n.deviceHost),
          onSubmitted: (_) => onSubmitted?.call(),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: TextField(
          key: const Key('radio-port'),
          controller: port,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l10n.devicePort),
          onSubmitted: (_) => onSubmitted?.call(),
        ),
      ),
    ]);
  }
}

/// Null: not usable. A host name or an address, without a scheme or a path.
TcpAddress? parseTcpAddress(String host, String port) {
  final h = host.trim(), p = int.tryParse(port.trim());
  if (h.isEmpty || h.contains(RegExp(r'[\s/@]')) || p == null || p < 1 || p > 65535) return null;
  return TcpAddress(h, p);
}

class _Header extends StatelessWidget {
  const _Header(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Row(children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
        ]),
      );
}

class _Connecting extends StatelessWidget {
  const _Connecting({required this.ble, required this.onCancel});
  final bool ble;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) => onCancel(),
      child: AlertDialog(
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(l10n.deviceConnecting, textAlign: TextAlign.center),
          if (ble) ...[
            const SizedBox(height: 8),
            Text(l10n.devicePinHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ],
        ]),
        actions: [TextButton(onPressed: onCancel, child: Text(l10n.cancel))],
      ),
    );
  }
}
