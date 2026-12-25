import 'dart:async';

import 'package:mc_api/mc_api.dart';

import '../../core/log.dart';
import '../realtime/ws_client.dart';
import 'notify_inbox.dart';
import 'service_link.dart';

/// The service's connection to one server: the socket feeds the inbox.
class ServerLink extends WsListener implements ServiceLink {
  ServerLink({
    required this.serverId,
    required this.inbox,
    required WsClient Function(ServerLink listener) buildClient,
    this.onSyncHint,
    this.onAuthRevoked,
    this.onStateChanged,
    this.onRead,
    this.onLogRestart,
    this.onLiveAgain,
  }) {
    client = buildClient(this);
  }

  final String serverId;
  final NotifyInbox inbox;
  late final WsClient client;

  /// Something changed on the server: the UI (if open) should pull /sync.
  final void Function(String serverId)? onSyncHint;
  final void Function(String serverId)? onAuthRevoked;
  final void Function()? onStateChanged;

  /// A conversation was read (here or on another device): its alerts go.
  final void Function(String serverId, String conversation)? onRead;

  /// The server's log restarted: read state may have changed unseen.
  final void Function(String serverId)? onLogRestart;

  /// Notify mode is live again after a (re)connect: read markers may have
  /// moved meanwhile, and the socket does not say so.
  final void Function(String serverId)? onLiveAgain;
  final _log = Log('link');

  /// Frames are handled one after another (an alert is stored before the
  /// cursor moves past it, and before caught_up), in arrival order.
  Future<void> _chain = Future.value();
  void _inOrder(Future<void> Function() f) {
    _chain = _chain.then((_) => f()).catchError((Object e) {
      _log.i('frame_failed', {'err': e.runtimeType});
    });
  }

  /// Done when every frame so far is handled (tests).
  Future<void> get idle => _chain;

  WsState get state => client.state;

  @override
  String get id => serverId;
  @override
  String get stateName => state.name;
  @override
  bool get isLive => state == WsState.live;
  @override
  void setNetworkAvailable(bool up) => client.setNetworkAvailable(up);
  @override
  void reconnectNow() => client.reconnectNow();

  /// Retries an owed catch-up that failed earlier.
  @override
  void heartbeat() {
    if (isLive && inbox.pendingSince != null) inbox.catchUp();
  }

  @override
  void onState(WsState state) {
    _log.i('state', {'server': serverId.substring(0, 8), 'state': state.name});
    if (state == WsState.authRevoked) onAuthRevoked?.call(serverId);
    onStateChanged?.call();
  }

  @override
  void onEvent(Map<String, dynamic> event, String cursor, {required bool replay}) {
    inbox.onCursor(cursor);
    final type = event['type'];
    if (type == 'message.added' || type == 'read_marker.moved') {
      _log.i('event', {'type': type, 'replay': replay});
    }
    final conv = event['conversation'];
    if (event['type'] == 'read_marker.moved' && conv is String) {
      onRead?.call(serverId, conv);
    }
    if (!replay) onSyncHint?.call(serverId);
  }

  @override
  void onResync(String cursor, String? reason, String? radio) {
    _inOrder(() async => inbox.onCursor(cursor));
    onSyncHint?.call(serverId);
    onLogRestart?.call(serverId);
  }

  @override
  void onCaughtUp(String cursor) {
    _log.i('caught_up', {
      'server': serverId.substring(0, 8),
      'notify': client.notifyActive,
      'ping': client.effectivePingInterval,
    });
    if (client.notifyActive) {
      final from = client.resumedFrom;
      _inOrder(() => inbox.onLiveNotify(cursor, from));
      onLiveAgain?.call(serverId);
    } else {
      _inOrder(() async => unawaited(inbox.onLive(cursor)));
    }
    onSyncHint?.call(serverId);
  }

  @override
  void onNotifyCursor(String cursor) => _inOrder(() async => inbox.onCursor(cursor));

  @override
  void onNotify(Map<String, dynamic> notify, {required bool replay}) {
    final NotifyFrame frame;
    try {
      frame = NotifyFrame.fromJson(notify);
    } catch (_) {
      _log.i('notify_undecodable');
      return;
    }
    _log.i('notify', {'reason': frame.reason.value, 'replay': replay});
    final c = frame.cursor;
    // The cursor moves past the alert only once it was handled: a kill in
    // between resumes before it (shown once thanks to the seen ids).
    _inOrder(() async {
      await inbox.handle(frame, live: !replay);
      if (c != null) inbox.onCursor(c);
    });
    // Notify mode sends no events: an alert is the one sign that data changed.
    if (!replay) onSyncHint?.call(serverId);
  }

  @override
  void onLinkLost({required int? code}) {
    _log.i('lost', {'server': serverId.substring(0, 8), 'code': code});
    _inOrder(inbox.onLinkLost);
  }

  @override
  void onCatchUpNeeded(int code) => onSyncHint?.call(serverId);

  @override
  void start() => client.start();

  @override
  Future<void> stop() async {
    await client.stop();
    // Let the alerts already received finish (shown and recorded) first.
    try {
      await _chain.timeout(const Duration(seconds: 8));
    } catch (_) {}
    await inbox.dispose();
  }
}
