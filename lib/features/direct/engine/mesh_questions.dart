part of 'radio_engine.dart';

/// Something the user started that takes a while on the mesh. It belongs to the
/// engine: a screen may close, and only [cancel] ends it early.
class MeshWork {
  MeshWork({this.onProgress});

  /// Told each step, as `OpProgress` reads it.
  final void Function(Map<String, Object?> info)? onProgress;

  final _cancelled = Completer<void>();
  bool get isCancelled => _cancelled.isCompleted;
  Future<void> get whenCancelled => _cancelled.future;
  void cancel() {
    if (!isCancelled) _cancelled.complete();
  }

  void check() {
    if (isCancelled) throw const ActionFailed('cancelled');
  }
}

/// The least a node gets to answer, and the most; as mc-webui has it.
const questionAtLeast = Duration(seconds: 15), questionAtMost = Duration(seconds: 60);

/// The same for a line of a console, whose answer comes sooner.
const consoleAtLeast = Duration(seconds: 10);

/// A question that waits this long for the one before it is not sent.
const questionQueue = Duration(seconds: 60);

/// Nodes in range answer a discovery one after another: it is over after this
/// long without one, and after [discoverAtMost] in any case. A repeater waits a
/// random time first, up to 20 times the airtime of its answer (some 0.3 s at SF8)
/// times its `txdelay`: mc-webui's 5 s are too short for a `txdelay` of 1 or more.
const discoverSilence = Duration(seconds: 12), discoverAtMost = Duration(seconds: 30);

/// One question under way.
class _Question<T extends Object> {
  _Question(this.take, {this.atEnd, this.atLoss});

  /// The answer, when [f] holds it.
  final T? Function(RadioFrame f) take;

  /// What there is when the time is up; null: no answer is a failure.
  final T Function()? atEnd;

  /// What there is when the link goes; null, or giving null: a failure.
  final T? Function()? atLoss;

  /// Over when the radio took the question or refused it. It may outlast a
  /// question the user cancelled.
  Future<void> sending = Future.value();

  final _done = Completer<T>();
  Future<T> get answer => _done.future;

  /// Answers that came before the radio said what to look for.
  final _early = <RadioFrame>[];
  bool _sent = false;

  void offer(RadioFrame f) {
    if (!_sent) return _early.add(f);
    if (_done.isCompleted) return;
    final a = take(f);
    if (a != null) _done.complete(a);
  }

  /// Whether an answer that came just now can be to this one.
  bool get isSent => _sent;

  /// Whether it takes [f], as far as can be told now.
  bool wants(RadioFrame f) => !_done.isCompleted && take(f) != null;

  void sent() {
    _sent = true;
    _early.forEach(offer);
    _early.clear();
  }

  void fail(Object e) {
    if (!_done.isCompleted) _done.completeError(e);
  }

  /// For work that waited for its turn: a question that is over is not sent.
  void check() {
    if (_done.isCompleted) throw const ActionFailed('cancelled');
  }

  void lost() {
    final left = _done.isCompleted ? null : atLoss?.call();
    left == null ? fail(const ActionFailed.radioOffline()) : _done.complete(left);
  }

  void timeUp() {
    if (_done.isCompleted) return;
    final end = atEnd;
    end == null ? fail(const ActionFailed('radio_timeout')) : _done.complete(end());
  }
}

