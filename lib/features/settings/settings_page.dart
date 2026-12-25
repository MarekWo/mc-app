import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/app_info.dart';
import '../../core/net/http.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart' show InfoHint;
import '../conversations/image_preview.dart';
import '../direct/direct_mode.dart';
import '../notifications/notify_switch.dart';
import '../notifications/battery_banner.dart';
import '../notifications/service_control.dart';
import '../servers/pairing.dart';
import '../servers/rename_server.dart';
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

  /// A setting's title with its explanation behind an (i) (T16, Marek
  /// 2026-12-15: the hints took most of the screen).
  static Widget _hinted(String title, String hint, String key) => Row(children: [
        Flexible(child: Text(title)),
        InfoHint(hint, key: Key('hint-$key')),
      ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(configProvider).value;
    final exempt = ref.watch(batteryExemptProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(children: [
        SwitchListTile(
          title: _hinted(l10n.notificationsSwitch, l10n.notificationsSwitchSubtitle, 'notifications'),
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
          title: _hinted(l10n.diagnosticLog, l10n.diagnosticLogSubtitle('Android/data/<app>/files/logs'), 'diagnostic'),
          value: cfg?.diagnosticLog ?? false,
          onChanged: cfg == null
              ? null
              : (v) => ref.read(configProvider.notifier).setDiagnosticLog(v),
        ),
        SwitchListTile(
          title: _hinted(l10n.imagePreviewsSwitch, l10n.imagePreviewsSubtitle, 'image-previews'),
          value: cfg?.imagePreviews ?? true,
          onChanged: cfg == null
              ? null
              : (v) async {
                  await ref.read(configProvider.notifier).setImagePreviews(v);
                  // Off: what was fetched before goes too.
                  if (!v) await clearImagePreviewCache();
                },
        ),
        ListTile(
          leading: const Icon(Icons.brightness_6),
          title: Text(l10n.themeTitle),
          trailing: ThemeSelector(
            value: cfg?.theme ?? 'system',
            onChanged: cfg == null ? null : (v) => ref.read(configProvider.notifier).setTheme(v),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.translate),
          title: Text(l10n.languageTitle),
          trailing: LanguageSelector(
            value: cfg?.language ?? 'system',
            onChanged: cfg == null ? null : (v) => ref.read(configProvider.notifier).setLanguage(v),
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
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: l10n.renameServer,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => renameServer(context, ref, s),
              ),
              IconButton(
                tooltip: l10n.removeServer,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _remove(context, ref, s),
              ),
            ]),
          ),
        const Divider(),
        if (directModeBuilt)
          const _VersionWithSwitch()
        else
          ListTile(
            dense: true,
            title: Text(l10n.version(appVersion)),
          ),
      ]),
    );
  }
}

/// Dev flavour: seven taps on the version switch direct mode on or off.
class _VersionWithSwitch extends ConsumerStatefulWidget {
  const _VersionWithSwitch();
  @override
  ConsumerState<_VersionWithSwitch> createState() => _VersionWithSwitchState();
}

class _VersionWithSwitchState extends ConsumerState<_VersionWithSwitch> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        title: Text(AppLocalizations.of(context).version(appVersion)),
        onTap: () async {
          if (++_taps < 7) return;
          _taps = 0;
          final on = !(ref.read(configProvider).value?.directMode ?? false);
          await ref.read(configProvider.notifier).setDirectMode(on);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Direct mode ${on ? 'on' : 'off'}')));
          }
        },
      );
}

/// The app's language (T15): the phone's, English or Polish. The two
/// languages carry their own names, as language pickers do.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButton<String>(
      key: const Key('language-selector'),
      value: value,
      underline: const SizedBox.shrink(),
      borderRadius: BorderRadius.circular(12),
      onChanged: onChanged == null ? null : (v) => v == null ? null : onChanged!(v),
      items: [
        for (final (v, label) in [('system', l10n.languageSystem), ('en', 'English'), ('pl', 'Polski')])
          DropdownMenuItem(value: v, child: Text(label, maxLines: 1, softWrap: false)),
      ],
    );
  }
}

/// System / light / dark as a drop-down: the segmented buttons broke
/// "Systemowy" in two on a narrow phone (beta.9); a menu fits any width and
/// text size.
class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButton<String>(
      value: value,
      underline: const SizedBox.shrink(),
      borderRadius: BorderRadius.circular(12),
      onChanged: onChanged == null ? null : (v) => v == null ? null : onChanged!(v),
      items: [
        for (final (v, icon, label) in [
          ('system', Icons.brightness_auto_outlined, l10n.themeSystem),
          ('light', Icons.light_mode_outlined, l10n.themeLight),
          ('dark', Icons.dark_mode_outlined, l10n.themeDark),
        ])
          DropdownMenuItem(
            value: v,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(label, maxLines: 1, softWrap: false),
            ]),
          ),
      ],
    );
  }
}
