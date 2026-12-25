// The UI isolate's side of message notifications: taps (also the one that
// started the app), removing a conversation's notification when it is
// opened, and telling the service which conversation is on screen (no alert
// for it).
import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/log.dart';
import 'alert_poster.dart';
import 'service_handler.dart';

class NotificationUi {
  NotificationUi._();
  static final instance = NotificationUi._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<(String, String?)>.broadcast();
  final _log = Log('notif-ui');
  bool _ready = false;
  String? _visible;

  /// The notification that started the app (cold start), once; null if none.
  (String, String?)? launchTap;

  /// Taps while the app runs.
  Stream<(String, String?)> get taps => _taps.stream;

  Future<void> init() async {
    if (_ready) return;
    _ready = true;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
        onDidReceiveNotificationResponse: (r) {
          final t = parseNotificationPayload(r.payload);
          _log.i('tap', {'conv': t?.$2 != null});
          if (t != null) _taps.add(t);
        },
      );
      final d = await _plugin.getNotificationAppLaunchDetails();
      if (d?.didNotificationLaunchApp ?? false) {
        launchTap = parseNotificationPayload(d!.notificationResponse?.payload);
        _log.i('launch_tap', {'conv': launchTap?.$2 != null});
      }
    } catch (e) {
      _log.i('init_failed', {'err': e.runtimeType});
    }
  }

  /// Takes the launch tap (so it is handled once).
  (String, String?)? takeLaunchTap() {
    final t = launchTap;
    launchTap = null;
    return t;
  }

  Future<void> cancelConversation(String serverId, String conversation) async {
    try {
      for (final c in alertPlaces(serverId, conversation)) {
        await _plugin.cancel(id: notificationIdFor(serverId, c));
      }
    } catch (_) {}
  }

  /// Read, muted or gone without being opened: the service also forgets the
  /// lines its notification showed.
  void conversationQuiet(String serverId, String conversation) {
    unawaited(cancelConversation(serverId, conversation));
    FlutterForegroundTask.sendDataToTask({ServiceMsg.read: notificationPayload(serverId, conversation)});
  }

  /// The conversation on screen ([serverId] null: none). The service shows
  /// no alert for it; the read marker moves instead.
  void setVisible(String? serverId, [String? conversation]) {
    final v = serverId == null ? null : notificationPayload(serverId, conversation);
    if (v == _visible) return;
    _visible = v;
    resendVisible();
  }

  /// Clears the visible conversation only if it is still this one (a page
  /// being disposed after another took over must not clear the other).
  void clearVisible(String serverId, String conversation) {
    if (_visible == notificationPayload(serverId, conversation)) setVisible(null);
  }

  /// Tells the service again (it started or restarted and lost it).
  void resendVisible() {
    FlutterForegroundTask.sendDataToTask({ServiceMsg.visible: _visible ?? ''});
  }
}
