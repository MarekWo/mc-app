import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../core/log.dart';
import '../../core/storage/config_store.dart';
import '../../l10n/app_localizations.dart';
import 'service_bridge.dart';
import 'service_handler.dart';

/// What the background service has to hold.
class ServiceNeeds {
  const ServiceNeeds({this.servers = false, this.device = false});

  /// Alerts of at least one server.
  final bool servers;

  /// The link to a radio.
  final bool device;

  bool get any => servers || device;
  String get types => [if (device) 'device', if (servers) 'servers'].join('+');
}

ServiceNeeds serviceNeedsOf(AppConfig cfg) => ServiceNeeds(
      servers: cfg.notificationsEnabled && cfg.servers.any((s) => s.active),
      device: cfg.activeDevice != null,
    );

/// UI-side control of the background service. The service runs exactly when
/// something needs it (see [serviceNeedsOf]); its persistent notification goes
/// away with it.
class ServiceControl {
  /// The types the running service was started with (saved data): Android fixes
  /// them at the start.
  static const _typesKey = 'service_types';

  static final _log = Log('svc-ui');

  static void _init(AppLocalizations l10n) {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'connection',
        channelName: l10n.channelConnection,
        channelDescription: l10n.channelConnectionDescription,
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        // Heartbeat for retries of a failed catch-up; the socket's own timers
        // do the liveness work.
        eventAction: ForegroundTaskEventAction.repeat(60000),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        // 4.1: a wake lock does not help and got the app killed on Samsung.
        allowWakeLock: false,
        allowWifiLock: false,
      ),
    );
  }

  static Future<bool> get isRunning => FlutterForegroundTask.isRunningService;

  /// Starts or stops the service to match [wanted].
  /// [userSwitchedOn]: the user just turned notifications on; the time they
  /// were off is not caught up.
  static Future<void> apply({
    required ServiceNeeds needs,
    required AppLocalizations l10n,
    bool userSwitchedOn = false,
  }) {
    // One at a time: a change of the types stops and starts the service.
    final next = _last.then((_) => _apply(needs: needs, l10n: l10n, userSwitchedOn: userSwitchedOn));
    _last = next.catchError((Object e) => _log.i('apply_failed', {'err': e.runtimeType}));
    return next;
  }

  static Future<void> _last = Future.value();

  /// Told to stop by this UI since the last start.
  static bool _stopped = false;

  static Future<void> _apply({
    required ServiceNeeds needs,
    required AppLocalizations l10n,
    required bool userSwitchedOn,
  }) async {
    final wanted = needs.any;
    var running = await isRunning;
    if (wanted && running) {
      // Nothing saved: started by a build that had servers only.
      final types = await FlutterForegroundTask.getData<String>(key: _typesKey) ?? const ServiceNeeds(servers: true).types;
      // One type too many does no harm, and a service started from the background is
      // refused: the radio would be lost for a server that is gone.
      if (!types.split('+').toSet().containsAll(needs.types.split('+'))) {
        await FlutterForegroundTask.stopService();
        _stopped = true;
        running = false;
        _log.i('types_changed', {'to': needs.types});
      }
    }
    // Also for a service that already runs for a radio.
    if (wanted && userSwitchedOn) {
      await FlutterForegroundTask.saveData(key: ServiceMsg.freshStartKey, value: true);
    }
    if (wanted && !running) {
      // The old one may still be closing a radio; two would fight over it. One that
      // the system killed says nothing more, and holds nothing.
      _stopped ? await ServiceBridge.instance.radiosClosed() : ServiceBridge.instance.heldRadios.clear();
      _stopped = false;
      _init(l10n);
      await FlutterForegroundTask.saveData(key: _typesKey, value: needs.types);
      final r = await FlutterForegroundTask.startService(
        serviceId: 4201,
        serviceTypes: [
          if (needs.device) ForegroundServiceTypes.connectedDevice,
          if (needs.servers) ForegroundServiceTypes.remoteMessaging,
        ],
        notificationTitle: l10n.appTitle,
        notificationText: l10n.serviceStarting,
        notificationIcon: const NotificationIcon(metaDataName: 'it.wojtaszek.mcapp.SERVICE_ICON'),
        callback: serviceEntryPoint,
      );
      _log.i('start', {'result': r.runtimeType});
    } else if (!wanted && running) {
      final r = await FlutterForegroundTask.stopService();
      _stopped = true;
      _log.i('stop', {'result': r.runtimeType});
    } else if (wanted && running) {
      FlutterForegroundTask.sendDataToTask(ServiceMsg.reload);
    }
  }

  /// Android 13+: the user must allow notifications.
  static Future<bool> ensureNotificationPermission() async {
    var p = await FlutterForegroundTask.checkNotificationPermission();
    if (p != NotificationPermission.granted) {
      p = await FlutterForegroundTask.requestNotificationPermission();
    }
    return p == NotificationPermission.granted;
  }

  static Future<bool> get isBatteryExempt =>
      FlutterForegroundTask.isIgnoringBatteryOptimizations;

  /// Opens the system list of battery optimisation exceptions, where the user
  /// picks mc-app. The direct request dialog
  /// (ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS) is not used: it needs the
  /// REQUEST_IGNORE_BATTERY_OPTIMIZATIONS permission, which Google Play reviews
  /// against its acceptable use cases; the settings list needs no permission
  /// (decided with Marek, stage 4.2). Switching routes is this one function.
  static Future<void> openBatterySettings() async {
    await FlutterForegroundTask.openIgnoreBatteryOptimizationSettings();
  }
}
