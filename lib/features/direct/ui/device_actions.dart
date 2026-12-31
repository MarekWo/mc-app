// Adding, connecting, renaming and removing radios: the flows with their
// questions, used from the start screen, a radio's page and its chats.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../core/storage/config_store.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/ui_helpers.dart';
import '../../contacts/add_contact.dart' show disposeLater;
import '../../home/server_home_page.dart';
import '../../notifications/battery_banner.dart';
import '../device_config.dart';
import '../radio_phone.dart';
import 'add_device_page.dart';

/// The paired servers that used radio [publicKey] last.
List<String> serversUsingRadio(AppConfig cfg, String publicKey) => [
      for (final s in cfg.servers)
        if (s.active && s.lastRadio?.toLowerCase() == publicKey) s.name,
    ];

/// A radio serves one client: a server and this phone would take messages
/// from each other. True: go on.
Future<bool> confirmSharedRadio(BuildContext context, AppConfig cfg, DeviceConfig d) async {
  final servers = serversUsingRadio(cfg, d.id);
  if (servers.isEmpty) return true;
  final l10n = AppLocalizations.of(context);
  return confirm(context, l10n.deviceSharedTitle, l10n.deviceSharedBody(d.name, servers.join(', ')), l10n.deviceConnectAnyway);
}

/// Says what Android is about to ask, then lets it ask. True: allowed.
Future<bool> ensureBluetoothAllowed(BuildContext context, WidgetRef ref) async {
  final phone = ref.read(radioPhoneProvider);
  if (await phone.bluetoothAllowed()) return true;
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  if (!await confirm(context, l10n.bluetoothAskTitle, l10n.bluetoothAskBody, l10n.continueButton)) return false;
  return phone.askBluetooth();
}

/// What a connection held in the background needs: the notice and, where the
/// phone would put the app to sleep, the battery exemption. Neither stops the
/// connection.
Future<void> _prepareBackground(BuildContext context, WidgetRef ref, {bool added = false}) async {
  final phone = ref.read(radioPhoneProvider);
  final allowed = await phone.askNotifications();
  if (added && allowed && context.mounted) await _offerAlerts(context, ref);
  if (await phone.batteryExempt() || !context.mounted) return;
  await showBatteryExplanation(context, radio: true);
  ref.invalidate(batteryExemptProvider);
}

/// Alerts are off until the user wants them, and nothing else says so to someone who
/// has just added a first radio.
Future<void> _offerAlerts(BuildContext context, WidgetRef ref) async {
  final cfg = await ref.read(configProvider.future);
  if (cfg.notificationsEnabled || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final body = cfg.servers.isEmpty ? l10n.alertsOfferBody : l10n.alertsOfferBodyServers;
  final yes = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.alertsOfferTitle),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.alertsOfferNo)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.alertsOfferYes)),
      ],
    ),
  );
  if (yes == true) await ref.read(configProvider.notifier).setNotifications(true);
}

/// Switches a radio on or off. Another one that is connected is let go.
Future<void> connectDevice(BuildContext context, WidgetRef ref, DeviceConfig d, bool on) async {
  final notifier = ref.read(configProvider.notifier);
  if (!on) return notifier.connectDevice(d.id, false);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final cfg = await ref.read(configProvider.future);
  if (!context.mounted || !await confirmSharedRadio(context, cfg, d) || !context.mounted) return;
  if (d.addresses.firstOrNull is BleAddress && !await ensureBluetoothAllowed(context, ref)) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.linkNoPermission)));
    return;
  }
  await notifier.connectDevice(d.id, true);
  if (context.mounted) await _prepareBackground(context, ref);
}

/// The user asks a waiting connection to try now.
Future<void> retryDevice(BuildContext context, WidgetRef ref, DeviceConfig d) async {
  if (d.addresses.firstOrNull is BleAddress && !await ensureBluetoothAllowed(context, ref)) return;
  ref.read(radioPhoneProvider).reconnectNow(d.id);
}

