import 'dart:async';

/// Things due at a time of day, not after a timer: Dart timers run many
/// minutes late while the phone sleeps (D0). [tick] is called by whatever wakes
/// the process (every frame from the radio, the service's minute event), and
/// runs what is due; a timer covers the time the phone is awake.
///
/// See docs/direct-mode-design.md, section 2.
class DeadlineQueue {
  DeadlineQueue({DateTime Function()? clock, this.onNext}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Told the earliest deadline worth waking the phone for (null: none),
  /// whenever it changes.
  final void Function(DateTime? at)? onNext;
  final _due = <String, ({DateTime at, void Function() run, bool wakes})>{};
  Timer? _timer;
  DateTime? _told;

  /// Replaces the deadline of the same [key]. [wakes]: a sleeping phone is
  /// woken for it; without, it waits for whatever wakes the phone next.
  void set(String key, DateTime at, void Function() run, {bool wakes = false}) {
    _due[key] = (at: at, run: run, wakes: wakes);
    _arm();
  }

  void cancel(String key) {
    if (_due.remove(key) != null) _arm();
  }

  void clear() {
    _due.clear();
    _arm();
  }

  static DateTime? _first(Iterable<DateTime> l) => l.isEmpty ? null : l.reduce((a, b) => a.isBefore(b) ? a : b);

  DateTime? get next => _first(_due.values.map((e) => e.at));

  /// The alarm asked for by [onNext] rang. It is used up, so a deadline still
  /// open (the clock was set back) needs a new one.
  void woken() {
    _told = null;
    tick();
  }

  void tick() {
    final now = _clock();
    final ready = [for (final e in _due.entries) if (!e.value.at.isAfter(now)) e.key];
    for (final k in ready) {
      // One before it may have set it anew.
      if (_due[k]?.at.isAfter(now) ?? true) continue;
      _due.remove(k)!.run();
    }
    // Also when nothing was due: a timer can fire a moment too early.
    _arm();
  }

  void _arm() {
    _timer?.cancel();
    final wake = _first([for (final e in _due.values) if (e.wakes) e.at]);
    if (wake != _told) onNext?.call(_told = wake);
    final at = next;
    if (at == null) return;
    final wait = at.difference(_clock());
    _timer = Timer(wait.isNegative ? Duration.zero : wait, tick);
  }
}
