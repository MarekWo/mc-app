// The engine channel over the foreground service's own message channel, whose
// messages carry other things too: ours are wrapped in {'radio': ...}.
import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'engine/engine_port.dart';

const _key = 'radio';

/// The engine message in [data], or null when it is something else.
Map<String, Object?>? engineMessageOf(Object data) =>
    data is Map && data[_key] is Map ? (data[_key] as Map).cast<String, Object?>() : null;

abstract class _ServicePort implements EnginePort {
  final _in = StreamController<Map<String, Object?>>.broadcast();
  @override
  Stream<Map<String, Object?>> get incoming => _in.stream;

  /// True: [data] was for the engine channel.
  bool offer(Object data) {
    final m = engineMessageOf(data);
    if (m == null) return false;
    _in.add(m);
    return true;
  }
}

/// In the UI isolate.
class UiEnginePort extends _ServicePort {
  UiEnginePort._();
  static final instance = UiEnginePort._();

  @override
  void send(Map<String, Object?> message) => FlutterForegroundTask.sendDataToTask({_key: message});
}

/// In the service isolate.
class ServiceEnginePort extends _ServicePort {
  @override
  void send(Map<String, Object?> message) => FlutterForegroundTask.sendDataToMain({_key: message});
}
