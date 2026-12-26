part of 'radio_engine.dart';

/// Repeaters forward a flood within a few seconds; mc-webui waits as long.
const echoWait = Duration(seconds: 15);

/// No automatic resend this long after the first send (the phone slept):
/// repeaters and receivers forget a packet, and would take it for a new one.
/// The checks take [echoWait] and at most two minutes of delay.
const resendTooLate = Duration(minutes: 4);

/// The settings of the automatic resend, kept on the phone ([RadioDb] meta).
Future<ChannelResendSettings> readChannelResend(RadioDb db) async {
  const d = ChannelResendSettings.defaults;
  final Object? j;
  try {
    j = jsonDecode(await db.getMeta(_resendKey) ?? 'null');
  } on FormatException {
    return d;
  }
  if (j is! Map) return d;
  return ChannelResendSettings(
    enabled: j['enabled'] is bool ? j['enabled'] as bool : d.enabled,
    delay: j['delay'] is int
        ? (j['delay'] as int).clamp(ChannelResendSettings.delayMin, ChannelResendSettings.delayMax)
        : d.delay,
  );
}

Future<void> writeChannelResend(RadioDb db, ChannelResendSettings s) =>
    db.setMeta(_resendKey, jsonEncode({'enabled': s.enabled, 'delay': s.delay}));

const _resendKey = 'channel_resend';

