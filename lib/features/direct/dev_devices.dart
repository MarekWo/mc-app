// A bare way to add and connect a radio in the dev flavour, behind the hidden
// switch (seven taps on the version in Settings). English only: stage D2
// replaces it with real screens.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ble/universal_ble.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart' show ActionFailed;
import '../home/server_home_page.dart';
import '../notifications/service_control.dart';
import 'device_config.dart';
import 'radio_probe.dart';
import 'transports/ble_transport.dart' show meshcoreBleService;

/// The radios, under the servers on the start screen.
class DevDevices extends ConsumerWidget {
  const DevDevices({super.key});

  static void _say(BuildContext context, String text) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// One at a time: a second tap opened a second dialog and probe, and closing
  /// both took the start screen along (seen on the phone, a black screen).
  static bool _adding = false;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    if (_adding) return;
    _adding = true;
    try {
      await _addOne(context, ref);
    } finally {
      _adding = false;
    }
  }

  Future<void> _addOne(BuildContext context, WidgetRef ref) async {
    if (ref.read(configProvider).value?.activeDevice != null) return _say(context, 'Disconnect the radio first');
    final address = await showDialog<RadioAddress>(context: context, builder: (_) => const _AddressDialog());
    if (address == null || !context.mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final waiting = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(content: Text('Connecting to the radio... It may ask for its PIN.')));
    unawaited(navigator.push(waiting));
    String said;
    try {
      final d = await probeRadio(address);
      await ServiceControl.ensureNotificationPermission();
      await ref.read(configProvider.notifier).putDevice(d.copyWith(connect: true));
      said = '${d.name} added';
    } on ActionFailed catch (e) {
      said = 'Failed: ${e.code}';
    } catch (e) {
      said = 'Failed: ${e.runtimeType}';
    }
    // This very route: Back may have closed it already.
    if (waiting.isActive) navigator.removeRoute(waiting);
    if (context.mounted) _say(context, said);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(configProvider).value?.devices ?? const <DeviceConfig>[];
    final notifier = ref.read(configProvider.notifier);
    return Column(children: [
      const Divider(),
      for (final d in devices)
        ListTile(
          leading: const Icon(Icons.router),
          title: Text(d.name),
          subtitle: Text(d.connect ? 'connected by the service' : 'not connected; hold to remove'),
          trailing: Switch(value: d.connect, onChanged: (v) => notifier.connectDevice(d.id, v)),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => ServerHomePage(serverId: d.id))),
          onLongPress: d.connect
              ? null
              : () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      content: Text('Remove ${d.name} and its history from this phone?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
                      ],
                    ),
                  );
                  if (ok == true) await notifier.removeDevice(d.id);
                },
        ),
      ListTile(
        leading: const Icon(Icons.add),
        title: const Text('Add device (dev)'),
        onTap: () => _add(context, ref),
      ),
    ]);
  }
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog();
  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  final _host = TextEditingController();
  final _port = TextEditingController(text: '5000');
  final _found = <String, BleDevice>{};
  StreamSubscription<BleDevice>? _scan;
  String? _error;

  Future<void> _startScan() async {
    try {
      await UniversalBle.requestPermissions();
      _scan ??= UniversalBle.scanStream.listen((d) => setState(() => _found[d.deviceId] = d));
      await UniversalBle.startScan(scanFilter: ScanFilter(withServices: [meshcoreBleService]));
    } catch (e) {
      if (mounted) setState(() => _error = 'Bluetooth: ${e.runtimeType}');
    }
  }

  Future<void> _stopScan() async {
    if (_scan == null) return;
    await _scan?.cancel();
    _scan = null;
    try {
      await UniversalBle.stopScan();
    } catch (_) {
      // it may not have started
    }
  }

  @override
  void dispose() {
    unawaited(_stopScan());
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  bool _chosen = false;

  Future<void> _done(RadioAddress a) async {
    if (_chosen) return;
    _chosen = true;
    await _stopScan();
    if (mounted) Navigator.of(context).pop(a);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add device'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(leading: const Icon(Icons.bluetooth_searching), title: const Text('Scan Bluetooth'), onTap: _startScan),
            if (_error != null) Text(_error!),
            for (final d in _found.values)
              ListTile(title: Text(d.name ?? d.deviceId), subtitle: Text('${d.rssi} dBm'), onTap: () => _done(BleAddress(d.deviceId))),
            ListTile(leading: const Icon(Icons.usb), title: const Text('USB'), onTap: () => _done(const UsbAddress())),
            Row(children: [
              Expanded(flex: 3, child: TextField(controller: _host, decoration: const InputDecoration(labelText: 'Host'))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _port, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Port'))),
              IconButton(
                icon: const Icon(Icons.wifi),
                onPressed: () {
                  final port = int.tryParse(_port.text);
                  if (_host.text.trim().isNotEmpty && port != null) _done(TcpAddress(_host.text.trim(), port));
                },
              ),
            ]),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel'))],
      );
}
