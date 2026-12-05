import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_providers.dart';
import 'core/diag_log.dart';
import 'core/storage/config_store.dart';
import 'features/conversations/conversations_page.dart';
import 'features/conversations/messages_page.dart';
import 'features/notifications/battery_banner.dart';
import 'features/notifications/notification_ui.dart';
import 'features/notifications/service_bridge.dart';
import 'features/notifications/service_control.dart';
import 'features/servers/servers_page.dart';
import 'l10n/app_localizations.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class McApp extends StatelessWidget {
  const McApp({super.key});

  // Flutter 3.50: Material lives in package:material_ui, whose widgets read
  // its own MaterialLocalizations; the delegates gen-l10n emits come from
  // flutter_localizations and do not satisfy them (crash on the phone in 4.2).
  static const localizationsDelegates = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D6B), useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF2E7D6B),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorKey: navigatorKey,
      navigatorObservers: [routeObserver],
      home: const _Root(),
    );
  }
}

/// Keeps the background service in line with the config and forwards app
/// lifecycle and service messages to the sessions.
class _Root extends ConsumerStatefulWidget {
  const _Root();

  @override
  ConsumerState<_Root> createState() => _RootState();
}

class _RootState extends ConsumerState<_Root> {
  late final AppLifecycleListener _life;
  StreamSubscription<String>? _revoked;
  StreamSubscription<(String, String?)>? _taps;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () {
        ref.read(sessionsProvider).setForeground(true);
        ref.invalidate(batteryExemptProvider);
      },
      onPause: () => ref.read(sessionsProvider).setForeground(false),
    );
    _revoked = ServiceBridge.instance.revoked
        .listen((id) => ref.read(configProvider.notifier).authRevoked(id));
    _taps = NotificationUi.instance.taps.listen(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final t = NotificationUi.instance.takeLaunchTap();
      if (t != null) _open(t);
    });
  }

  /// A tapped notification: its conversation, over the server's list.
  Future<void> _open((String, String?) tap) async {
    final (serverId, conv) = tap;
    final cfg = await ref.read(configProvider.future);
    final nav = navigatorKey.currentState;
    if (nav == null || cfg.server(serverId) == null) return;
    nav.popUntil((r) => r.isFirst);
    unawaited(nav.push(MaterialPageRoute<void>(
      builder: (_) => ConversationsPage(serverId: serverId),
    )));
    if (conv != null) {
      unawaited(nav.push(MaterialPageRoute<void>(
        builder: (_) => MessagesPage(serverId: serverId, conversationId: conv),
      )));
    }
  }

  @override
  void dispose() {
    _life.dispose();
    _revoked?.cancel();
    _taps?.cancel();
    super.dispose();
  }

  void _applyService(AppConfig cfg, {bool userSwitchedOn = false}) {
    final wanted = cfg.notificationsEnabled && cfg.servers.any((s) => s.active);
    ServiceControl.apply(
      wanted: wanted,
      l10n: AppLocalizations.of(context),
      userSwitchedOn: userSwitchedOn,
    ).then((_) {
      ref.read(sessionsProvider).setServiceMode(wanted);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(configProvider, (prev, next) {
      final cfg = next.value;
      if (cfg == null) return;
      final before = prev?.value;
      // Not on every change (lastRadio moves often): only what the service uses.
      if (before?.diagnosticLog != cfg.diagnosticLog) {
        applyDiagnosticLog(cfg.diagnosticLog, 'ui');
      }
      String sig(AppConfig c) => [
            c.notificationsEnabled,
            c.diagnosticLog,
            for (final s in c.servers) '${s.id}/${s.deviceId}/${s.baseUrl}/${s.proxyUser}/${s.authRevoked}/${s.webOnly}',
          ].join('|');
      if (before == null || sig(before) != sig(cfg)) {
        _applyService(cfg,
            userSwitchedOn: before != null &&
                !before.notificationsEnabled &&
                cfg.notificationsEnabled);
      }
    });
    return const ServersPage();
  }
}
