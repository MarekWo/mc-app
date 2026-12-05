import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../../core/log.dart';
import '../../l10n/app_localizations.dart';
import 'service_handler.dart';

/// UI-side control of the background service. The service runs exactly when
/// the in-app notifications switch is on and at least one server is paired;
/// its persistent notification goes away with it.
class ServiceControl {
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
    required bool wanted,
    required AppLocalizations l10n,
    bool userSwitchedOn = false,
  }) async {
    final running = await isRunning;
    if (wanted && !running) {
      _init(l10n);
      if (userSwitchedOn) {
        await FlutterForegroundTask.saveData(key: ServiceMsg.freshStartKey, value: true);
      }
      final r = await FlutterForegroundTask.startService(
        serviceId: 4201,
        serviceTypes: [ForegroundServiceTypes.remoteMessaging],
        notificationTitle: l10n.appTitle,
        notificationText: l10n.serviceStarting,
        notificationIcon: const NotificationIcon(metaDataName: 'it.wojtaszek.mcapp.SERVICE_ICON'),
        callback: serviceEntryPoint,
      );
      _log.i('start', {'result': r.runtimeType});
    } else if (!wanted && running) {
      final r = await FlutterForegroundTask.stopService();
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
