// One server as the UI sees it: its MeshBackend plus whatever tells it to
// pull /sync. While the app is in the foreground the UI has its own (full)
// socket. The notifications service holds a separate notify-only socket
// (stage 4.4); it hints only when an alert came (or, on a server without
// the notify mode, on every event as in 4.3).
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/backend/mesh_backend.dart';
import '../../core/net/http.dart';
import '../../core/session/mesh_session.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../notifications/alert_poster.dart';
import '../notifications/service_bridge.dart';
import '../notifications/service_handler.dart';
import '../realtime/ws_client.dart';
import 'remote_backend.dart';

class ServerSession extends WsListener implements MeshSession {
  ServerSession({
    required this.serverId,
    required this.backend,
    required this.endpoint,
    this.debounce = const Duration(milliseconds: 400),
  });

  final String serverId;
  final RemoteBackend backend;
  final Endpoint endpoint;
  final Duration debounce;

  WsClient? _ws;
  bool _serviceMode = false;
  bool _foreground = true;
  bool _networkUp = true;
  Timer? _debounce;
  final _subs = <StreamSubscription<dynamic>>[];

  @override
  String get id => serverId;
  @override
  MeshBackend get mesh => backend;

  @override
  Future<void> start({required bool serviceMode}) async {
    await backend.start();
    _serviceMode = serviceMode;
    _subs.add(ServiceBridge.instance.hints.where((id) => id == serverId).listen((_) => _hint()));
    _subs.add(ServiceBridge.instance.links.listen(_onServiceLinks));
    _subs.add(Connectivity().onConnectivityChanged.listen((r) {
      final up = r.any((c) => c != ConnectivityResult.none);
      if (up == _networkUp) return;
      _networkUp = up;
      _ws?.setNetworkAvailable(up);
      if (up) _hint();
      if (!up && _ws == null) backend.setLink(LinkState.offline);
    }));
    _applyMode();
    unawaited(backend.refresh());
  }

  /// The notifications switch changed (the service started or stopped).
  @override
  void setServiceMode(bool on) {
    if (on == _serviceMode) return;
    _serviceMode = on;
    _applyMode();
  }

  /// App lifecycle: no own socket while the app is in the background.
  @override
  void setForeground(bool fg) {
    if (fg == _foreground) return;
    _foreground = fg;
    _applyMode();
    if (fg) _hint();
  }

  void _applyMode() {
    final wantOwn = _foreground;
    if (wantOwn && _ws == null) {
      _ws = WsClient(
        uri: endpoint.wsUri,
        headers: endpoint.headers(),
        token: endpoint.token ?? '',
        // Hints only: resume from the head, the sync engine has its own cursor.
        cursor: () => null,
        listener: this,
      )..setNetworkAvailable(_networkUp);
      _ws!.start();
    } else if (!wantOwn && _ws != null) {
      unawaited(_ws!.stop());
      _ws = null;
    }
    if (_serviceMode && _ws == null) {
      // Show what the service knows now, and ask it for a fresh report (it
      // only reports on changes, so a UI that attaches later would otherwise
      // show "offline" while the service is live).
      _onServiceLinks(ServiceBridge.instance.lastLinks);
      ServiceBridge.instance.queryLinks();
    }
  }

  void _onServiceLinks(Map<String, String> links) {
    if (!_serviceMode || _ws != null) return;
    final s = links[serverId];
    if (s == null) return; // not reported yet: keep what is shown
    backend.setLink(switch (s) {
      'live' => LinkState.live,
      'authRevoked' => LinkState.authRevoked,
      _ => LinkState.connecting,
    });
  }

  void _hint() {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => backend.refresh());
  }

  // ---- own socket (WsListener)

  @override
  void onState(WsState state) {
    backend.setLink(switch (state) {
      WsState.live => LinkState.live,
      WsState.authRevoked => LinkState.authRevoked,
      WsState.connecting || WsState.replaying => LinkState.connecting,
      _ => _networkUp ? LinkState.connecting : LinkState.offline,
    });
  }

  @override
  void onEvent(Map<String, dynamic> event, String cursor, {required bool replay}) {
    _hint();
    // The service's notify socket does not see read markers: pass them on so
    // an alert read elsewhere goes away.
    final conv = event['conversation'];
    if (_serviceMode && !replay && event['type'] == 'read_marker.moved' && conv is String) {
      FlutterForegroundTask.sendDataToTask(
          {ServiceMsg.read: notificationPayload(serverId, conv)});
    }
  }

  @override
  void onCaughtUp(String cursor) => _hint();

  @override
  void onResync(String cursor, String? reason, String? radio) => _hint();

  @override
  void onCatchUpNeeded(int code) => _hint();

  @override
  void onOperation(String event, Map<String, dynamic> operation) {
    if (event == 'operation.progress') backend.operationProgress(operation);
  }

  @override
  Future<void> dispose() async {
    _debounce?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    await _ws?.stop();
    await backend.dispose();
  }
}