/// Adds a radio, or with [forDevice] another address of one, and opens it.
///
/// Adding reads the radio's key over a link of its own, so the connected radio
/// is let go first, and taken again if nothing was added.
Future<void> addDevice(BuildContext context, WidgetRef ref, {DeviceConfig? forDevice}) async {
  final l10n = AppLocalizations.of(context);
  final notifier = ref.read(configProvider.notifier);
  final phone = ref.read(radioPhoneProvider);
  final nav = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final before = (await ref.read(configProvider.future)).activeDevice;
  if (!context.mounted) return;
  DeviceConfig? added;
  if (before != null &&
      !await confirm(
          context, l10n.deviceDisconnectFirst(before.name), l10n.deviceDisconnectFirstBody, l10n.deviceDisconnect)) {
    return;
  }
  try {
    if (before != null) {
      await notifier.pauseDevice(before.id);
      if (!context.mounted) return;
      if (!await waitWith(context, phone.released(before.id))) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.deviceStillBusy)));
        return;
      }
    }
    if (!context.mounted) return;
    added = await nav.push<DeviceConfig>(MaterialPageRoute(builder: (_) => AddDevicePage(forDevice: forDevice)));
    // A new radio is connected right away, and the one before stays off.
    if (added != null) await notifier.putDevice(added.copyWith(connect: forDevice == null, askNewNodes: forDevice == null, widerHashes: forDevice == null));
  } finally {
    // Whatever happened to the screen meanwhile (a tapped notification closes
    // it): all is as it was before, unless a new radio took the place.
    await phone.probesDone();
    await notifier.resumeDevice();
  }
  if (added == null || forDevice != null || !context.mounted) return;
  await _prepareBackground(context, ref, added: true);
  if (!nav.mounted) return;
  await nav.push(MaterialPageRoute<void>(builder: (_) => ServerHomePage(serverId: added!.id)));
}

/// A spinner over the screen until [work] is done.
Future<T> waitWith<T>(BuildContext context, Future<T> work) async {
  final nav = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(canPop: false, child: Center(child: CircularProgressIndicator())),
  );
  nav.push(route);
  try {
    return await work;
  } finally {
    if (route.isActive) nav.removeRoute(route);
  }
}

Future<void> renameDevice(BuildContext context, WidgetRef ref, DeviceConfig d) async {
  final l10n = AppLocalizations.of(context);
  final ctl = TextEditingController(text: d.name);
  final name = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.deviceRename),
      content: TextField(
        controller: ctl,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
            labelText: l10n.serverNameLabel, helperText: l10n.deviceNameHelper, helperMaxLines: 3),
        onSubmitted: (v) => Navigator.pop(c, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
        TextButton(onPressed: () => Navigator.pop(c, ctl.text), child: Text(l10n.save)),
      ],
    ),
  );
  disposeLater(ctl);
  if (name == null || name.trim().isEmpty || name.trim() == d.name) return;
  await ref.read(configProvider.notifier).renameDevice(d.id, name);
}

/// Asks, then forgets a radio with its history. True: it is gone.
Future<bool> removeDevice(BuildContext context, WidgetRef ref, DeviceConfig d) async {
  final l10n = AppLocalizations.of(context);
  if (!await confirm(context, l10n.deviceRemove, l10n.deviceRemoveConfirm(d.name), l10n.remove)) return false;
  if (!context.mounted) return false;
  final notifier = ref.read(configProvider.notifier);
  final phone = ref.read(radioPhoneProvider);
  final messenger = ScaffoldMessenger.of(context);
  final gone = await waitWith(context, () async {
    final was = (await ref.read(configProvider.future)).device(d.id)?.connect ?? false;
    await notifier.connectDevice(d.id, false);
    // Also one switched off a moment ago: the service may still have its
    // database open.
    if (!await phone.released(d.id)) {
      if (was) await notifier.connectDevice(d.id, true);
      return false;
    }
    await notifier.removeDevice(d.id);
    return true;
  }());
  if (!gone) messenger.showSnackBar(SnackBar(content: Text(l10n.deviceStillBusy)));
  return gone;
}
