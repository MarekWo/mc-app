import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mc_api/mc_api.dart';

import '../../core/log.dart';
import '../../l10n/app_localizations.dart';

/// Shows message alerts as Android notifications, one per conversation (a
/// newer alert of the same conversation replaces the older one).
abstract interface class AlertPoster {
  Future<void> show(String serverId, String serverName, NotifyFrame frame,
      {required bool live});
}

class LocalAlertPoster implements AlertPoster {
  LocalAlertPoster._(this._plugin, this._l10n);

  static const channelSound = 'messages';
  static const channelSilent = 'messages_silent';

  final FlutterLocalNotificationsPlugin _plugin;
  final AppLocalizations _l10n;
  final _log = Log('alerts');

  static Future<LocalAlertPoster> create(AppLocalizations l10n) async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(AndroidNotificationChannel(
      channelSound,
      l10n.channelMessages,
      importance: Importance.high,
    ));
    await android?.createNotificationChannel(AndroidNotificationChannel(
      channelSilent,
      l10n.channelMessagesSilent,
      importance: Importance.defaultImportance,
      playSound: false,
      enableVibration: false,
    ));
    return LocalAlertPoster._(plugin, l10n);
  }

  /// Stable notification id of a conversation on a server.
  static int idFor(String serverId, String? conversation) =>
      Object.hash(serverId, conversation ?? '') & 0x7fffffff;

  @override
  Future<void> show(String serverId, String serverName, NotifyFrame frame,
      {required bool live}) async {
    final channel = frame.sound ? channelSound : channelSilent;
    try {
      await _plugin.show(
        id: idFor(serverId, frame.conversation),
        title: frame.title,
        body: frame.preview,
        payload: '$serverId|${frame.conversation ?? ''}',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel,
            frame.sound ? _l10n.channelMessages : _l10n.channelMessagesSilent,
            category: AndroidNotificationCategory.message,
            groupKey: 'server.$serverId',
            subText: serverName,
            when: frame.ts == null ? null : frame.ts! * 1000,
            showWhen: frame.ts != null,
            onlyAlertOnce: !live,
          ),
        ),
      );
    } catch (e) {
      _log.i('post_failed', {'err': e.runtimeType});
    }
  }
}
