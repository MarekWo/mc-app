// The foreground-service isolate (flutter_foreground_task, service types
// remoteMessaging and, for a radio, connectedDevice). It runs while the in-app
// notifications switch is on or a radio is connected, also with no UI (started
// at boot). It holds one socket per paired server and the link to the radio
// (DeviceLink), and shows alerts; the UI isolate does the data sync with its own socket while
// it is in the foreground (ServerSession).
//
// The socket asks for the notify-only stream (api_revision 3): alerts with
// their own cursor, no sync events, a server ping every [serverPing] s. A
// server without the mode streams everything (the 4.3 behaviour).
import 'dart:async';
import 'dart:io' show Directory;
import 'dart:math' show min;
import 'dart:ui' show Locale;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:mc_api/mc_api.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/app_language.dart';
import '../../core/diag_log.dart';
import '../../core/log.dart';
import '../../core/net/http.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/secret_store.dart';
import '../../l10n/app_localizations.dart';
import '../direct/db/radio_db.dart';
import '../direct/device_config.dart';
import '../direct/device_link.dart';
import '../direct/device_secrets.dart';
import '../direct/engine/engine_port.dart';
import '../direct/platform_wake.dart';
import '../direct/service_ports.dart';
import '../direct/settings_library.dart';
import '../realtime/ws_client.dart';
import '../servers/server_config.dart';
import 'alert_poster.dart';
import 'notify_db.dart';
import 'notify_inbox.dart';
import 'notify_switch.dart';
import 'server_link.dart';
import 'service_link.dart';

@pragma('vm:entry-point')
void serviceEntryPoint() {
  FlutterForegroundTask.setTaskHandler(McTaskHandler());
}

/// Messages between the UI and the service isolate.
abstract final class ServiceMsg {
  /// UI -> service: the config changed (servers, switch).
  static const reload = 'reload';

  /// UI -> service (saved data): the phone's language as the UI sees it, for
  /// the "System" language: the service's engine has no activity and may
  /// not see a change of it.
  static const systemLocaleKey = 'systemLocale';

  /// UI -> service: {'release': id}: the radio was switched off; say when its
  /// link and its database are closed.
  static const release = 'release';

  /// service -> UI: {'released': id}: closed, see [release].
  static const released = 'released';

  /// UI -> service: connect every link now, or {'reconnect': id} that one.
  static const reconnect = 'reconnect';

  /// service -> UI: {'hint': serverId}: pull /sync.
  static const hint = 'hint';

  /// service -> UI: {'revoked': serverId}: the token was refused.
  static const revoked = 'revoked';

  /// service -> UI: {'links': {serverId: state name}}.
  static const links = 'links';

  /// Stored by the UI right before it starts the service because the user
  /// switched notifications on (see NotifyInbox.init owesNothing).
  static const freshStartKey = 'fresh_start';

  /// UI -> service: send the link states now (the UI just attached).
  static const queryLinks = 'query_links';

  /// UI -> service: {'visible': 'serverId|conversation'} on screen now,
  /// '' when none. No alert is shown for it.
  static const visible = 'visible';

  /// UI -> service: {'read': 'serverId|conversation'}: read on some client
  /// (the UI's own socket saw read_marker.moved). Its alert goes.
  static const read = 'read';
}

/// Seconds between the server's protocol pings on the notify socket. Below
/// 60 s, nginx's default idle timeout (T34): the server's ping (and the pong
/// dart:io sends at once) keeps the tunnel open even when Doze delays the
/// app's own ping timer.
const serverPing = 50;

class McTaskHandler extends TaskHandler {
  final _log = Log('svc');
  late final _links = ServiceLinks(onClosed: (l) {
    if (l is DeviceLink) FlutterForegroundTask.sendDataToMain({ServiceMsg.released: l.id});
  });
  final _linkKeys = <String, int>{};
  final _secrets = SecureSecretStore();
  final _enginePort = ServiceEnginePort();
  late final EngineHost _engines;

  /// Alerts are wanted (the switch in Settings).
  bool _notify = false;

  /// Servers and radios without alerts (B15). Their links stay and their alerts
  /// count as handled, so nothing is caught up when they are switched on again.
  Set<String> _muted = const {};
  late Directory _dir;
  late ConfigStore _config;
  final _names = <String, String>{};
  late NotifyDb _db;
  late AlertPoster _poster;
  late AppLocalizations _l10n;

  /// The locale the texts above are in (T15): the app's language setting,
  /// for "System" the phone's as the UI last told it.
  Locale? _locale;

