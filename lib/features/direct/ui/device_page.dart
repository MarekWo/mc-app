import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/ui_helpers.dart';
import '../../contacts/add_contact.dart' show disposeLater;
import '../device_config.dart';
import 'add_device_page.dart';
import 'device_actions.dart';

IconData addressIcon(RadioAddress? a) => switch (a) {
      BleAddress() => Icons.bluetooth,
      UsbAddress() => Icons.usb,
      TcpAddress() => Icons.wifi,
      null => Icons.router,
    };

String addressText(AppLocalizations l10n, RadioAddress a) => switch (a) {
      BleAddress() => l10n.deviceBluetooth,
      UsbAddress() => l10n.deviceUsb,
      TcpAddress(:final host, :final port) => '$host:$port',
    };

/// One radio in the app: its name and the ways to reach it. The radio's own
/// settings are on the Radio tab.
class DevicePage extends ConsumerWidget {
  const DevicePage({super.key, required this.deviceId});
  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final d = ref.watch(configProvider).value?.device(deviceId);
    if (d == null) return Scaffold(appBar: AppBar());
    final notifier = ref.read(configProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(d.name)),
      body: ListView(children: [
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(l10n.serverNameLabel),
          subtitle: Text(d.name),
          onTap: () => renameDevice(context, ref, d),
        ),
        ListTile(
          leading: const Icon(Icons.key),
          title: Text(l10n.publicKey),
          subtitle: Text(d.publicKey, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          trailing: const Icon(Icons.copy, size: 18),
          onTap: () => copyText(context, d.publicKey),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(l10n.deviceAddresses, style: Theme.of(context).textTheme.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Text(l10n.deviceAddressesHint, style: Theme.of(context).textTheme.bodySmall),
        ),
        for (final (i, a) in d.addresses.indexed)
          ListTile(
            leading: Icon(addressIcon(a)),
            title: Text(addressText(l10n, a)),
            subtitle: i == 0 ? Text(l10n.deviceAddressUsed) : null,
            selected: i == 0,
            onTap: i == 0 ? null : () => notifier.setDeviceAddresses(d.id, [a, for (final x in d.addresses) if (x != a) x]),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (a is TcpAddress)
                IconButton(
                  tooltip: l10n.deviceEditAddress,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(context, ref, d, a),
                ),
              if (d.addresses.length > 1)
                IconButton(
                  tooltip: l10n.remove,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => notifier.setDeviceAddresses(d.id, [for (final x in d.addresses) if (x != a) x]),
                ),
            ]),
          ),
        ListTile(
          leading: const Icon(Icons.add),
          title: Text(l10n.deviceAddAddress),
          onTap: () => addDevice(context, ref, forDevice: d),
        ),
        const Divider(),
        ListTile(
          leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
          title: Text(l10n.deviceRemove, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          onTap: () async {
            final nav = Navigator.of(context);
            if (await removeDevice(context, ref, d) && nav.mounted) nav.popUntil((r) => r.isFirst);
          },
        ),
      ]),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, DeviceConfig d, TcpAddress a) async {
    final l10n = AppLocalizations.of(context);
    final host = TextEditingController(text: a.host), port = TextEditingController(text: '${a.port}');
    final next = await showDialog<TcpAddress>(
      context: context,
      builder: (c) {
        var bad = false;
        return StatefulBuilder(
          builder: (c, set) => AlertDialog(
            title: Text(l10n.deviceEditAddress),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              TcpFields(host: host, port: port),
              if (bad)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l10n.deviceBadAddress, style: TextStyle(color: Theme.of(c).colorScheme.error)),
                ),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
              FilledButton(
                onPressed: () {
                  final t = parseTcpAddress(host.text, port.text);
                  t == null ? set(() => bad = true) : Navigator.pop(c, t);
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        );
      },
    );
    disposeLater(host);
    disposeLater(port);
    if (next == null || next == a) return;
    await ref
        .read(configProvider.notifier)
        .setDeviceAddresses(d.id, {for (final x in d.addresses) x == a ? next : x}.toList());
  }
}
