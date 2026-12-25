import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../direct/service_ports.dart';
import 'notification_ui.dart';
import 'service_handler.dart';

/// Messages from the service isolate, for the UI isolate.
class ServiceBridge {
  ServiceBridge._();
  static final instance = ServiceBridge._();

  final _hints = StreamController<String>.broadcast();
  final _revoked = StreamController<String>.broadcast();
  final _links = StreamController<Map<String, String>>.broadcast();
  Map<String, String> lastLinks = const {};
  bool _attached = false;

  Stream<String> get hints => _hints.stream;
  Stream<String> get revoked => _revoked.stream;
  Stream<Map<String, String>> get links => _links.stream;

  void attach() {
    if (_attached) return;
    _attached = true;
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.addTaskDataCallback(_onData);
  }

  /// Asks a running service to report its link states.
  void queryLinks() {
    if (_attached) FlutterForegroundTask.sendDataToTask(ServiceMsg.queryLinks);
  }

  void _onData(Object data) {
    if (data is! Map || UiEnginePort.instance.offer(data)) return;
    final hint = data[ServiceMsg.hint];
    if (hint is String) _hints.add(hint);
    final revoked = data[ServiceMsg.revoked];
    if (revoked is String) _revoked.add(revoked);
    final links = data[ServiceMsg.links];
    if (links is Map) {
      // The service reports links after it (re)starts and on changes: tell
      // it again what is on screen (a restarted service has lost it).
      NotificationUi.instance.resendVisible();
      lastLinks = links.map((k, v) => MapEntry('$k', '$v'));
      _links.add(lastLinks);
    }
  }
}