/// Questions to other nodes: docs/direct-mode-design.md, section 16. Nothing is
/// asked twice by itself.
mixin _MeshQuestions on _RadioEdits {
  DateTime Function() get _clock;
  DeadlineQueue get deadlines;
  WakePlan get _wake;
  int get _now;
  int get _hashSize;
  Duration get answerMargin;
  Duration _wait(int estimateMs, Duration atLeast);
  Future<T> _transmit<T extends RadioFrame>(RadioCommand<T> Function() message, {List<int>? scope, bool needsDefault});
  void _inOrder(Future<void> Function() work);
  void _lateLogin(LoginReply f);

  final _questions = <int, _Question>{};
  int _questionId = 0;
  final _random = Random.secure();

  /// Not 0, which would mean "none" to the firmware.
  int _newTag() => 1 + _random.nextInt(0xFFFFFFFE);

  static bool _isAnswer(RadioFrame f) => f is TraceData || f is BinaryReply || f is DiscoverReply || f is LoginReply;

  void _offerAnswer(RadioFrame f) {
    // Too late, or for another app on the same radio.
    if (_questions.isEmpty) _log.i('answer_unasked', {'type': f.runtimeType});
    if (f is LoginReply && !_questions.values.any((q) => q.wants(f))) return _lateLogin(f);
    for (final q in _questions.values.toList()) {
      q.offer(f);
    }
  }

  /// The link is gone, and with it what the radio remembered.
  void _loseQuestions() {
    for (final q in _questions.values.toList()) {
      q.lost();
    }
  }

  Future<void> _slot = Future.value();

  /// The radio remembers one question to another node: the next would wipe it.
  /// [sending]: the slot is not free before that is over.
  Future<T> _inSlot<T>(MeshWork work, Future<T> Function() ask, {required Future<void> Function() sending}) async {
    final before = _slot, over = Completer<void>();
    // Also when this one gives up waiting, the next still waits for the first.
    _slot = before.then((_) => over.future);
    try {
      await Future.any([before, work.whenCancelled])
          .timeout(questionQueue, onTimeout: () => throw const ActionFailed('busy'));
      work.check();
      return await ask();
    } finally {
      unawaited(sending().whenComplete(over.complete));
    }
  }

  /// Sends a question and waits for its answer. [send] says how long. [what]
  /// is for the log.
  Future<T> _question<T extends Object>(
      String what, MeshWork work, _Question<T> q, Future<Duration> Function(int id) send) async {
    work.check();
    _needReady('question');
    final id = ++_questionId;
    q.answer.ignore(); // it may fail while the question is still being sent
    _questions[id] = q;
    unawaited(work.whenCancelled.then((_) => q.fail(const ActionFailed('cancelled'))));
    _wake.busy(_wakeOf(id));
    final time = Stopwatch()..start();
    var ok = false;
    q.sending = send(id).then((wait) {
      q.sent();
      if (!q._done.isCompleted) _awaitAnswer(id, wait);
    }).catchError(q.fail);
    try {
      final a = await q.answer;
      ok = true;
      return a;
    } on _ScopeNotSet {
      throw const ActionFailed('radio_timeout'); // not sent
    } on CommandTimeout {
      throw const ActionFailed('radio_timeout');
    } on LinkDown {
      throw const ActionFailed.radioOffline();
    } finally {
      _questions.remove(id);
      deadlines.cancel('question:$id');
      _wake.done(_wakeOf(id));
      _log.i('question', {'what': what, 'ok': ok, 'ms': time.elapsedMilliseconds});
    }
  }

  /// For [WakePlan], which counts messages from 1 and uses -1 itself.
  static int _wakeOf(int question) => -1 - question;

  void _awaitAnswer(int id, Duration wait, {bool again = false}) {
    final due = _clock().add(wait);
    _wake.sent(_wakeOf(id), due);
    deadlines.set('question:$id', due, () {
      final q = _questions[id];
      if (q == null) return;
      // The phone slept: what woke it may be the answer, which is not read yet.
      if (!again && _clock().difference(due) > const Duration(seconds: 5)) {
        return _awaitAnswer(id, answerMargin, again: true);
      }
      q.timeUp();
    });
  }

  Duration _capped(int estimateMs, Duration atLeast) {
    final w = _wait(estimateMs, atLeast);
    return w > questionAtMost ? questionAtMost : w;
  }

  /// Asks a contact of the radio, in the slot.
  Future<Uint8List> _askNode(
      String what, MeshWork work, String key, RadioCommand<SentReply> Function() command) {
    int? tag;
    return _toNode(what, work, key, _Question((f) => f is BinaryReply && f.tag == tag ? f.data : null), command,
        onSent: (r) => tag = r.ack);
  }

  /// Sends [command] to a contact of the radio, in the slot, and waits for what
  /// [q] takes.
  Future<T> _toNode<T extends Object>(
      String what, MeshWork work, String key, _Question<T> q, RadioCommand<SentReply> Function() command,
      {required void Function(SentReply r) onSent, Duration atLeast = questionAtLeast}) {
    return _inSlot(work, () async {
      try {
        return await _question(what, work, q, (_) async {
          final sent = await _transmit(() {
            q.check(); // it may have waited behind a message
            return command();
          });
          onSent(sent);
          return _capped(sent.timeoutMs, atLeast);
        });
      } on RadioRefused catch (e) {
        if (e.code != ErrCode.notFound) rethrow;
        await _offDevice(key);
        throw const ActionFailed('not_on_device');
      }
    }, sending: () => q.sending);
  }

  /// For [WakePlan], in place of a message.
  static const _movingOff = 0;

  /// Takes [keys] off the radio, one after another; the phone keeps them. Other
  /// work goes on in between. What has come to be kept since the user looked
  /// ([cleanupHolds]) stays. The result, as the server gives it: `deleted`,
  /// `failed`, `failures`, `cancelled`.
  Future<Map<String, Object?>> moveOffRadio(MeshWork work, List<String> keys) async {
    final holds = await cleanupHolds(db);
    final failures = <Map<String, Object?>>[];
    var moved = 0, done = 0, silent = 0;
    try {
      for (final key in keys) {
        if (work.isCancelled) break;
        _wake.busy(_movingOff);
        String? why = holds[key]?.first;
        if (why == null) {
          try {
            await removeContact(key);
            silent = 0;
          } on CommandTimeout {
            // Said of this one; a radio that says nothing any more ends it.
            if (++silent >= 3) rethrow;
            why = 'radio_timeout';
          } on RadioRefused {
            why = 'radio_rejected';
          }
        }
        done++;
        why == null ? moved++ : failures.add({'public_key': key, 'name': (await db.contact(key))?.name, 'outcome': why});
        work.onProgress?.call(
            {'phase': 'delete', 'done': done, 'total': keys.length, 'deleted': moved, 'failed': failures.length});
      }
    } finally {
      _wake.done(_movingOff);
      _log.i('moved_off', {'moved': moved, 'failed': failures.length, 'of': keys.length});
    }
    return {
      'deleted': moved,
      'failed': failures.length,
      'failures': failures.take(200).toList(),
      'cancelled': done < keys.length,
    };
  }

  // ------------------------------------------------------------- what is asked

  /// Along [path]: hops as hex of 1, 2, 4 or 8 bytes, all alike.
  Future<TraceData> _trace(MeshWork work, List<int> path, int hashSize) {
    if (!Commands.traceFits(path.length ~/ hashSize, hashSize)) throw const ActionFailed('trace_too_long');
    final tag = _newTag();
    return _question('trace', work, _Question((f) => f is TraceData && f.tag == tag ? f : null), (_) async {
      // Not in a region: it does not flood.
      final sent = await client.run(Commands.trace(tag, path, hashSize: hashSize));
      return _capped(sent.timeoutMs, Duration.zero);
    });
  }

  /// The result as the server gives it: {path: [{hash, snr}, ..., {snr}]}.
  Future<Map<String, Object?>> trace(MeshWork work, List<String> hops) async {
    final size = (hops.firstOrNull?.length ?? 0) ~/ 2;
    if (!const {1, 2, 4, 8}.contains(size) || hops.any((h) => h.length != size * 2 || !_hex.hasMatch(h))) {
      throw const ActionFailed('invalid_input');
    }
    final t = await _trace(work, fromHex(hops.join()), size);
    return {
      'path': [
        for (final h in t.hops) {'hash': h.hash, 'snr': h.snr},
        {'snr': t.snr},
      ],
    };
  }

  static final _hex = RegExp(r'^[0-9a-f]+$');

  /// There is no echo in the protocol: a trace of one hop is the closest thing.
  Future<Map<String, Object?>> ping(MeshWork work, String key) async {
    final size = const {1: 1, 2: 2, 3: 4}[_hashSize] ?? 1;
    final time = Stopwatch()..start();
    final t = await _trace(work, fromHex(key.substring(0, size * 2)), size);
    return {
      'hash': key.substring(0, size * 2),
      'snr_there': t.hops.firstOrNull?.snr,
      'snr_back': t.snr,
      'rtt_ms': time.elapsedMilliseconds,
    };
  }

  /// The nodes in direct range. [types]: a bit for each type of node.
  Future<Map<String, Object?>> discover(MeshWork work, int types) async {
    final tag = _newTag();
    final found = <String, Map<String, Object?>>{};
    late final int question;
    late final DateTime end;
    Duration rest() {
      final left = end.difference(_clock());
      return left < discoverSilence ? left : discoverSilence;
    }

    await _question<Object>(
        'discover',
        work,
        _Question((f) {
          if (f is! DiscoverReply || f.tag != tag) return null;
          found.putIfAbsent(f.key,
              () => {'pubkey': f.key, 'node_type': f.type, 'SNR': f.snr, 'SNR_in': f.snrThere, 'RSSI': f.rssi});
          _awaitAnswer(question, rest());
          return null;
        }, atEnd: () => found, atLoss: () => found.isEmpty ? null : found), (id) async {
      question = id;
      await client.run(Commands.discover(tag, types: types));
      end = _clock().add(discoverAtMost);
      return discoverSilence;
    });
    return {'nodes': found.values.toList()};
  }

  /// Makes a packet unlike any before it.
  List<int> _fourRandom() => [for (var i = 0; i < 4; i++) _random.nextInt(256)];

  /// What a contact measures. Kept, to be shown later ([telemetryMeta]).
  Future<Map<String, Object?>> askTelemetry(MeshWork work, String key) async {
    final random = _fourRandom();
    final data = await _askNode('telemetry', work, key, () => Commands.askTelemetry(key, random));
    await db.sessionHeard(key, _now);
    final lpp = [for (final v in decodeLpp(data)) {'channel': v.channel, 'type': v.type, 'value': v.value}];
    final at = _now;
    // The answer counts, whether it could be kept or not.
    _inOrder(() => db.setMeta(telemetryMeta(key), jsonEncode({'at': at, 'lpp': lpp})));
    return {'lpp': lpp};
  }
}
