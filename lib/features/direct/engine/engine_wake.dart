/// Keeps the answer to a send and the next try from being late while the phone
/// sleeps: see docs/direct-mode-design.md, 2c and 2d.
abstract interface class EngineWake {
  /// The processor stays awake until [until] at the latest; null: no more need.
  /// Never without an end: the platform lock has a timeout of its own.
  void hold(DateTime? until);

  /// Wakes the phone at [at] and calls [ring], instead of the alarm asked for
  /// before; null: none.
  void alarm(DateTime? at, void Function() ring);
}

/// The alarm comes this long after its deadline: a phone that is awake, or kept
/// awake, has done the work by then and takes the alarm back.
const alarmAfter = Duration(seconds: 3);

/// Works out until when to stay awake for the messages under way.
class WakePlan {
  WakePlan(this._wake, this._clock);

  final EngineWake? _wake;
  final DateTime Function() _clock;

  /// One attempt, and all attempts of a message together. A flood waits 60 s by
  /// default and is sent up to four times: the lock must outlast the wait, or
  /// the phone falls asleep right before the next try.
  static const perAttempt = Duration(seconds: 75), perMessage = Duration(minutes: 5);

  /// A few commands, and one of them unanswered.
  static const perStep = Duration(seconds: 15);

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

  /// Work with the radio for [message] begins. Counts also when the message has
  /// used up its time: the phone was woken for this.
  void busy(int message) {
    _until[message] = _clock().add(perStep);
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