  Future<Locale> _wantedLocale(String language) async =>
      serviceLocaleOf(language, systemLocale: await FlutterForegroundTask.getData<String>(key: ServiceMsg.systemLocaleKey));
  StreamSubscription<List<ConnectivityResult>>? _net;
  bool _networkUp = true, _onWifi = true;
  bool _freshStart = false;
  String _visible = '';
  final _lastReconcile = <String, DateTime>{};

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    final dir = await getApplicationSupportDirectory();
    _dir = dir;
    _engines = EngineHost(_enginePort);
    _config = ConfigStore(dir);
    await applyDiagnosticLog((await _config.load()).diagnosticLog, 'svc');
    _log.i('start', {'starter': starter.name});
    _db = NotifyDb.open(dir);
    _locale = await _wantedLocale((await _config.load()).language);
    _l10n = lookupAppLocalizations(_locale!);
    _poster = await LocalAlertPoster.create(_l10n, _db);
    final net = await Connectivity().checkConnectivity();
    _networkUp = _isUp(net);
    _onWifi = _isWifi(net);
    _net = Connectivity().onConnectivityChanged.listen((r) {
      if (_isUp(r)) {
        final wasOnWifi = _onWifi;
        _onWifi = _isWifi(r);
        for (final l in _links.values.whereType<DeviceLink>()) {
          l.setOnWifi(_onWifi);
          // A radio in the home network can be reached now.
          if (_onWifi && !wasOnWifi && _networkUp) l.setNetworkAvailable(true);
        }
      }
      final up = _isUp(r);
      if (up == _networkUp) return;
      _networkUp = up;
      _log.i('network', {'up': up});
      for (final l in _links.values) {
        l.setNetworkAvailable(up);
      }
      _updateNotice();
    });
    _started = true;
    await _reload();
  }

  static bool _isUp(List<ConnectivityResult> r) =>
      r.any((c) => c != ConnectivityResult.none);

  /// A VPN is named together with what it runs over.
  static bool _isWifi(List<ConnectivityResult> r) =>
      r.contains(ConnectivityResult.wifi) || r.contains(ConnectivityResult.ethernet);

  Future<void> _reloads = Future.value();

  /// One reload at a time: two interleaved ones would build two links for
  /// one server, and the newer notify socket would close the older with
  /// 4010 for good.
  Future<void> _reload() async {
    // Asked for while the service is still starting: [onStart] does it.
    if (!_started) return;
    final next = _reloads.then((_) => _doReload());
    _reloads = next.catchError((Object e) => _log.i('reload_failed', {'err': e.runtimeType}));
    await next;
  }

  bool _started = false;

  Future<void> _doReload() async {
    final cfg = await _config.load();
    await applyDiagnosticLog(cfg.diagnosticLog, 'svc');
    final locale = await _wantedLocale(cfg.language);
    if (locale != _locale) {
      // New texts for the alerts, the channel names and the notice.
      _locale = locale;
      _l10n = lookupAppLocalizations(locale);
      _poster = await LocalAlertPoster.create(_l10n, _db);
      _log.i('language', {'lang': locale.languageCode});
      _updateNotice();
    }
    _notify = cfg.notificationsEnabled;
    final newlyMuted = cfg.mutedIds.difference(_muted);
    _muted = cfg.mutedIds;
    for (final id in newlyMuted) {
      await _poster.clearServer(id);
    }
    // The service may run for a radio alone: servers only with alerts on.
    final wanted = {
      if (_notify)
        for (final s in cfg.servers)
          if (s.active) s.id: s,
    };
    final device = cfg.activeDevice;
    // A renamed server keeps its link: its alerts read the name from here.
    _names
      ..clear()
      ..addAll({for (final s in cfg.servers) s.id: s.name, for (final d in cfg.devices) d.id: d.name});
    for (final id in _links.ids.toList()) {
      if (!wanted.containsKey(id) && id != device?.id) {
        await _links.close(id);
        _linkKeys.remove(id);
        await _poster.clearServer(id);
      }
    }
    if (!_tidied) {
      _tidied = true;
      await _poster.keepOnly({for (final s in cfg.servers) s.id, for (final d in cfg.devices) d.id});
    }
    // The radio first, and no server in the way of another.
    if (device != null) await _reloadDevice(device);
    _failed = false;
    if (wanted.isNotEmpty && await FlutterForegroundTask.getData<bool>(key: ServiceMsg.freshStartKey) == true) {
      _freshStart = true;
      await FlutterForegroundTask.removeData(key: ServiceMsg.freshStartKey);
      _log.i('switched_on');
    }
    for (final s in wanted.values) {
      try {
        await _reloadServer(s);
      } catch (e) {
        _failed = true; // again at the next minute's event
        _log.i('server_not_set_up', {'server': s.id.substring(0, min(8, s.id.length)), 'err': e.runtimeType});
      }
    }
    if (!_failed) _freshStart = false;
    _updateNotice();
  }

  /// Alerts of what was removed while no service ran are gone.
  bool _tidied = false;

  /// A server could not be set up.
  bool _failed = false;

  Future<void> _reloadServer(ServerConfig s) async {
    final secrets = await _secrets.read(s.id);
    final token = secrets.token;
    // A re-paired server (new token, address or proxy login) gets a new link.
    final key = Object.hash(token, s.baseUrl, s.proxyUser, secrets.proxyPassword);
    if (_links[s.id] != null) {
      if (_linkKeys[s.id] == key) return;
      await _links.close(s.id);
    }
    if (token == null) return;
    _linkKeys[s.id] = key;
    _switchChecked.remove(s.id); // a new link (re-pair) is checked again
    final endpoint = Endpoint(
      baseUrl: s.baseUrl,
      token: token,
      proxyUser: s.proxyUser,
      proxyPassword: secrets.proxyPassword,
    );
    final api = buildApi(endpoint);
    final inbox = NotifyInbox(
      serverId: s.id,
      store: DbNotifyStore(_db),
      fetch: (since) async => (await api
              .getNotificationsApi()
              .listMissedNotifications(since: since, limit: 50))
          .data!,
      post: (alert, {required live}) async {
        if (_muted.contains(s.id)) {
          _log.i('alert_skipped_muted');
          return;
        }
        if (_visible.isNotEmpty && _visible == notificationPayload(s.id, alert.conversation)) {
          _log.i('alert_skipped_visible');
          return;
        }
        // Lines of this conversation read elsewhere since its last alert
        // go first (notify mode sends no read markers).
        final conv = alert.conversation;
        // Live frames only (a catch-up page would pay one request per item),
        // and never let it stop the alert.
        try {
          if (live && conv != null && (await _poster.shownConversations(s.id)).contains(conv)) {
            final c = (await api.getConversationsApi().getConversation(conversationId: conv)
                    .timeout(const Duration(seconds: 3)))
                .data!
                .conversation;
            if (c.readTs > 0) await _poster.dropRead(s.id, conv, c.readTs);
          }
        } catch (e) {
          _log.i('read_ts_failed', {'err': e.runtimeType});
        }
        await _poster.show(s.id, _names[s.id] ?? s.name, alert, live: live);
        // Awake anyway: drop the alerts of conversations read elsewhere
        // (notify mode does not send read markers).
        if (live) _reconcileSoon(s.id, api);
      },
    );
    await inbox.init(owesNothing: _freshStart);
    final link = ServerLink(
      serverId: s.id,
      inbox: inbox,
      buildClient: (l) => WsClient(
        uri: endpoint.wsUri,
        headers: endpoint.headers(),
        token: token,
        cursor: () => l.inbox.resumeCursor,
        listener: l,
        notifyMode: true,
        serverPingInterval: serverPing,
      ),
      onSyncHint: (id) => FlutterForegroundTask.sendDataToMain({ServiceMsg.hint: id}),
      onAuthRevoked: (id) => FlutterForegroundTask.sendDataToMain({ServiceMsg.revoked: id}),
      onStateChanged: _updateNotice,
      onRead: (id, conv) => _poster.clear(id, conv),
      onLogRestart: (id) => _reconcileRead(id, api),
      onLiveAgain: (id) {
        _reconcileSoon(id, api);
        _checkServerSwitch(id, api);
      },
    );
    link.setNetworkAvailable(_networkUp);
    _links.add(link);
  }

  Future<void> _reloadDevice(DeviceConfig d) async {
    final key = d.addresses.first.hashCode;
    if (_links[d.id] != null) {
      if (_linkKeys[d.id] == key) return;
    }
    // Also one that is just being closed.
    await _links.close(d.id);
    _linkKeys[d.id] = key;
    _links.add(DeviceLink(
      device: d,
      db: RadioDb.open(_dir, d.id),
      host: _engines,
      secrets: SecureDeviceSecretStore(),
      wake: PlatformWake(),
      onStateChanged: _updateNotice,
      profiles: SettingsLibrary(_dir).profilesFor,
      library: SettingsLibrary(_dir).load,
      onAlert: (alert, {required live}) async {
        if (!_notify || _muted.contains(d.id)) return;
        if (_visible.isNotEmpty && _visible == notificationPayload(d.id, alert.conversation)) return;
        await _poster.show(d.id, _names[d.id] ?? d.name, alert, live: live);
      },
    )..setOnWifi(_onWifi));
  }

  /// After the reload under way, which may still be about to connect it.
  Future<void> _release(String id) async {
    await _reload();
    if (!_links.holds(id)) FlutterForegroundTask.sendDataToMain({ServiceMsg.released: id});
  }

  final _switchChecked = <String>{};

  /// Once per link after it is live: the server's per-device switch must be
  /// on while this service runs (see notify_switch.dart).
  Future<void> _checkServerSwitch(String serverId, McApi api) async {
    if (!_switchChecked.add(serverId)) return;
    try {
      final fixed = await ensureServerSwitchOn(
        read: () async => (await api.getNotificationsApi().getNotifySettings()).data!.settings.enabled,
        write: (v) async => api.getNotificationsApi().updateNotifySettings(
              notifySettingsUpdate: NotifySettingsUpdate(enabled: v),
            ),
      );
      _log.i('server_switch', {'server': serverId.substring(0, 8), 'was_off': fixed});
    } catch (e) {
      _switchChecked.remove(serverId); // try again at the next live moment
      _log.i('server_switch_failed', {'err': e.runtimeType});
    }
  }

  /// [_reconcileRead] at most once a minute per server.
  void _reconcileSoon(String serverId, McApi api) {
    final now = DateTime.now();
    final last = _lastReconcile[serverId];
    if (last != null && now.difference(last) < const Duration(minutes: 1)) return;
    _lastReconcile[serverId] = now;
    _reconcileRead(serverId, api);
  }

  /// After a resync the read markers may have moved without events: drop
  /// the alerts of conversations with nothing unread.
  Future<void> _reconcileRead(String serverId, McApi api) async {
    try {
      final shown = (await _poster.shownConversations(serverId)).toSet();
      if (shown.isEmpty) return;
      final convs = (await api.getConversationsApi().listConversations()).data!.conversations;
      for (final c in convs) {
        if (c.unreadCount == 0 && shown.contains(c.id)) await _poster.clear(serverId, c.id);
      }
    } catch (e) {
      _log.i('reconcile_failed', {'err': e.runtimeType});
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    if (_failed) _reload();
    for (final l in _links.values) {
      l.heartbeat();
    }
  }

  @override
  void onReceiveData(Object data) {
    if (_enginePort.offer(data)) return;
    if (data is Map && data[ServiceMsg.visible] is String) {
      _visible = data[ServiceMsg.visible] as String;
      final p = parseNotificationPayload(_visible);
      if (p != null && p.$2 != null) _poster.clear(p.$1, p.$2!);
      return;
    }
    if (data is Map && data[ServiceMsg.read] is String) {
      final p = parseNotificationPayload(data[ServiceMsg.read] as String);
      if (p != null && p.$2 != null) _poster.clear(p.$1, p.$2!);
      return;
    }
    if (data is Map && data[ServiceMsg.release] is String) {
      _release(data[ServiceMsg.release] as String);
      return;
    }
    if (data is Map && data[ServiceMsg.reconnect] is String) {
      _links[data[ServiceMsg.reconnect]]?.reconnectNow();
      return;
    }
    if (data == ServiceMsg.reload) {
      _reload();
    } else if (data == ServiceMsg.queryLinks) {
      _sendLinks();
    } else if (data == ServiceMsg.reconnect) {
      for (final l in _links.values) {
        l.reconnectNow();
      }
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    _log.i('destroy', {'timeout': isTimeout});
    await _net?.cancel();
    await _links.closeAll();
    await _engines.dispose();
    await _db.close();
  }

  String? _lastNotice;

  void _sendLinks() => FlutterForegroundTask.sendDataToMain({
        ServiceMsg.links: {for (final l in _links.values) l.id: l.stateName},
      });

  void _updateNotice() {
    final servers = _links.values.where((l) => l is! DeviceLink);
    final radio = _links.values.whereType<DeviceLink>().firstOrNull;
    final total = servers.length;
    final live = servers.where((l) => l.isLive).length;
    String text;
    if (total == 0 && radio != null) {
      text = '';
    } else if (total == 0) {
      text = _l10n.serviceNoServers;
    } else if (!_networkUp) {
      text = _l10n.serviceNoNetwork;
    } else if (live == total) {
      text = _l10n.serviceConnected(live);
    } else {
      text = _l10n.serviceConnecting(live, total);
    }
    if (radio != null) {
      final name = _names[radio.id] ?? '';
      final r = radio.isLive ? _l10n.serviceRadioConnected(name) : _l10n.serviceRadioConnecting(name);
      text = text.isEmpty ? r : '$r · $text';
    }
    _sendLinks();
    if (text == _lastNotice) return;
    _lastNotice = text;
    FlutterForegroundTask.updateService(
      notificationTitle: _l10n.appTitle,
      notificationText: text,
    );
  }
}
