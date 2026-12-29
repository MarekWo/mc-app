import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_providers.dart';
import 'core/app_language.dart';
import 'core/backend/mesh_backend.dart';
import 'core/diag_log.dart';
import 'core/storage/config_store.dart';
import 'features/channels/channel_actions.dart';
import 'features/contacts/add_contact.dart';
import 'features/contacts/contact_links.dart';
import 'features/home/server_home_page.dart';
import 'features/conversations/messages_page.dart';
import 'features/direct/direct_backend.dart';
import 'features/notifications/battery_banner.dart';
import 'features/notifications/notification_ui.dart';
import 'features/notifications/service_bridge.dart';
import 'features/notifications/service_control.dart';
import 'features/notifications/service_handler.dart' show ServiceMsg;
import 'features/servers/servers_page.dart';
import 'l10n/app_localizations.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class McApp extends ConsumerWidget {
  const McApp({super.key});

  // Flutter 3.50: Material lives in package:material_ui, whose widgets read
  // its own MaterialLocalizations; the delegates gen-l10n emits come from
  // flutter_localizations and do not satisfy them (crash on the phone in 4.2).
  static const localizationsDelegates = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(configProvider.select((c) => c.value?.theme ?? 'system'));
    final language = ref.watch(configProvider.select((c) => c.value?.language ?? 'system'));
    return MaterialApp(
      locale: appLocaleOf(language),
      themeMode: switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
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

class _RootState extends ConsumerState<_Root> with WidgetsBindingObserver {
  late final AppLifecycleListener _life;
  StreamSubscription<String>? _revoked;
  StreamSubscription<(String, String?)>? _taps;
  StreamSubscription<String>? _links;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _life = AppLifecycleListener(
      onResume: () {
        ref.read(sessionsProvider).setForeground(true);
        ref.invalidate(batteryExemptProvider);
        // Changed in the system's per-app language settings meanwhile?
        ref.read(configProvider.notifier).syncSystemLanguage();
        _refreshLibrary();
        unawaited(_reviveService());
      },
      onPause: () => ref.read(sessionsProvider).setForeground(false),
    );
    _revoked = ServiceBridge.instance.revoked
        .listen((id) => ref.read(configProvider.notifier).authRevoked(id));
    _taps = NotificationUi.instance.taps.listen(_open);
    _links = ContactLinks.instance.links.listen(_openLink);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      unawaited(ref.read(configProvider.notifier).syncSystemLanguage());
      unawaited(_refreshLibrary());
      final t = NotificationUi.instance.takeLaunchTap();
      if (t != null) _open(t);
      final link = await ContactLinks.instance.initial();
      if (link != null) await _openLink(link);
    });
  }

  /// Android may have refused to start the service in the background, or killed it.
  Future<void> _reviveService() async {
    final cfg = await ref.read(configProvider.future);
    if (!mounted || !serviceNeedsOf(cfg).any || await ServiceControl.isRunning || !mounted) return;
    _applyService(cfg);
  }

  /// Settings the phone's radios take from a server.
  Future<void> _refreshLibrary() async {
    if (!(await ref.read(configProvider.future)).devices.isNotEmpty || !mounted) return;
    await (await ref.read(librarySyncProvider.future)).refresh();
  }

  /// A tapped notification: its conversation, over the server's list.
  Future<void> _open((String, String?) tap) async {
    var (serverId, conv) = tap;
    final cfg = await ref.read(configProvider.future);
    final nav = navigatorKey.currentState;
    if (nav == null || (cfg.server(serverId) == null && cfg.device(serverId) == null)) return;
    nav.popUntil((r) => r.isFirst);
    unawaited(nav.push(MaterialPageRoute<void>(
      builder: (_) => ServerHomePage(serverId: serverId),
    )));
    if (conv != null && cfg.device(serverId) != null) {
      final b = await ref.read(backendProvider(serverId).future);
      if (b is DirectBackend) conv = await b.conversationNow(conv);
      if (!mounted) return;
    }
    if (conv != null) {
      final id = conv;
      unawaited(nav.push(MaterialPageRoute<void>(
        builder: (_) => MessagesPage(serverId: serverId, conversationId: id),
      )));
    }
  }

  /// A meshcore:// link from another app: shown for confirmation, then added
  /// on the server or the radio the user picks.
  Future<void> _openLink(String link) async {
    final cfg = await ref.read(configProvider.future);
    final nav = navigatorKey.currentState;
    final ctx = navigatorKey.currentContext;
    if (nav == null || ctx == null || !ctx.mounted) return;
    final l10n = AppLocalizations.of(ctx);
    final invite = ContactInvite.parse(link);
    final channel = invite == null ? ChannelInvite.parseLink(link) : null;
    if (invite == null && channel == null) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(l10n.errNotAContact)));
      return;
    }
    final targets = linkTargets(cfg);
    if (targets.isEmpty) {
      // Only radios, and none is switched on: adding needs the link.
      if (cfg.devices.isNotEmpty) {
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(l10n.errRadioOffline)));
      }
      return;
    }
    var id = targets.first.id;
    if (targets.length > 1) {
      final picked = await showDialog<String>(
        context: ctx,
        builder: (d) => SimpleDialog(
          title: Text(cfg.activeDevice == null ? l10n.pickServer : l10n.pickTarget),
          children: [
            for (final s in targets)
              SimpleDialogOption(onPressed: () => Navigator.pop(d, s.id), child: Text(s.name)),
          ],
        ),
      );
      if (picked == null) return;
      id = picked;
    }
    final c2 = navigatorKey.currentContext;
    if (c2 == null || !c2.mounted) return;
    if (channel != null) {
      // The chats of that server first, so the joined channel opens over them.
      nav.popUntil((r) => r.isFirst);
      unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => ServerHomePage(serverId: id))));
      // The role and the channel list are read before the sheet decides.
      await ref.read(roleProvider(id).future);
      await ref.read(conversationsProvider(id).future);
      final c3 = navigatorKey.currentContext;
      if (c3 == null || !c3.mounted) return;
      await confirmJoinChannel(c3, ref, id, channel);
      return;
    }
    if (cfg.device(id) != null && invite!.publicKey != null && (invite.name ?? '').isEmpty) {
      // A radio needs a name.
      return openManualAdd(c2, id, key: invite.publicKey);
    }
    await confirmAddContact(c2, ref, id, invite!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _links?.cancel();
    _life.dispose();
    _revoked?.cancel();
    _taps?.cancel();
    super.dispose();
  }

  /// The phone's language changed, or the app's per-app one (which arrives
  /// after the setting that asked for it): the service's "System" follows.
  @override
  void didChangeLocales(List<Locale>? locales) {
    final cfg = ref.read(configProvider).value;
    if (cfg != null && cfg.language == 'system') _applyService(cfg);
  }

  /// The phone's language for the service's "System" (it may not see it).
  static Future<void> _shareSystemLocale() => FlutterForegroundTask.saveData(
      key: ServiceMsg.systemLocaleKey, value: WidgetsBinding.instance.platformDispatcher.locale.toLanguageTag());

  void _applyService(AppConfig cfg, {bool userSwitchedOn = false}) {
    final needs = serviceNeedsOf(cfg);
    // The texts of a service that starts now: in the language just chosen
    // (this context may still have the one before).
    final l10n = lookupAppLocalizations(serviceLocaleOf(cfg.language,
        systemLocale: WidgetsBinding.instance.platformDispatcher.locale.toLanguageTag()));
    _shareSystemLocale().then((_) => ServiceControl.apply(
      needs: needs,
      l10n: l10n,
      userSwitchedOn: userSwitchedOn,
    )).then((_) {
      ref.read(sessionsProvider).setServiceMode(needs);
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
            for (final id in c.mutedIds) 'muted $id',
            c.language, // its alerts and notice are in it
            for (final d in [?c.activeDevice]) '${d.id}/${d.name}/${d.addresses.map((a) => a.toJson())}',
            // The name: the service shows it under each alert.
            for (final s in c.servers) '${s.id}/${s.name}/${s.deviceId}/${s.baseUrl}/${s.proxyUser}/${s.authRevoked}/${s.webOnly}',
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