/// Listens whether a repeater repeats an own channel message, and sends the
/// same packet once more when none does: the rules of mc-webui (services/
/// messaging.py). "Not heard" is claimed only when the link was there all the
/// time; otherwise it cannot be told, and nothing is sent by itself.
mixin _EchoChecks {
  RadioDb get db;
  RadioClient get client;
  DeadlineQueue get deadlines;
  WakePlan get _wake;
  DateTime Function() get _clock;
  Log get _log;
  bool get _ready;
  bool get _stopped;
  int get _gen;
  Future<void> get _chain;
  void _inOrder(Future<void> Function() work);
  void _changed(Set<String> tables);
  Future<T?> _persist<T>(Future<T> Function() write);

  /// The messages listened for: their payloads, and when the next check is due.
  final _listening = <int, ({List<int> payload, DateTime due})>{};

  /// Payloads of the last own messages, also when their checks are over.
  final _ownPayloads = <int, List<int>>{};

  Future<void> _echoing = Future.value();

  /// Whether a repeater's copy of [packet] would be reported at all.
  static bool _reportable(MeshPacket packet) => packet.toBytes().length + packet.pathLen.hashSize <= maxLoggedPacket;

  /// [message] went out in [packet], in link [gen].
  void _listenFor(int message, MeshPacket packet, int gen, {bool again = false}) {
    _ownPayloads[message] = packet.payload;
    if (_ownPayloads.length > 20) _ownPayloads.remove(_ownPayloads.keys.first);
    _checkIn(message, packet.payload, echoWait, again ? _checkSecond : _checkFirst);
    // The link was lost while the answer was being stored.
    if (gen != _gen) _loseChecks();
  }

  void _checkIn(int message, List<int> payload, Duration wait, Future<void> Function(int message) check) {
    if (_stopped) return; // "cannot be told" at the next start
    final due = _clock().add(wait);
    _listening[message] = (payload: payload, due: due);
    deadlines.set('echo:$message', due, () {
      // Not in [_chain]: a check waits for the radio.
      _echoing = _echoing.then((_) async {
        // Sent again by hand while this waited for its turn: checked later.
        if (!_stopped && _listening[message]?.due == due) await check(message);
      }).catchError((Object e) {
        _log.i('echo_check_failed', {'err': e.runtimeType});
        // Not left open: looked at again soon.
        if (_listening[message]?.due == due) _checkIn(message, payload, const Duration(seconds: 30), check);
      });
    }, wakes: true);
    _wake.sent(message, due);
  }

  void _checksOver(int message) {
    if (_listening.remove(message) == null) return;
    deadlines.cancel('echo:$message');
    _wake.done(message);
  }

  /// The link is gone, and with it what the radio reports meanwhile.
  void _loseChecks() {
    final lost = _listening.keys.toList();
    if (lost.isEmpty) return;
    lost.forEach(_checksOver);
    _inOrder(() async {
      await _persist(() => db.loseEchoChecks(lost));
      _changed({'messages'});
    });
  }

  /// A copy whose end was lost on its way to the phone still says that the
  /// message was repeated.
  void _heardCut(MeshPacket f) {
    if (f.payloadType != PayloadType.grpTxt) return;
    for (final e in _ownPayloads.entries.toList()) {
      if (!HeardPackets.isCutCopy(f, e.value)) continue;
      _checksOver(e.key);
      _inOrder(() => _setEcho(e.key, EchoState.heard));
    }
  }

  Future<bool> _setEcho(int message, String state, {Set<String>? from, bool auto = false}) async {
    final set = await _persist(() => db.setEchoState(message, state, from: from, auto: auto)) ?? false;
    if (set) _changed({'messages'});
    return set;
  }

  /// The message, when it is still in [state] after everything the radio has
  /// heard so far was looked at.
  Future<RadioMessageRow?> _stillSilent(int message, String state) async {
    try {
      // What was heard before the answer comes before it. The phone may have
      // slept, and a link over Wi-Fi may be dead without a sign.
      await client.run(Commands.getTime());
    } on CommandFailed {
      _checksOver(message);
      await _setEcho(message, EchoState.unknown, from: {state});
      return null;
    }
    await _chain;
    final m = await db.message(message);
    if (_listening.containsKey(message) && m?.echoState == state) return m;
    _checksOver(message);
    return null;
  }

  Future<void> _notHeard(int message, String from) async {
    _checksOver(message);
    await _setEcho(message, EchoState.failed, from: {from});
    _log.i('not_repeated');
  }

  Future<void> _checkFirst(int message) async {
    final m = await _stillSilent(message, EchoState.waiting);
    if (m == null) return;
    final settings = await readChannelResend(db);
    final listening = _listening[message];
    if (listening == null) return; // the link was lost just now
    if (!settings.enabled || !canSendAgain(m)) return _notHeard(message, EchoState.waiting);
    _checkIn(message, listening.payload, Duration(seconds: settings.delay), _checkResend);
  }

  Future<void> _checkResend(int message) async {
    final m = await _stillSilent(message, EchoState.waiting);
    if (m == null) return;
    final sent = DateTime.fromMillisecondsSinceEpoch(m.ts * 1000);
    if (_clock().difference(sent) > resendTooLate) return _notHeard(message, EchoState.waiting);
    try {
      await _repeat(m, auto: true);
    } on RadioRefused {
      await _notHeard(message, EchoState.waiting);
    } on CommandFailed {
      _checksOver(message);
      await _setEcho(message, EchoState.unknown, from: {EchoState.waiting});
    }
  }

  Future<void> _checkSecond(int message) async {
    if (await _stillSilent(message, EchoState.resent) != null) await _notHeard(message, EchoState.resent);
  }

  /// The very same packet: who has it already ignores it.
  Future<void> _repeat(RadioMessageRow m, {bool auto = false}) async {
    final gen = _gen;
    await client.run(Commands.sendRaw(m.rawPacket!));
    _log.i('sent_again', {'auto': auto});
    if (!await _setEcho(m.n, EchoState.resent, auto: auto)) return _checksOver(m.n); // heard meanwhile
    final packet = MeshPacket.parse(m.rawPacket!)!;
    if (_reportable(packet)) return _listenFor(m.n, packet, gen, again: true);
    await _setEcho(m.n, EchoState.unknown);
  }

  /// The user wants an own channel message on air once more. Throws
  /// [ActionFailed] or a [CommandFailed].
  Future<void> resend(int message) {
    final run = _echoing.then((_) async {
      if (!_ready) throw const LinkDown('resend', maybeDone: false);
      final m = await db.message(message);
      if (m == null) throw const ActionFailed('not_known');
      if (!canSendAgain(m)) throw const ActionFailed('not_resendable');
      try {
        await _repeat(m);
      } on CommandFailed catch (e) {
        // It may be on air again: none by itself on top of it.
        if (e.maybeDone && _listening.containsKey(message)) {
          _checksOver(message);
          await _setEcho(message, EchoState.unknown);
        }
        rethrow;
      }
    });
    _echoing = run.then<void>((_) {}, onError: (_) {});
    return run;
  }
}

/// An own channel message whose packet is known and fits the command.
bool canSendAgain(RadioMessageRow m) =>
    m.own && m.conversation.startsWith('c:') && m.rawPacket != null && m.rawPacket!.length <= maxRawPacket;
