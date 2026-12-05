import 'package:mc_api/mc_api.dart';

import '../../core/log.dart';
import '../realtime/ws_client.dart';
import 'notify_inbox.dart';

/// The service's connection to one server: the socket feeds the inbox.
class ServerLink extends WsListener {
  ServerLink({
    required this.serverId,
    required this.inbox,
    required WsClient Function(ServerLink listener) buildClient,
    this.onSyncHint,
    this.onAuthRevoked,
    this.onStateChanged,
    this.onRead,
    this.onLogRestart,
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
  final _log = Log('link');

  WsState get state => client.state;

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
    inbox.onCursor(cursor);
    onSyncHint?.call(serverId);
    onLogRestart?.call(serverId);
  }

  @override
  void onCaughtUp(String cursor) {
    inbox.onLive(cursor);
    onSyncHint?.call(serverId);
  }

  @override
  void onNotify(Map<String, dynamic> notify) {
    final NotifyFrame frame;
    try {
      frame = NotifyFrame.fromJson(notify);
    } catch (_) {
      _log.i('notify_undecodable');
      return;
    }
    _log.i('notify', {'reason': frame.reason.value});
    inbox.handle(frame, live: true);
  }

  @override
  void onLinkLost({required int? code}) {
    inbox.onLinkLost();
  }

  @override
  void onCatchUpNeeded(int code) => onSyncHint?.call(serverId);

  void start() => client.start();

  Future<void> stop() async {
    await client.stop();
    await inbox.dispose();
  }
}
