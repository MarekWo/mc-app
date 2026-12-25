import 'dart:async';

/// Things due at a time of day, not after a timer: Dart timers run many
/// minutes late while the phone sleeps (D0). [tick] is called by whatever wakes
/// the process (every frame from the radio, the service's minute event), and
/// runs what is due; a timer covers the time the phone is awake.
///
/// See docs/direct-mode-design.md, section 2.
class DeadlineQueue {
  DeadlineQueue({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final _due = <String, (DateTime, void Function())>{};
  Timer? _timer;

  /// Replaces the deadline of the same [key].
  void set(String key, DateTime at, void Function() run) {
    _due[key] = (at, run);
    _arm();
  }

  void cancel(String key) {
    if (_due.remove(key) != null) _arm();
  }

  void clear() {
    _due.clear();
    _timer?.cancel();
  }

  /// The earliest one, for an alarm that wakes the phone (D3).
  DateTime? get next => _due.isEmpty ? null : _due.values.map((e) => e.$1).reduce((a, b) => a.isBefore(b) ? a : b);

  void tick() {
    final now = _clock();
    final ready = [for (final e in _due.entries) if (!e.value.$1.isAfter(now)) e.key];
    for (final k in ready) {
      _due.remove(k)?.$2();
    }
    // Also when nothing was due: a timer can fire a moment too early.
    _arm();
  }

  void _arm() {
    _timer?.cancel();
    final at = next;
    if (at == null) return;
    final wait = at.difference(_clock());
    _timer = Timer(wait.isNegative ? Duration.zero : wait, tick);
  }
}
