import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/app_info.dart';
import '../../core/net/http.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/notify_switch.dart';
import '../notifications/battery_banner.dart';
import '../notifications/service_control.dart';
import '../servers/pairing.dart';
import '../servers/server_config.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (on && !await ServiceControl.ensureNotificationPermission()) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.notificationPermissionDenied)));
      return;
    }
    await ref.read(configProvider.notifier).setNotifications(on);
    // The app root starts or stops the service from the config.
    final cfg = await ref.read(configProvider.future);
    final secrets = ref.read(secretStoreProvider);
    for (final s in cfg.servers.where((s) => s.active)) {
      // One write per server at a time, the last switch position wins (two
      // quick toggles once left the server off while the app showed on).
      unawaited(NotifySwitches.of(s.id, (v) async {
        final sec = await secrets.read(s.id);
        await setServerNotifications(
          Endpoint(
            baseUrl: s.baseUrl,
            token: sec.token,
            proxyUser: s.proxyUser,
            proxyPassword: sec.proxyPassword,
          ),
          v,
        );
      }).set(on));
    }
    if (on && context.mounted && !(await ServiceControl.isBatteryExempt) && context.mounted) {
      await showBatteryExplanation(context);
      ref.invalidate(batteryExemptProvider);
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, ServerConfig s) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.removeServer),
        content: Text(l10n.removeServerConfirm(s.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.remove)),
        ],
      ),
    );
    if (ok == true) await ref.read(configProvider.notifier).removeServer(s.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(configProvider).value;
    final exempt = ref.watch(batteryExemptProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(children: [
        SwitchListTile(
          title: Text(l10n.notificationsSwitch),
          subtitle: Text(l10n.notificationsSwitchSubtitle),
          value: cfg?.notificationsEnabled ?? false,
          onChanged: cfg == null ? null : (v) => _toggle(context, ref, v),
        ),
        ListTile(
          leading: Icon(exempt == false ? Icons.battery_alert : Icons.battery_full),
          title: Text(l10n.batteryTitle),
          subtitle: Text(exempt == false ? l10n.batteryNotExempt : l10n.batteryExempt),
          onTap: () async {
            await showBatteryExplanation(context);
            ref.invalidate(batteryExemptProvider);
          },
        ),
        SwitchListTile(
          title: Text(l10n.diagnosticLog),
          subtitle: Text(l10n.diagnosticLogSubtitle('Android/data/<app>/files/logs')),
          value: cfg?.diagnosticLog ?? false,
          onChanged: cfg == null
              ? null
              : (v) => ref.read(configProvider.notifier).setDiagnosticLog(v),
        ),
        ListTile(
          leading: const Icon(Icons.brightness_6),
          title: Text(l10n.themeTitle),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'system', label: Text(l10n.themeSystem)),
                ButtonSegment(value: 'light', label: Text(l10n.themeLight)),
                ButtonSegment(value: 'dark', label: Text(l10n.themeDark)),
              ],
              selected: {cfg?.theme ?? 'system'},
              onSelectionChanged: cfg == null
                  ? null
                  : (v) => ref.read(configProvider.notifier).setTheme(v.first),
            ),
          ),
        ),
        const Divider(),
        for (final s in cfg?.servers ?? const <ServerConfig>[])
          ListTile(
            leading: const Icon(Icons.dns),
            title: Text(s.name),
            subtitle: Text([
              Uri.parse(s.baseUrl).host,
              if (s.webOnly) l10n.legacyServerSubtitle(s.legacyVersion ?? '2.x'),
            ].join(' · ')),
            trailing: IconButton(
              tooltip: l10n.removeServer,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _remove(context, ref, s),
            ),
          ),
        const Divider(),
        ListTile(
          dense: true,
          title: Text(l10n.version(appVersion)),
        ),
      ]),
    );
  }
}
