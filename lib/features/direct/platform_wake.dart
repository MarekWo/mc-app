import 'dart:async';

import 'package:mc_wake/mc_wake.dart';

import '../../core/log.dart';
import 'engine/engine_wake.dart';

/// The phone's own wake lock and alarm, for the engine in the service.
class PlatformWake implements EngineWake {
  PlatformWake();

  AlarmKind? _kind;

  @override
  void hold(DateTime? until) =>
      unawaited(McWake.hold(until == null ? Duration.zero : until.difference(DateTime.now())));

  @override
  void alarm(DateTime? at, void Function() ring) => unawaited(() async {
        final kind = await McWake.alarm(at?.difference(DateTime.now()), ring);
        if (at == null || kind == _kind) return;
        _kind = kind;
        Log('wake').i('alarm_kind', {'kind': kind.name});
      }());
}
