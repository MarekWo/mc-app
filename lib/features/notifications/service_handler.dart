// The foreground-service isolate (flutter_foreground_task, service type
// remoteMessaging). It runs while the in-app notifications switch is on, also
// with no UI (started at boot). It holds one socket per paired server and
// shows alerts; the UI isolate does the data sync (see RealtimeHints).
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/log.dart';
import '../../core/net/http.dart';
import '../../core/storage/config_store.dart';
import '../../core/storage/secret_store.dart';
import '../../l10n/app_localizations.dart';
import '../realtime/ws_client.dart';
import 'alert_poster.dart';
import 'notify_db.dart';
import 'notify_inbox.dart';
import 'server_link.dart';

@pragma('vm:entry-point')
void serviceEntryPoint() {
  FlutterForegroundTask.setTaskHandler(McTaskHandler());
}

/// Messages between the UI and the service isolate.
abstract final class ServiceMsg {
  /// UI -> service: the config changed (servers, switch).
  static const reload = 'reload';

  /// UI -> service: connect every link now.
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
}

class McTaskHandler extends TaskHandler {
  final _log = Log('svc');
  final _links = <String, ServerLink>{};
  final _linkKeys = <String, int>{};
  final _secrets = SecureSecretStore();
  late ConfigStore _config;
  late NotifyDb _db;
  late AlertPoster _poster;
  late AppLocalizations _l10n;
  StreamSubscription<List<ConnectivityResult>>? _net;
  bool _networkUp = true;
  bool _freshStart = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _log.i('start', {'starter': starter.name});
    final dir = await getApplicationSupportDirectory();
    _config = ConfigStore(dir);
    _db = NotifyDb.open(dir);
    _l10n = lookupAppLocalizations(_deviceLocale());
    _poster = await LocalAlertPoster.create(_l10n);
    _networkUp = _isUp(await Connectivity().checkConnectivity());
    _net = Connectivity().onConnectivityChanged.listen((r) {
      final up = _isUp(r);
      if (up == _networkUp) return;
      _networkUp = up;
      _log.i('network', {'up': up});
      for (final l in _links.values) {
        l.client.setNetworkAvailable(up);
      }
      _updateNotice();
    });
    _freshStart = (await FlutterForegroundTask.getData<bool>(key: ServiceMsg.freshStartKey)) ?? false;
    await FlutterForegroundTask.removeData(key: ServiceMsg.freshStartKey);
    _log.i('start_state', {'fresh': _freshStart});
    await _reload();
    _freshStart = false;
  }

  static bool _isUp(List<ConnectivityResult> r) =>
      r.any((c) => c != ConnectivityResult.none);

  static Locale _deviceLocale() {
    final lang = Platform.localeName.split(RegExp('[_-]')).first;
    return AppLocalizations.supportedLocales.firstWhere(
      (l) => l.languageCode == lang,
      orElse: () => const Locale('en'),
    );
  }

  Future<void> _reload() async {
    final cfg = await _config.load();
    final wanted = {
      for (final s in cfg.servers)
        if (!s.authRevoked) s.id: s,
    };
    for (final id in _links.keys.toList()) {
      if (!wanted.containsKey(id)) {
        await _links.remove(id)!.stop();
        _linkKeys.remove(id);
      }
    }
    for (final s in wanted.values) {
      final secrets = await _secrets.read(s.id);
      final token = secrets.token;
      // A re-paired server (new token, address or proxy login) gets a new link.
      final key = Object.hash(token, s.baseUrl, s.proxyUser, secrets.proxyPassword);
      if (_links.containsKey(s.id)) {
        if (_linkKeys[s.id] == key) continue;
        await _links.remove(s.id)!.stop();
      }
      if (token == null) continue;
      _linkKeys[s.id] = key;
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
        post: (frame, {required live}) => _poster.show(s.id, s.name, frame, live: live),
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
        ),
        onSyncHint: (id) => FlutterForegroundTask.sendDataToMain({ServiceMsg.hint: id}),
        onAuthRevoked: (id) => FlutterForegroundTask.sendDataToMain({ServiceMsg.revoked: id}),
        onStateChanged: _updateNotice,
      );
      link.client.setNetworkAvailable(_networkUp);
      _links[s.id] = link;
      link.start();
    }
    _updateNotice();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // A heartbeat: retry an owed catch-up that failed earlier.
    for (final l in _links.values) {
      if (l.state == WsState.live && l.inbox.pendingSince != null) {
        l.inbox.catchUp();
      }
    }
  }

  @override
  void onReceiveData(Object data) {
    if (data == ServiceMsg.reload) {
      _reload();
    } else if (data == ServiceMsg.queryLinks) {
      _sendLinks();
    } else if (data == ServiceMsg.reconnect) {
      for (final l in _links.values) {
        l.client.reconnectNow();
      }
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    _log.i('destroy', {'timeout': isTimeout});
    await _net?.cancel();
    for (final l in _links.values) {
      await l.stop();
    }
    _links.clear();
    await _db.close();
  }

  String? _lastNotice;

  void _sendLinks() => FlutterForegroundTask.sendDataToMain({
        ServiceMsg.links: {for (final e in _links.entries) e.key: e.value.state.name},
      });

  void _updateNotice() {
    final total = _links.length;
    final live = _links.values.where((l) => l.state == WsState.live).length;
    final String text;
    if (total == 0) {
      text = _l10n.serviceNoServers;
    } else if (!_networkUp) {
      text = _l10n.serviceNoNetwork;
    } else if (live == total) {
      text = _l10n.serviceConnected(live);
    } else {
      text = _l10n.serviceConnecting(live, total);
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
