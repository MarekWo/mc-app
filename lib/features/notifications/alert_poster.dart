import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mc_api/mc_api.dart' hide Message;

import '../../core/log.dart';
import '../../l10n/app_localizations.dart';
import 'notify_db.dart';

/// Shows message alerts as Android notifications: one per conversation, with
/// its newest messages inside (MessagingStyle), removed when the
/// conversation is read anywhere.
abstract interface class AlertPoster {
  Future<void> show(String serverId, String serverName, NotifyFrame frame,
      {required bool live});

  /// The conversation was read (here or on another device): remove its
  /// notification and forget its lines.
  Future<void> clear(String serverId, String conversation);

  /// The server was removed or re-paired: remove all of its notifications.
  Future<void> clearServer(String serverId);

  /// Conversations of [serverId] with a notification shown.
  Future<List<String>> shownConversations(String serverId);

  /// Drops the lines of [conversation] read elsewhere (up to [readTs], unix
  /// seconds) before a new alert joins them.
  Future<void> dropRead(String serverId, String conversation, int readTs);
}

/// Notification id of a conversation on a server. Deterministic across
/// isolates and runs (FNV-1a), unlike Object.hash: the UI cancels by it and a
/// restarted service replaces its own notifications.
int notificationIdFor(String serverId, String? conversation) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode('$serverId|${conversation ?? ''}')) {
    h ^= b;
    h = (h * 0x01000193) & 0xffffffff;
  }
  // Keep clear of the foreground service's notification id (4201) range.
  return (h & 0x7fffffff) | 0x10000;
}

/// The payload of a message notification: `serverId|conversation`.
String notificationPayload(String serverId, String? conversation) =>
    '$serverId|${conversation ?? ''}';

/// The server and conversation a tapped notification names, or null.
(String, String?)? parseNotificationPayload(String? payload) {
  if (payload == null) return null;
  final i = payload.indexOf('|');
  if (i <= 0) return null;
  final conv = payload.substring(i + 1);
  return (payload.substring(0, i), conv.isEmpty ? null : conv);
}

class LocalAlertPoster implements AlertPoster {
  LocalAlertPoster._(this._plugin, this._l10n, this._db);

  // Sound per channel type is left to Android: two channels, the user picks
  // the sound of each in the system settings (Marek, stage 4.3).
  static const channelSound = 'messages';
  static const channelSilent = 'messages_silent';

  final FlutterLocalNotificationsPlugin _plugin;
  final AppLocalizations _l10n;
  final NotifyDb _db;
  final _log = Log('alerts');

  static Future<LocalAlertPoster> create(AppLocalizations l10n, NotifyDb db) async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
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
    return LocalAlertPoster._(plugin, l10n, db);
  }

  @override
  Future<void> show(String serverId, String serverName, NotifyFrame frame,
      {required bool live}) async {
    final conv = frame.conversation;
    final channel = frame.sound ? channelSound : channelSilent;
    final tsMs = (frame.ts ?? DateTime.now().millisecondsSinceEpoch ~/ 1000) * 1000;
    try {
      StyleInformation? style;
      if (conv != null) {
        final lines = await _db.addRecent(RecentAlertRow(
          serverId: serverId,
          conversation: conv,
          messageId: frame.message,
          sender: frame.sender,
          body: frame.preview,
          ts: tsMs,
        ));
        final group = frame.reason != NotifyFrameReasonEnum.dm;
        style = MessagingStyleInformation(
          Person(name: _l10n.you),
          conversationTitle: group ? frame.title : null,
          groupConversation: group,
          messages: [
            for (final l in lines)
              Message(
                l.body,
                DateTime.fromMillisecondsSinceEpoch(l.ts),
                Person(name: l.sender.isEmpty ? _l10n.unknownSender : l.sender, key: l.sender),
              ),
          ],
        );
      }
      await _plugin.show(
        id: notificationIdFor(serverId, conv),
        title: frame.title,
        body: frame.preview,
        payload: notificationPayload(serverId, conv),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel,
            frame.sound ? _l10n.channelMessages : _l10n.channelMessagesSilent,
            category: AndroidNotificationCategory.message,
            styleInformation: style,
            groupKey: 'server.$serverId',
            subText: serverName,
            when: tsMs,
            showWhen: true,
            autoCancel: true,
            onlyAlertOnce: !live,
          ),
        ),
      );
    } catch (e) {
      _log.i('post_failed', {'err': e.runtimeType});
    }
  }

  @override
  Future<void> clear(String serverId, String conversation) async {
    try {
      await _db.clearRecent(serverId, conversation);
      await _plugin.cancel(id: notificationIdFor(serverId, conversation));
    } catch (e) {
      _log.i('clear_failed', {'err': e.runtimeType});
    }
  }

  @override
  Future<void> dropRead(String serverId, String conversation, int readTs) async {
    try {
      await _db.dropReadRecent(serverId, conversation, readTs * 1000);
    } catch (e) {
      _log.i('drop_read_failed', {'err': e.runtimeType});
    }
  }

  @override
  Future<List<String>> shownConversations(String serverId) =>
      (_db.selectOnly(_db.recentAlerts, distinct: true)
            ..addColumns([_db.recentAlerts.conversation])
            ..where(_db.recentAlerts.serverId.equals(serverId)))
          .map((r) => r.read(_db.recentAlerts.conversation)!)
          .get();

  @override
  Future<void> clearServer(String serverId) async {
    try {
      final rows = await shownConversations(serverId);
      for (final c in rows) {
        await _plugin.cancel(id: notificationIdFor(serverId, c));
      }
      await _db.clearRecentOfServer(serverId);
    } catch (e) {
      _log.i('clear_failed', {'err': e.runtimeType});
    }
  }
}
