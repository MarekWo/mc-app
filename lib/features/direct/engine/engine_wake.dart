/// Keeps the phone's processor awake for a while after a send, so that the
/// answer or the next try is not late: see docs/direct-mode-design.md, 2c.
///
/// Never without an end: the platform lock has a timeout of its own.
abstract interface class EngineWake {
  /// Awake until [until] at the latest; null: no more need.
  void hold(DateTime? until);
}

/// Works out until when to stay awake for the messages under way.
class WakePlan {
  WakePlan(this._wake, this._clock);

  final EngineWake? _wake;
  final DateTime Function() _clock;

  /// One attempt, and all attempts of a message together. A flood waits 60 s by
  /// default and is sent up to four times: the lock must outlast the wait, or
  /// the phone falls asleep right before the next try.
  static const perAttempt = Duration(seconds: 75), perMessage = Duration(minutes: 5);

  final _started = <int, DateTime>{};
  final _until = <int, DateTime>{};
  DateTime? _asked;

  /// [message] went out; its next step is due at [due].
  void sent(int message, DateTime due) {
    final now = _clock();
    final start = _started.putIfAbsent(message, () => now);
    var until = due.add(const Duration(seconds: 2));
    for (final limit in [now.add(perAttempt), start.add(perMessage)]) {
      if (limit.isBefore(until)) until = limit;
    }
    _until[message] = until;
    _apply();
  }

  /// Delivered, given up or cancelled.
  void done(int message) {
    _started.remove(message);
    if (_until.remove(message) != null) _apply();
  }

  void clear() {
    _started.clear();
    _until.clear();
    _apply();
  }

  void _apply() {
    final now = _clock();
    DateTime? last;
    for (final u in _until.values) {
      if (u.isAfter(now) && (last == null || u.isAfter(last))) last = u;
    }
    if (last == null && _asked == null) return;
    _asked = last;
    _wake?.hold(last);
  }
}
