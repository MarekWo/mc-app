import 'dart:async';

import 'package:mc_wake/mc_wake.dart';

import 'engine/engine_wake.dart';

/// The phone's own wake lock, for the engine in the service.
class PlatformWake implements EngineWake {
  const PlatformWake();

  @override
  void hold(DateTime? until) =>
      unawaited(McWake.hold(until == null ? Duration.zero : until.difference(DateTime.now())));
}
