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

  /// Radios the service had a link to and has not reported closed. One being
  /// closed is in no link report any more.
  final heldRadios = <String>{};
  final _released = StreamController<String>.broadcast();
  bool _attached = false;

  Stream<String> get hints => _hints.stream;
  Stream<String> get revoked => _revoked.stream;
  Stream<Map<String, String>> get links => _links.stream;

  /// Radios the service has closed (see [ServiceMsg.release]).
  Stream<String> get released => _released.stream;

  void attach() {
    if (_attached) return;
    _attached = true;
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.addTaskDataCallback(_onData);
  }

  /// Done when a service that was told to stop has closed its radio. At once
  /// when it had none. An engine may take 13 s, and its database is closed after it.
  Future<void> radiosClosed({Duration timeout = const Duration(seconds: 20)}) async {
    for (final id in heldRadios.toList()) {
      if (heldRadios.contains(id)) await released.firstWhere((r) => r == id).timeout(timeout, onTimeout: () => id);
    }
    heldRadios.clear();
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
    final released = data[ServiceMsg.released];
    if (released is String) {
      heldRadios.remove(released);
      // A service that ends sends no more link states.
      if (lastLinks.containsKey(released)) {
        lastLinks = {...lastLinks}..remove(released);
        _links.add(lastLinks);
      }
      _released.add(released);
    }
    final links = data[ServiceMsg.links];
    if (links is Map) {
      // The service reports links after it (re)starts and on changes: tell
      // it again what is on screen (a restarted service has lost it).
      NotificationUi.instance.resendVisible();
      lastLinks = links.map((k, v) => MapEntry('$k', '$v'));
      heldRadios.addAll(lastLinks.keys.where((id) => id.length == 64));
      _links.add(lastLinks);
    }
  }
}
