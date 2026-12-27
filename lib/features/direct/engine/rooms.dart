part of 'radio_engine.dart';

/// A login that was not answered may still be, for this long.
const lateAnswer = Duration(minutes: 2);

/// Between two logins the app makes by itself. After one that failed the room
/// waits twice as long each time, up to [quietRoom].
const autoLoginEvery = Duration(minutes: 10);

/// A room that said nothing for this long may have given us up.
const quietRoom = Duration(hours: 12);

/// A post this much older than the login was written before it.
const backlogSlack = 60;

/// They come right after it; later an old date means that the room's clock went
/// back.
const backlogAtMost = Duration(minutes: 15);

/// A login that was sent and not answered.
class _Tried {
  _Tried(this.password, this.until, this.floor, {required this.given});
  final String password;
  final DateTime until;

  /// The latest time it can carry.
  final int floor;

  /// Given up by the user: an answer lets nobody in any more.
  bool given;
}

/// Rooms: docs/direct-mode-design.md, section 16. The rules are those of
/// `app/services/rooms.py` in mc-webui; change both together.
///
/// A room keeps the newest time it got from us (a login carries the radio's
/// clock) and drops everything older without a word.
mixin _Rooms on _MeshQuestions, _RadioSettings {
  void kickOutbox();
  Future<void>? get _sending;
  DateTime? get _upSince;
  Future<void> get _chain;
  Future<void> _giveUp(int message);
  Future<T?> _persist<T>(Future<T> Function() write);

  /// Logins under way, and when they are over.
  final _loggingIn = <MeshWork, ({String key, Future<void> over})>{};

  /// Logins sent without an answer in the last [lateAnswer]. Only the node's key is
  /// in an answer, so it cannot be told which of two passwords it is for.
  final _unanswered = <String, List<_Tried>>{};

  List<_Tried> _tried(String key) {
    final l = _unanswered.putIfAbsent(key, () => []);
    l.removeWhere((t) => _clock().isAfter(t.until));
    return l;
  }

  /// Rooms that told of an old post since the login: one alert is enough.
  final _backlogTold = <String>{};

  /// Logs in to a room or a repeater ([type]). [password] null: the saved one;
  /// without one, or '': what the node remembers of this radio. The result: `role`,
  /// `node_time`, and `saved` false when it was to be saved and was not.
  Future<Map<String, Object?>> login(MeshWork work, String key, NodeType type,
      {String? password, bool save = false}) async {
    final over = Completer<void>();
    _loggingIn[work] = (key: key, over: over.future); // first, so that a logout finds it
    try {
      if ((await db.contact(key))?.type != type.code) throw const ActionFailed('not_known');
      final given = password ?? await secrets.nodePassword(publicKey, key) ?? '';
      return await _login(work, key, type, given, save: save && given.isNotEmpty);
    } finally {
      _loggingIn.remove(work);
      over.complete();
      kickOutbox(); // posts waited for it
    }
  }

  Future<Map<String, Object?>> _login(MeshWork work, String key, NodeType type, String password,
      {required bool save}) async {
    _needReady('login');
    // A post being handed to the radio is not stored yet, and [_clockPast] has to
    // know of it. No new one to this room begins.
    await Future.any([_sending ?? Future<void>.value(), work.whenCancelled]);
    work.check();
    final offset = await _clockPast(key);
    var doubt = false;
    int? floor;
    final LoginReply reply;
    try {
      reply = await _toNode('login', work, key, _Question((f) => f is LoginReply && key.startsWith(f.keyPrefix) ? f : null),
          () {
        doubt = _tried(key).any((t) => t.password != password);
        // The latest time the login can carry; two readings are cut to seconds.
        floor = _now + offset + 3;
        return Commands.login(key, password);
      }, onSent: (_) {});
      work.check();
    } catch (_) {
      if (floor case final f?) {
        _tried(key).add(_Tried(password, _clock().add(lateAnswer), f, given: work.isCancelled));
        // The room may have taken it, answer or not.
        await _persist(() => db.raiseFloor(key, f));
      }
      rethrow;
    }
    if (!doubt) _unanswered.remove(key);
    await _persist(() => db.raiseFloor(key, floor!));
    if (!reply.ok) throw const ActionFailed('login_refused');
    await _loggedIn(key, reply, password, floor!);
    final role = _roleOf(type, reply);
    var saved = false;
    // A room open to guests takes any password.
    if (save && !doubt && (type != NodeType.room || role != NodeRole.guest)) {
      try {
        await secrets.writeNodePassword(publicKey, key, password);
        saved = true;
      } catch (e) {
        _log.i('password_not_kept', {'err': e.runtimeType});
      }
    }
    return {'role': role, 'node_time': ?reply.serverTs, if (save) 'saved': saved};
  }

  static String _roleOf(NodeType? type, LoginReply r) => type == NodeType.room ? r.roomRole : r.repeaterRole;

  /// What a node's firmware can do, as it said at the login.
  final _levels = <String, int>{};

  /// The login goes out with the radio's clock. Behind our last post it would be
  /// dropped, which looks like a wrong password. Returns how far that clock is
  /// ahead of the phone's.
  Future<int> _clockPast(String key) async {
    final post = await db.lastOwnSenderTs('d:$key'), login = ((await db.session(key))?.floorTs ?? 0) - 3;
    final last = max(post, login);
    var offset = 0;
    Future<int> read() async {
      final c = (await client.run(Commands.getTime())).seconds;
      offset = c - _now;
      return c;
    }

    try {
      if (await read() > last) return offset;
      await syncClock();
      final now = await read();
      // Two posts in one second are stamped a second apart, ahead of the clock.
      if (now <= last && last - now <= clockDrift) {
        await client.run(Commands.setTime(last + 1));
        offset = last + 1 - _now;
      }
    } on LinkDown {
      rethrow;
    } catch (e) {
      _log.i('login_clock', {'err': e is ActionFailed ? e.code : e.runtimeType}); // tried all the same
    }
    return offset;
  }

  /// [floor]: the latest time the login can carry.
  Future<void> _loggedIn(String key, LoginReply reply, String password, int floor) async {
    _backlogTold.remove(key);
    _autoLoginFails.remove(key);
    if (reply.level case final l?) _levels[key] = l;
    final type = NodeType.of((await db.contact(key))?.type);
    final role = _roleOf(type, reply);
    await _persist(() => db.loggedIn(key, role: role, at: _now, serverTs: reply.serverTs));
    // A room sends a post on only when its clock says so: how far that is off.
    final server = reply.serverTs;
    _log.i('node_login', {'type': type.name, 'role': role, 'clock': server == null ? null : server - _now});
    _changed({'sessions'});
    // With '' the room does not look at the time.
    if (password.isNotEmpty) await _dropOlderPosts(key, floor);
  }

  /// An answer nobody waits for any more: the room has let us in all the same.
  @override
  void _lateLogin(LoginReply f) {
    final key = _unanswered.keys.where((k) => k.startsWith(f.keyPrefix)).firstOrNull;
    if (key == null || !f.ok) return;
    final tried = _tried(key).where((t) => !t.given).firstOrNull;
    if (tried == null) return;
    _tried(key).remove(tried);
    _inOrder(() => _loggedIn(key, f, tried.password, tried.floor));
  }

  /// The room takes no more tries of posts sent before a login.
  Future<void> _dropOlderPosts(String key, int login) async {
    for (final n in await db.openDeliveriesOf('d:$key', until: login)) {
      await _giveUp(n);
    }
  }

  /// Ends logins under way. The room itself is not told: it may go on sending.
  Future<void> logout(String key) async {
    await db.endSession(key); // no login by itself begins from here on
    final open = [for (final e in _loggingIn.entries) if (e.value.key == key) e];
    for (final e in open) {
      e.key.cancel();
    }
    await Future.wait([for (final e in open) e.value.over]);
    // Their answers do not count any more, but may still come.
    for (final t in _tried(key)) {
      t.given = true;
    }
    await _chain; // a late answer being stored
    await db.endSession(key);
    _changed({'sessions'});
    if (!_ready) return;
    try {
      await client.run(Commands.logout(key));
    } on CommandFailed catch (e) {
      _log.i('logout_failed', {'err': e.runtimeType}); // means nothing to the room
    }
  }

  // ------------------------------------------------------------- posts

  /// Why no post can be sent; null: it can.
  static String? _postRefused(SessionRow? s) =>
      s?.role == null ? 'login_required' : (NodeRole.canPost(s!.role) ? null : 'read_only');

  /// A later post, or a login, would make the room drop an earlier one that is
  /// still being tried: one after another.
  Future<bool> _roomBusy(String conversation) async {
    if (!conversation.startsWith('d:')) return false;
    final key = conversation.substring(2);
    if ((await db.contact(key))?.type != NodeType.room.code) return false;
    return _loggingIn.values.any((l) => l.key == key) || (await db.openDeliveriesOf(conversation)).isNotEmpty;
  }

  /// No try of a post was acknowledged. After its own restart a room knows only
  /// its admins: everyone else's posts are dropped without a word until the next
  /// login. It may also just be out of reach. Says nothing when the link was away
  /// meanwhile: the radio does not keep an acknowledgement for us. One may still
  /// be on its way to a phone that has just woken up.
  void _unheard(RadioMessageRow m) {
    final key = m.conversation.substring(2), up = _upSince;
    if (!_ready || up == null || up.millisecondsSinceEpoch ~/ 1000 > m.ts) return;
    deadlines.set('unheard:$key', _clock().add(answerMargin), () => _inOrder(() async {
          if (identical(up, _upSince) && await db.staleSession(key, m.ts)) _changed({'sessions'});
        }));
  }

  /// Something came from the room, so it has us on its list.
  Future<void> _roomHeard(String key, int at) => db.sessionHeard(key, at);

  /// Whether this post is one of those a room sends again after a login, and
  /// not the first of them.
  Future<bool> _isBacklog(String key, int senderTs) async {
    final s = await db.session(key);
    final server = s?.serverTs, at = s?.loginAt;
    if (at == null || _now - at > backlogAtMost.inSeconds) return false;
    return server != null && senderTs < server - backlogSlack && !_backlogTold.add(key);
  }

  /// A room sends what was written while we were away, with the time by its own
  /// clock: how far that is off was seen at the login. Null: a post of just now,
  /// or nothing is known of the clock.
  Future<int?> _oldPostTime(String key, int senderTs) async {
    final s = await db.session(key);
    final server = s?.serverTs, at = s?.loginAt;
    if (server == null || at == null) return null;
    final written = senderTs - (server - at);
    return written < _now - backlogSlack ? written : null;
  }

  // ------------------------------------------------------------- by itself

  /// The radio acknowledges posts, so while it was off the room gave up on us.
  Future<void> _checkRestart() async {
    if (!await db.hasSessions()) return;
    try {
      final up = (await client.run(Commands.coreStats())).uptimeS;
      if (await db.staleSessions(_now - up - 60) > 0) _changed({'sessions'});
    } on LinkDown {
      rethrow;
    } on CommandFailed catch (e) {
      _log.i('uptime_unknown', {'err': e.runtimeType});
    }
  }

  Future<void> _autoLogin = Future.value();
  bool _autoLoginRuns = false;
  DateTime? _autoLoginAt;
  final _autoLoginFails = <String, ({String password, int times, DateTime at})>{};

  void _loginWhenDue() {
    if (!_ready || !_contactsRead || _autoLoginRuns) return;
    _autoLoginRuns = true;
    _autoLogin = _loginOne()
        .catchError((Object e) => _log.i('auto_login_failed', {'err': e.runtimeType}))
        .whenComplete(() => _autoLoginRuns = false);
  }

  /// One room, the first that needs it.
  Future<void> _loginOne() async {
    final last = _autoLoginAt;
    if (last != null && _clock().difference(last).abs() < autoLoginEvery) return;
    for (final s in await db.autoLoginSessions()) {
      final key = s.publicKey;
      final heard = [s.loginAt ?? 0, s.heardAt ?? 0].reduce(max);
      if (s.role != null && !s.stale && _now - heard < quietRoom.inSeconds) continue;
      final password = await secrets.nodePassword(publicKey, key);
      if (password == null || password.isEmpty) continue;
      if (_autoLoginFails[key] case final f? when f.password == password) {
        final wait = autoLoginEvery * (1 << min(f.times, 10));
        if (_clock().difference(f.at).abs() < (wait < quietRoom ? wait : quietRoom)) continue;
      }
      if (await _roomBusy('d:$key')) continue;
      // Logged out meanwhile.
      if (!((await db.session(key))?.autoLogin ?? false)) continue;
      _autoLoginAt = _clock();
      try {
        await login(MeshWork(), key, NodeType.room, password: password);
      } on ActionFailed catch (e) {
        // Not a lost link or a busy radio: they say nothing about the room.
        if (e.code == 'radio_timeout' || e.code == 'login_refused') {
          final before = _autoLoginFails[key];
          final times = before?.password == password ? before!.times : 0;
          _autoLoginFails[key] = (password: password, times: times + 1, at: _clock());
        }
        _log.i('auto_login_failed', {'code': e.code});
      }
      return;
    }
  }
}
