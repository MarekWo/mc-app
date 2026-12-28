part of 'radio_engine.dart';

/// The radio sent a line, and the node said nothing.
class _NoReply extends ActionFailed {
  const _NoReply() : super('radio_timeout', maybeDone: true);
}

/// How long the answer to a console line may still come after we gave it up. Until
/// then it would be taken for that of the next line.
const lateLine = Duration(seconds: 30);

/// Reading repeaters: docs/direct-mode-design.md, section 16. The login is that
/// of a room ([_Rooms.login]).
mixin _Repeaters on _Rooms {
  bool get _drained;
  int get _protocol;

  /// Every role may ask this. Also a room answers.
  Future<Map<String, Object?>> nodeStatus(MeshWork work, String key) async {
    final random = _fourRandom();
    final data = await _askNode('status', work, key, () => Commands.askPlain(key, ReqType.status, random));
    final room = (await db.contact(key))?.type == NodeType.room.code;
    final s = decodeNodeStatus(data, room: room);
    if (s == null) throw const ActionFailed('bad_answer');
    await db.sessionHeard(key, _now);
    return s;
  }

  /// With the version it needs a login. Firmware too old for it is asked without.
  Future<Map<String, Object?>> nodeOwner(MeshWork work, String key, {required bool withVersion}) async {
    final old = withVersion && (_levels[key] ?? 2) < 2;
    final Uint8List data;
    if (withVersion && !old) {
      final random = _fourRandom();
      data = await _askNode('owner', work, key, () => Commands.askPlain(key, ReqType.ownerInfo, random));
      await db.sessionHeard(key, _now);
    } else {
      data = (await _askAnonymous('owner', work, key, AnonType.owner)).sublist(4); // its clock comes first
    }
    final o = decodeOwner(data, withVersion: withVersion && !old);
    return {'name': o.name, 'owner': o.owner, 'firmware_version': ?o.version, 'too_old': old};
  }

  Future<Map<String, Object?>> nodeClock(MeshWork work, String key) async {
    final data = await _askAnonymous('clock', work, key, AnonType.clock);
    final time = ByteData.sublistView(data).getUint32(0, Endian.little), now = _now;
    return {'repeater_time': time, 'server_time': now, 'offset': time - now};
  }

  /// Its neighbours, page by page. A page that is lost ends it: `fetched` is then
  /// below `total`.
  Future<Map<String, Object?>> nodeNeighbours(MeshWork work, String key) async {
    final found = <String, Neighbour>{};
    var total = 0;
    for (var offset = 0; offset == 0 || offset < total;) {
      final random = _fourRandom(), from = offset;
      final Uint8List data;
      try {
        data = await _askNode('neighbours', work, key, () => Commands.askNeighbours(key, from, random));
      } catch (e) {
        if (offset == 0 || e is ActionFailed && e.code == 'cancelled') rethrow;
        break;
      }
      final p = decodeNeighbours(data);
      if (p == null) throw const ActionFailed('bad_answer');
      total = p.total;
      if (p.page.isEmpty) break;
      offset += p.page.length;
      // One heard meanwhile moves the others: they come twice.
      for (final n in p.page) {
        found.putIfAbsent(n.prefix, () => n);
      }
    }
    await db.sessionHeard(key, _now);
    return {
      'total': total,
      'fetched': found.length,
      'neighbours': [for (final n in found.values) {'prefix': n.prefix, 'secs_ago': ?n.secsAgo, 'snr': n.snr}],
    };
  }

  /// The names of the regions it floods for. No login.
  Future<Map<String, Object?>> nodeRegionNames(MeshWork work, String key) async {
    final data = await _askAnonymous('regions', work, key, AnonType.regions);
    return {
      'regions': decodeRegionNames(data.sublist(4)),
      'repeater_time': ByteData.sublistView(data).getUint32(0, Endian.little),
    };
  }

  /// One line for the console of a repeater, as the user typed it.
  Future<Map<String, Object?>> console(MeshWork work, String key, String line) async {
    final r = await _line(work, key, () => line);
    return {'reply': r.reply, 'elapsed_ms': r.ms};
  }

  /// Whether the frames of the radio hold [line]. Older firmware has shorter ones,
  /// and cuts the rest off without a word.
  bool _lineFits(String line) => cliBytes(line) < maxCliBytes + (_protocol < 13 ? 0 : 1);

  /// One line for the console of a repeater, and its answer. Neither is stored
  /// or logged: they can hold a password. The answer names no line, so it is told
  /// by its sender only, and the next line has to wait for a late one. (Firmware
  /// repeats a prefix `XX|`, but before 1.19 it writes past its buffer when the
  /// answer is long.) [line] is made when it goes out. [toTheEnd]: once the radio
  /// has it, a cancel does not end the wait. `cut`: the end of the answer is missing.
  Future<({String reply, bool cut, int ms})> _line(MeshWork work, String key, String Function() line, {bool toTheEnd = false}) async {
    _needReady('console');
    final role = (await db.session(key))?.role;
    // The firmware says nothing to anyone else.
    if (role != NodeRole.admin) throw ActionFailed(role == null ? 'login_required' : 'admin_required');
    if (!_lineFits(line())) throw const ActionFailed('invalid_input');
    var handed = false, taken = false;
    final wait = toTheEnd ? MeshWork() : work;
    if (toTheEnd) {
      unawaited(work.whenCancelled.then((_) {
        if (!handed) wait.cancel();
      }));
    }
    final time = Stopwatch();
    try {
      final reply = await _toNode(
          'console',
          wait,
          key,
          _Question((f) =>
              f is DirectMessage && f.txtType == TxtType.cliData && key.startsWith(f.senderPrefix) ? f : null),
          () {
            // An answer to a line of before may be in the radio's queue.
            if (!_drained) throw const ActionFailed('radio_starting');
            if (_openLines[key]?.isAfter(_clock()) ?? false) throw const ActionFailed('answer_open');
            handed = true;
            time.start();
            return Commands.consoleLine(key, line());
          },
          onSent: (_) => taken = true,
          atLeast: consoleAtLeast);
      await db.sessionHeard(key, _now);
      return (reply: reply.text, cut: reply.cut, ms: time.elapsedMilliseconds);
    } on ActionFailed catch (e) {
      if (!handed || e.code == 'not_on_device') rethrow;
      _answerOpen(key);
      throw taken && e.code == 'radio_timeout' ? const _NoReply() : ActionFailed(e.code, maybeDone: true);
    }
  }

  /// The answer to a line that went out may still come.
  void _answerOpen(String key) => _openLines[key] = _clock().add(lateLine);

  /// Waits until the answer to a line given up came, or cannot come any more.
  Future<void> _lineFree(MeshWork work, String key) async {
    final rest = _openLines[key]?.difference(_clock()) ?? Duration.zero;
    if (rest <= Duration.zero) return;
    final came = await _question<bool>(
        'late_line',
        work,
        _Question((f) => f is DirectMessage && f.txtType == TxtType.cliData && key.startsWith(f.senderPrefix) ? true : null,
            atEnd: () => false),
        (_) async => rest);
    if (came) _openLines.remove(key);
  }

  /// Lines given up, and until when their answers may come.
  final _openLines = <String, DateTime>{};

  /// The answer of a console, for the line that waits for it; every other one is
  /// dropped, also one from before this link.
  void _consoleAnswer(DirectMessage f, {required bool live}) {
    final q = live ? _questions.values.where((q) => q.isSent && q.wants(f)).firstOrNull : null;
    if (q != null) return q.offer(f);
    _openLines.removeWhere((key, _) => key.startsWith(f.senderPrefix)); // it came
    _log.i('cli_reply_dropped');
  }

  /// Without a login, and only along a known path: the question says how the
  /// answer comes back, and a flooded one is not answered.
  Future<Uint8List> _askAnonymous(String what, MeshWork work, String key, int type) async {
    _needReady('question');
    final c = await _needed(key);
    final len = c.outPathLen;
    if (len == null) throw const ActionFailed('no_path');
    final data = await _askNode(what, work, key, () => Commands.askAnonymous(key, type, len, c.path));
    if (data.length < 4) throw const ActionFailed('bad_answer');
    return data;
  }
}
