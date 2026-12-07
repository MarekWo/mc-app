// The server's per-device notification switch (PATCH /notifications/settings)
// kept in line with the in-app switch.
//
// Stage 4.4 bug: switching off and on within a second sent two PATCHes at
// once; the "off" one finished last and the server stopped sending alerts
// while the app showed notifications on (the notify socket still connected
// and caught up, so nothing looked wrong). Now one write per server is in
// flight at a time and the last intent wins; failures are logged and
// retried; and the service checks the server's switch once it is live.
import 'dart:async';

import '../../core/log.dart';

/// Writes [want] values one at a time; a value set while a write is in
/// flight is written after it, so the last value set is the one stored.
class LatestValueWriter {
  LatestValueWriter(this.write, {this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 5)], this.name = ''});

  /// Replaced by [NotifySwitches.of] on every use, so a re-paired server
  /// (new address, proxy login or token) is written to where it is now.
  Future<void> Function(bool value) write;
  final List<Duration> retryDelays;
  final String name;
  final _log = Log('notif-settings');

  bool? _want;
  bool? _written;
  Future<void>? _loop;

  /// The value the caller wants stored.
  bool? get wanted => _want;

  /// Done when the newest value is written (or gave up after the retries).
  Future<void> set(bool value) {
    _want = value;
    return _loop ??= _run().whenComplete(() => _loop = null);
  }

  Future<void> _run() async {
    var failures = 0;
    while (_want != _written) {
      final v = _want!;
      try {
        await write(v);
        _written = v;
        failures = 0;
      } catch (e) {
        _log.i('patch_failed', {'server': name, 'err': e.runtimeType, 'try': failures + 1});
        if (failures >= retryDelays.length) {
          _written = null; // unknown: a later set() writes again
          return;
        }
        await Future<void>.delayed(retryDelays[failures++]);
      }
    }
  }
}

/// One writer per server in this isolate.
class NotifySwitches {
  NotifySwitches._();
  static final _writers = <String, LatestValueWriter>{};

  static LatestValueWriter of(String serverId, Future<void> Function(bool) write) =>
      _writers.putIfAbsent(serverId, () => LatestValueWriter(write, name: serverId.substring(0, 8)))
        ..write = write;
}

/// The service is running, so the in-app switch is on: when the server's
/// switch for this device is off (an old race, or switched off on the
/// server), the notify socket gets nothing. Read it and turn it on.
/// Returns whether it was off.
Future<bool> ensureServerSwitchOn({
  required Future<bool> Function() read,
  required Future<void> Function(bool) write,
}) async {
  final on = await read();
  if (on) return false;
  await write(true);
  return true;
}
