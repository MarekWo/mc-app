// Many contacts onto the radio, one call each: neither the server nor the radio
// takes a list (B18). The loop runs in the app, so it ends with it.
import 'dart:async';

import 'cleanup_models.dart';
import 'mesh_models.dart';
import 'radio_models.dart';

/// [push] throws [ActionFailed] for one that did not get there. No room, no radio
/// or three silences in a row end it; what is left then counts as failed.
MeshOp<CleanupResult> pushOneByOne(List<String> keys,
    {required Future<void> Function(String key) push, required Future<String?> Function(String key) nameOf, void Function()? onEnd}) {
  final progress = StreamController<OpProgress>.broadcast();
  var stop = false;

  Future<CleanupResult> run() async {
    final failures = <CleanupFailure>[];
    var moved = 0, done = 0, silent = 0;
    try {
      for (final key in keys) {
        if (stop) break;
        String? why;
        try {
          await push(key);
          silent = 0;
        } on ActionFailed catch (e) {
          why = e.code;
          silent = why == 'radio_timeout' ? silent + 1 : 0;
          if (moved == 0 && done == 0 && e.isNotReachable) rethrow;
        }
        done++;
        why == null
            ? moved++
            : failures.add(CleanupFailure(publicKey: key, name: await nameOf(key) ?? '', outcome: why));
        progress.add(OpProgress(phase: 'push', done: done, total: keys.length, deleted: moved, failed: failures.length));
        if (why == null) continue;
        if (why == 'contacts_full' || why == 'radio_changed' || silent >= 3 || ActionFailed(why).isNotReachable) {
          for (final left in keys.skip(done)) {
            failures.add(CleanupFailure(publicKey: left, name: await nameOf(left) ?? '', outcome: why));
          }
          done = keys.length;
          break;
        }
      }
      return CleanupResult(
          deleted: moved, failed: failures.length, failures: failures.take(200).toList(), cancelled: done < keys.length);
    } finally {
      unawaited(progress.close());
      onEnd?.call();
    }
  }

  return MeshOp(
      id: 'push-${DateTime.now().microsecondsSinceEpoch}',
      result: run(),
      cancellable: true,
      cancel: () async => stop = true,
      progress: progress.stream);
}
