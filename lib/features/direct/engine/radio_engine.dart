// One radio: owns its link, reads it into the database and sends what waits in
// the outbox. Lives in the foreground service's isolate; in tests, anywhere.
import 'dart:async';
import 'dart:convert';
import 'dart:math' show Random, max, min;
import 'dart:typed_data' show ByteData, Endian, Uint8List;

import 'package:drift/drift.dart' show Value;
import 'package:mc_protocol/mc_protocol.dart';

import '../../../core/backend/cli_rules.dart';
import '../../../core/backend/mesh_backend.dart'
    show ActionFailed, ChannelResendSettings, DmRetryField, NodeType, NotifyProfile, RegionEdit, RepeaterAction, RepeaterRegion, RepeaterRegions;
import '../../../core/log.dart';
import '../../notifications/message_alert.dart';
import '../../notifications/notify_rules.dart';
import '../contact_cleanup.dart';
import '../db/radio_db.dart';
import '../device_secrets.dart';
import '../observer/mqtt.dart';
import '../observer/observer_config.dart';
import '../observer/radio_observer.dart';
import '../settings_library.dart' show LibraryData;
import '../transports/shown_name.dart';
import 'deadlines.dart';
import 'dm_retry.dart';
import 'engine_port.dart' show actionFailedOfRadio;
import 'engine_wake.dart';
import 'heard_packets.dart';

part 'echo_checks.dart';
part 'mesh_questions.dart';
part 'own_radio.dart';
part 'radio_edits.dart';
part 'radio_settings.dart';
part 'repeater_changes.dart';
part 'repeaters.dart';
part 'rooms.dart';

enum EngineLink {
  /// No link; the transport keeps trying.
  connecting,

  /// Linked: messages, then contacts are being read.
  syncing,
  live,

  /// Another radio answers at this address. Nothing was read from it.
  wrongRadio,
}

typedef AlertFn = Future<void> Function(MessageAlert alert, {required bool live});

/// The phone's notification profiles a channel with this id goes by; empty:
/// there is none.
typedef ProfilesFn = Future<List<NotifyProfile>> Function(String id);

/// An own message waits this long for the radio, then for the user.
const outboxStaleAfter = Duration(minutes: 2);

/// Copies stored within this time are told to the screens together.
const copiesDelay = Duration(milliseconds: 500);

/// A try this late is of no use any more (the phone slept, the radio was away).
const retryTooLate = Duration(minutes: 10);

/// The region could not be set, so the message was not sent.
class _ScopeNotSet implements Exception {}

/// The message was delivered or given up while it waited for its turn.
class _NotNeeded implements Exception {}

class RadioEngine with _RadioEdits, _RadioSettings, _OwnRadio, _EchoChecks, _MeshQuestions, _Rooms, _Repeaters, _RepeaterChanges {
  RadioEngine({
    required this.publicKey,
    required this.db,
    required this.secrets,
    required RadioTransport transport,
    this.onLink,
    this.onChanged,
    this.onAlert,
    this.onPacket,
    this.profiles,
    this.notifyDelay = const Duration(milliseconds: 50),
    this.commandTimeout = const Duration(seconds: 5),
    this.answerMargin = const Duration(seconds: 3),
    DateTime Function()? clock,
    EngineWake? wake,
    MqttDial dial = openMqttPipe,
    this.library,
  }) : _clock = clock ?? DateTime.now {
    _wake = WakePlan(wake, _clock);
    deadlines = DeadlineQueue(
        clock: _clock,
        // Also for work that ends after [stop]: no alarm is left behind.
        onNext: (at) => wake?.alarm(_stopped ? null : at?.add(alarmAfter), _onAlarm));
    client = RadioClient(transport,
        onFrame: _onFrame, onUp: _onUp, onDown: _onDown, onStuck: _onStuck, log: _log.i, commandTimeout: commandTimeout);
    observer = RadioObserver(publicKey: publicKey, sign: client.sign, deadlines: deadlines, clock: _clock, dial: dial);
  }

  @override
  final String publicKey;
  @override
  final RadioDb db;
  @override
  final DeviceSecretStore secrets;
  /// The link or its [trouble] changed.
  final void Function(EngineLink link)? onLink;

  /// Tables the engine wrote to, gathered over [notifyDelay].
  final void Function(Set<String> tables)? onChanged;

  /// [live]: it came just now, not out of the queue at a connection.
  final AlertFn? onAlert;

  /// A packet heard, while someone watches ([watchPackets]).
  @override
  final void Function(Map<String, Object?> packet)? onPacket;
  final ProfilesFn? profiles;
  final Duration notifyDelay;
  @override
  final Duration commandTimeout;

  /// Added to the radio's estimate of how long an answer takes.
  @override
  final Duration answerMargin;
  @override
  final DateTime Function() _clock;
  @override
  final _log = Log('radio');

  @override
  late final WakePlan _wake;
  @override
  late final RadioClient client;
  @override
  late final DeadlineQueue deadlines;

  /// The phone's settings, for the MQTT brokers.
  final Future<LibraryData> Function()? library;

  late final RadioObserver observer;
  Future<void> _observing = Future.value();

  /// Reads the settings of the observer (again).
  Future<void> loadObserver() => _observing = _observing.then((_) async {
        if (_stopped) return;
        _observerReadAt = _clock();
        try {
          final s = await readObserverSettings(db, library ?? () async => const LibraryData(), secrets);
          observer.configure(s);
          _advertEvery = s.advertEvery;
          await _planAdvert();
        } catch (e) {
          _log.i('observer_not_read', {'err': e.runtimeType}); // goes on as it was
        }
      });

  /// The list of brokers may have been refreshed from a server while no screen
  /// of this radio was there to say so.
  static const _observerReadEvery = Duration(minutes: 10);
  DateTime? _observerReadAt;

  // ---- scheduled flood adverts, as the observer of mc-webui has them

  Duration? _advertEvery;
  DateTime? _advertNotBefore;
  static const _advertKey = 'observer:advert';

  /// Works out when the next one is due. Without the radio there is none: the
  /// next session asks again.
  @override
  Future<void> _planAdvert() async {
    final DateTime? due;
    try {
      due = await _advertDue();
    } catch (e) {
      return _log.i('advert_not_planned', {'err': e.runtimeType});
    }
    if (_advertQueued) return; // planned again when that one is over
    if (due == null || !_ready || _stopped) return deadlines.cancel(_advertKey);
    var soonest = _clock().add(const Duration(minutes: 1));
    if (_advertNotBefore case final t? when t.isAfter(soonest)) soonest = t;
    deadlines.set(_advertKey, due.isBefore(soonest) ? soonest : due, () => unawaited(_scheduledAdvert()));
  }

  /// Null: there are none.
  Future<DateTime?> _advertDue() async {
    final last = _lastAdvert ?? await db.getMetaInt(_lastAdvertMeta) ?? 0;
    final every = _advertEvery;
    if (every == null) return null;
    // One "sent in the future" (the phone's clock was wrong) does not count.
    return last > _now ? _clock() : DateTime.fromMillisecondsSinceEpoch(last * 1000).add(every);
  }

  bool _advertQueued = false;

  Future<void> _scheduledAdvert() async {
    if (!_ready || _stopped || _advertQueued) return;
    _advertQueued = true;
    try {
      // It may have waited behind other work, or for an advert of the user's own.
      await _sendAdvert(
          flood: true,
          unless: () async {
            final due = await _advertDue();
            return due == null || due.isAfter(_clock());
          });
      _log.i('scheduled_advert');
    } catch (e) {
      _log.i('advert_failed', {'err': e.runtimeType});
      _advertNotBefore = _clock().add(const Duration(minutes: 10));
    }
    _advertQueued = false;
    await _planAdvert();
  }

  EngineLink _link = EngineLink.connecting;
  @override
  EngineLink get link => _link;

  /// Why it does not connect, as far as known.
  LinkTrouble? get trouble => _trouble;
  LinkTrouble? _trouble;

  /// Grows with every link change: work of an older session stops.
  @override
  int _gen = 0;
  @override
  bool _stopped = false;

  /// Commands may go out: the radio is the right one and knows our version.
  @override
  bool _ready = false;

  /// The start of this link.
  @override
  DateTime? _upSince;

  /// It is the right radio.
  @override
  bool _identified = false;

  /// The queue was empty once in this session: what comes now is live.
  @override
  bool _drained = false;
  @override
  int _protocol = 0;

  /// The contacts were read in this session.
  @override
  bool _contactsRead = false;
  @override
  String _selfName = '';
  @override
  int _maxChannels = 8;
  @override
  final _slots = <int, ({String id, String name, List<int> secret})>{};

  /// Bytes per hop in the packets the radio sends.
  @override
  int _hashSize = 1;
  final _earlyAcks = <int, DateTime>{};
  late final _air = HeardPackets(publicKey);

  @override
  int get _now => _clock().millisecondsSinceEpoch ~/ 1000;

  Future<void> start() async {
    // Given to the radio by a run that ended before the answer.
    for (final r in await db.outboxIn(OutboxState.taken)) {
      await db.moveOutbox(r.clientId, from: {OutboxState.taken}, to: OutboxState.unknown, error: 'radio_timeout');
    }
    for (final d in await db.openDeliveries()) {
      _awaitDelivery(d.message, d.dueAt);
    }
    // Nobody listened since the last run.
    await db.loseEchoChecks();
    _changed({'outbox', 'messages'});
    await client.start();
  }

  Future<void> stop() async {
    _stopped = true;
    _gen++;
    _ready = false;
    final observed = observer.stop();
    _loseQuestions();
    deadlines.clear();
    _wake.clear();
    await client.stop();
    // Let what already came be stored: the radio no longer has it.
    await _draining;
    await _sending;
    await _readingContacts;
    await _editing;
    await _retries;
    await _echoing;
    // What runs there may add to it.
    for (Future<void>? done; !identical(done, _chain);) {
      await (done = _chain);
    }
    await _autoLogin;
    await observed;
    await _observing;
    if (_copiesNotify != null) _tellCopies();
    _notify?.cancel();
    _flushChanged();
  }

  DateTime? _heardAt, _wrongAt;

  /// About once a minute while the phone is awake.
  void heartbeat() {
    deadlines.tick();
    unawaited(_keepClock());
    _loginWhenDue();
    final read = _observerReadAt;
    if (_ready && read != null && _clock().difference(read).abs() >= _observerReadEvery) unawaited(loadObserver());
    final wrong = _wrongAt;
    if (wrong != null && _clock().difference(wrong) > const Duration(minutes: 5)) kick('wrong radio');
    // A radio that lost power over Wi-Fi closes nothing: only a question left
    // without an answer shows it (the client then resets the link).
    final heard = _heardAt;
    if (_ready && heard != null && _clock().difference(heard) >= const Duration(seconds: 50)) {
      client.run(Commands.getTime()).then<void>((_) => _heardAt = _clock(), onError: (_) {});
    }
  }

  /// The phone was woken for a deadline.
  void _onAlarm() {
    if (_stopped) return;
    final due = deadlines.next;
    _log.i('alarm', {'late': due == null ? null : _clock().difference(due).inSeconds});
    deadlines.woken();
  }

  /// Try to connect now (network back, the user asks).
  void kick(String why, {bool byUser = false}) {
    if (_wrongAt != null && !_stopped) {
      // The link was closed; the right radio may be there now.
      _wrongAt = null;
      _setLink(EngineLink.connecting);
      unawaited(client.start());
      return;
    }
    client.transport.kick(why, byUser: byUser);
  }

  /// Repeats a database write until it works: what it holds exists nowhere
  /// else. Logs the type only, as the error's text holds the values.
  @override
  Future<T?> _persist<T>(Future<T> Function() write) async {
    for (var n = 1;; n++) {
      try {
        return await write();
      } catch (e) {
        _log.i('write_failed', {'err': e.runtimeType, 'n': n});
        if (_stopped) return null;
        await Future<void>.delayed(Duration(seconds: backoffSeconds(n)));
      }
    }
  }

  void _setLink(EngineLink l, [LinkTrouble? trouble]) {
    if (l == _link && trouble == _trouble) return;
    _link = l;
    _trouble = trouble;
    onLink?.call(l);
  }

  void _onStuck(LinkTrouble t) {
    _log.i('stuck', {'why': t.name});
    if (_link == EngineLink.connecting) _setLink(_link, t);
  }

  // ------------------------------------------------------------- the session

  void _onUp() {
    final gen = ++_gen;
    _drained = _ready = _contactsRead = _identified = false;
    _clockCheckedAt = null;
    _upSince = _clock();
    observer.radioDown(); // also when the link was only replaced
    _loseQuestions();
    _heardAt = _clock();
    _setLink(EngineLink.syncing);
    unawaited(_session(gen));
  }

  void _onDown(String reason) {
    _gen++;
    _ready = _identified = false;
    _air.linkLost();
    observer.radioDown();
    _loseChecks();
    _loseQuestions();
    _inOrder(_postHeld); // without the names, better than never
    _log.i('link_down', {'why': reason});
    if (_link != EngineLink.wrongRadio) _setLink(EngineLink.connecting);
  }

  Future<void> _session(int gen) async {
    final sw = Stopwatch()..start();
    try {
      final self = await _hello(gen);
      if (self == null || gen != _gen) return;
      if (self.publicKey != publicKey) {
        await _otherRadio();
        return;
      }
      _identified = true;
      unawaited(loadObserver());
      final device = await client.run(Commands.deviceQuery());
      await db.setMeta('public_key', publicKey);
      await _adopt(self, device);
      _maxChannels = device.maxChannels ?? 8;
      // A region of an earlier client may still be set.
      _scopeLeft = true;
      await _dropScope();
      await _readDefaultScope();
      await _readChannels(device.maxChannels ?? 8, gen);
      if (gen != _gen) return;
      _ready = true;
      _log.i('ready', {'ms': sw.elapsedMilliseconds, 'protocol': device.protocol, 'channels': _slots.length});
      await _draining; // one of the session before may still be storing
      await _checkRestart(); // before the messages, which show who still sends
      await _drain();
      if (gen != _gen) return;
      kickOutbox();
      observer.radioUp(); // after the messages, which come first
      unawaited(_planAdvert());
      _resumeRetries();
      _putPathsBack();
      await _readContacts(gen);
      if (gen == _gen) {
        _contactsRead = true;
        await _postHeld();
        _setLink(EngineLink.live);
        unawaited(_keepClock().then((_) => _loginWhenDue()));
      }
      _log.i('synced', {'ms': sw.elapsedMilliseconds});
      _failedSessions = 0;
    } on LinkDown {
      // _onDown has it
    } catch (e) {
      _log.i('session_failed', {'err': e.runtimeType});
      if (gen != _gen || _stopped) return;
      // A full storage fails every session: less and less often.
      await Future<void>.delayed(Duration(seconds: backoffSeconds(++_failedSessions)));
      if (gen == _gen && !_stopped) await client.transport.reset('session');
    }
  }

  int _failedSessions = 0;

  /// The radio at this address has another key: its link is let go.
  @override
  Future<void> _otherRadio() async {
    _log.i('wrong_radio');
    _wrongAt = _clock();
    _setLink(EngineLink.wrongRadio);
    _onDown('other radio');
    await client.stop();
  }

  /// What the radio says of itself, for the engine and for the screens.
  @override
  Future<void> _adopt(SelfInfo self, DeviceInfo device) async {
    _selfName = self.name;
    _hashSize = device.pathHashSize;
    _protocol = device.protocol;
    _manualAdd = self.manualAdd;
    _manualUnsure = false;
    observer.radioIs(self, device);
    await db.setMeta('self', jsonEncode({
      'name': self.name,
      'lat': self.lat,
      'lon': self.lon,
      'model': device.model,
      'version': device.version,
      'hashSize': device.pathHashSize,
      'maxContacts': device.maxContacts,
      'maxChannels': device.maxChannels,
      'txPower': self.txPower,
      'maxTxPower': self.maxTxPower,
      'freqKhz': self.freqKhz,
      'bwHz': self.bwHz,
      'sf': self.sf,
      'cr': self.cr,
      'advertLocation': self.advertLocation,
      'telemetry': self.telemetry,
      'manualAdd': self.manualAdd,
      'multiAcks': self.multiAcks,
      'ownPin': device.hasOwnPin,
      'protocol': device.protocol,
    }));
    _changed({'meta'});
  }

  /// While the link is being encrypted commands get lost: repeated soon.
  Future<SelfInfo?> _hello(int gen) async {
    for (var i = 1;; i++) {
      try {
        return await client.run(Commands.appStart('mc-app'));
      } on CommandTimeout {
        if (gen != _gen) return null;
        if (i >= 15) rethrow;
      }
    }
  }

  Future<void> _readChannels(int count, int gen) async {
    final found = <int, ({String id, String name, List<int> secret})>{};
    for (var i = 0; i < count; i++) {
      final c = await _channel(i);
      if (gen != _gen) return;
      if (c != null) found[i] = c;
    }
    _slots
      ..clear()
      ..addAll(found);
    for (final c in found.values) {
      final hex = toHex(c.secret);
      await _keepKey(c.id, hex);
    }
    await db.replaceChannelSlots({for (final e in found.entries) e.key: (id: e.value.id, name: e.value.name)});
    _changed({'channels'});
  }

  /// A failure costs nothing now: the radio gives the key at every session.
  @override
  Future<void> _keepKey(String channelId, String hex) async {
    try {
      if (await secrets.channelKey(publicKey, channelId) != hex) {
        await secrets.writeChannelKey(publicKey, channelId, hex);
      }
    } catch (e) {
      _log.i('key_not_kept', {'err': e.runtimeType});
    }
  }

  @override
  Future<({String id, String name, List<int> secret})?> _channel(int slot) async {
    for (var tries = 0;; tries++) {
      try {
        final c = await client.run(Commands.getChannel(slot));
        if (c.isEmpty) return null;
        return (id: channelIdOf(secret: c.secret)!, name: c.name, secret: c.secret as List<int>);
      } on RadioRefused {
        return null; // fewer slots than announced
      } on CommandTimeout {
        if (tries >= 2) rethrow;
      }
    }
  }

  // ------------------------------------------------------------- receiving

  @override
  Future<void> _chain = Future.value();

  /// Frames that came on their own, one after another.
  @override
  void _inOrder(Future<void> Function() work) {
    _chain = _chain.then((_) => work()).catchError((Object e) {
      _log.i('frame_failed', {'err': e.runtimeType});
    });
  }

  void _onFrame(RadioFrame f) {
    _heardAt = _clock();
    // An answer may be the very thing an overdue deadline waits for.
    if (_MeshQuestions._isAnswer(f)) _offerAnswer(f);
    if (f is! SendConfirmed) deadlines.tick();
    switch (f) {
      case MessageWaiting():
        if (_ready) unawaited(_drain());
      case QueuedMessage():
        _log.i('late_message'); // its command had given up
        _inOrder(() => _keep(f));
      case SendConfirmed(:final ack):
        _inOrder(() async {
          await _acknowledged(ack);
          deadlines.tick();
        });
      case AdvertPush(:final publicKey):
        _readAgain(publicKey, heard: true);
      case NewAdvertPush(:final contact):
        if (_heardNew.length > 300) _heardNew.clear();
        _heardNew[contact.publicKey] = contact;
        _readAgain(contact.publicKey, heard: true);
      case PathUpdatedPush(:final publicKey):
        _readAgain(publicKey);
      case ContactDeletedPush(:final publicKey):
        _inOrder(() => _offDevice(publicKey));
      case RxLog():
        _heardPacket(f);
      default:
        break;
    }
  }

  void _heardPacket(RxLog f) {
    // A cut one has a wrong hash; another radio's are not ours.
    if (!_identified) return;
    observer.heard(f);
    final p = MeshPacket.parse(f.raw);
    _showPacket(f, p);
    if (p == null) return;
    if (f.cut) return _heardCut(p);
    if (_ready && p.payloadType == PayloadType.grpTxt && !_ourChannel(p.payload.first)) return;
    if (_air.add(HeardPacket(p, at: _now, snr: f.snr, rssi: f.rssi))) _fileCopies(p.hash);
  }

  final _channelHashes = <String, int>{};

  /// Most packets of a busy mesh belong to channels this radio does not have.
  bool _ourChannel(int hash) => _slots.values
      .any((c) => c.secret.isNotEmpty && _channelHashes.putIfAbsent(c.id, () => channelHash(c.secret)) == hash);

  Timer? _copiesNotify;

  /// Copies come one after another for seconds, and each notice makes an open
  /// chat read all its messages again.
  void _tellCopies() {
    _copiesNotify?.cancel();
    _copiesNotify = null;
    _changed({'copies'});
  }

  /// Stores what was heard of a packet with its message, if that is there.
  /// Called for every copy heard and for every message stored, and always in
  /// [_chain]: whichever comes last finds the other.
  void _fileCopies(String hash) => _inOrder(() async {
        final heard = _air.copiesOf(hash);
        if (heard.isEmpty) return;
        final stored = await _persist(() => db.storeCopies(hash, heard.first.packet.toBytes(), [
          for (final h in heard)
            (path: toHex(h.packet.path), hashSize: h.packet.pathLen.hashSize, snr: h.snr, rssi: h.rssi, at: h.at),
        ]));
        if (stored == null) return;
        _checksOver(stored.n);
        _air.remove(heard);
        _copiesNotify ??= Timer(copiesDelay, _tellCopies);
      });

  /// Nodes the radio did not add when it heard them, in this session.
  @override
  final _heardNew = <String, RadioContact>{};

  Future<bool>? _draining;
  bool _drainAgain = false;

  /// Takes messages out of the radio's queue until it is empty. Each is
  /// stored before the next is asked for: the radio has forgotten it. False: some
  /// may still be there.
  @override
  Future<bool> _drain() {
    _drainAgain = true;
    return _draining ??= _drainLoop().whenComplete(() => _draining = null);
  }

  Future<bool> _drainLoop() async {
    final gen = _gen;
    var lost = 0;
    try {
      while (gen == _gen && _drainAgain) {
        _drainAgain = false;
        while (gen == _gen) {
          final QueueReply r;
          try {
            r = await client.run(Commands.syncNext());
          } on CommandTimeout {
            // Its answer, and the message in it, may be lost for good.
            _log.i('sync_next_lost');
            if (++lost > 3) return false;
            // Behind the client's barrier: a late answer is here by now, and
            // is stored before the next message is asked for.
            await client.run(Commands.getTime());
            await _chain;
            continue;
          }
          if (r is! QueuedMessage) break;
          final QueuedMessage m = r;
          await _keep(m);
        }
        if (gen != _gen) return false;
        _drained = true;
        // In the loop: a push during this write asks for another round.
        await db.setMeta('drained_at', _now);
      }
      return gen == _gen;
    } on CommandFailed catch (e) {
      _log.i('drain_stopped', {'err': e.runtimeType});
    } catch (e) {
      _log.i('drain_failed', {'err': e.runtimeType});
    }
    return false;
  }

  /// Its packet is looked for once, before the write that may be repeated. Not
  /// for what waited in the radio: a newer packet could be taken for its own.
  Future<void> _keep(QueuedMessage q) {
    final heard = q is DirectMessage && _drained ? _air.takeDirect(q, _now) : null;
    return _persist(() => _store(q, heard));
  }

  Future<void> _store(QueuedMessage q, HeardPacket? heard) async {
    if (q is! TextMessage) return; // binary channel data has no use here yet
    // The answer of a node's console, never a message: it can hold a password.
    if (q is DirectMessage && q.txtType == TxtType.cliData) {
      return _consoleAnswer(q, live: _drained);
    }
    final live = _drained;
    final channel = q is ChannelMessage ? _slots[q.slot] ?? await _unknownSlot(q.slot) : null;
    var hash = heard?.packet.hash;
    late String conversation, title;
    String? profileId;
    var quiet = false;
    String? room;
    // One transaction: a contact stored between the look-up and the message
    // would leave the message under its key prefix.
    final row = await db.transaction(() async {
      var body = q.text;
      String? sender, author;
      switch (q) {
        case ChannelMessage():
          final c = channel!;
          conversation = 'c:${c.id}';
          title = c.name;
          (sender, body) = q.senderAndText;
          if (!q.cut && c.secret.isNotEmpty) {
            hash = packetHash(PayloadType.grpTxt, channelTextPayload(c.secret, q.senderTs, q.text, txtType: q.txtType));
          }
          final set = await db.channel(c.id);
          profileId = set?.notifyProfile;
          quiet = (set?.muted ?? false) || (sender != null && await db.isNameBlocked(sender));
        case DirectMessage(:final senderPrefix):
          final from = await db.contactByPrefix(senderPrefix);
          conversation = 'd:${from?.publicKey ?? senderPrefix}';
          title = from?.name ?? senderPrefix;
          author = q.author;
          if (author != null) sender = (await db.contactByPrefix(author))?.name ?? author;
          quiet = (from?.blocked ?? false) || (from?.muted ?? false);
          if (from?.type == NodeType.room.code) room = from!.publicKey;
      }
      return db.storeMessage(RadioMessagesCompanion.insert(
        conversation: conversation,
        // The whole text of the packet: an own channel message heard again has
        // the same key as when it was sent.
        dedup: dedupKey(conversation, q.senderTs, q.txtType, q.text, author: author),
        body: body,
        ts: (room == null ? null : await _oldPostTime(room!, q.senderTs)) ?? (live ? _now : await _queuedTime(q.senderTs)),
        senderTs: q.senderTs,
        sender: Value(sender),
        txtType: Value(q.txtType),
        hops: Value(q.pathLen.hops),
        // By a direct route the radio does not tell it.
        hashSize: Value(q.pathLen.direct ? null : q.pathLen.hashSize),
        snr: Value(q.snr),
        cut: Value(q.cut),
        packetHash: Value(hash),
        rssi: Value(heard?.rssi),
      ));
    });
    if (hash != null) _fileCopies(hash!);
    _changed({'messages'});
    _log.i('message', {'kind': conversation.substring(0, 1), 'live': live, 'new': row != null, 'cut': q.cut});
    if (room != null) await _roomHeard(room!, _now);
    if (row == null || quiet) return;
    if (room != null && await _isBacklog(room!, q.senderTs)) return;
    if (profileId != null && !await _asksAttention(row, profileId!)) return;
    // Messages are read before the contacts: an alert from a key not known yet
    // waits for them, so it can say who wrote.
    if (conversation.length == 2 + 12 && !_contactsRead) {
      _held.add((row.n, live));
      return;
    }
    await _post(row, title, live: live);
  }

  /// Whether it passes the channel's profile. One that is gone or cannot be
  /// read holds nothing back, nor does a message whose lost end may have passed.
  Future<bool> _asksAttention(RadioMessageRow row, String profileId) async {
    try {
      final p = await profiles?.call(profileId) ?? const [];
      return row.cut || anyProfileMatches(p, sender: row.sender ?? '', text: row.body, ownName: _selfName);
    } catch (e) {
      _log.i('profile_unread', {'err': e.runtimeType});
      return true;
    }
  }

  final _held = <(int, bool)>[];

  Future<void> _postHeld() async {
    final held = List.of(_held);
    _held.clear();
    for (final (n, live) in held) {
      final row = await db.message(n); // under its contact now, if there is one
      if (row == null) continue;
      final c = await db.contact(row.conversation.substring(2));
      if ((c?.blocked ?? false) || (c?.muted ?? false)) continue;
      await _post(row, c?.name ?? row.conversation.substring(2), live: live);
    }
  }

  Future<void> _post(RadioMessageRow row, String title, {required bool live}) async {
    final channel = row.conversation.startsWith('c:');
    try {
      await onAlert?.call(
        MessageAlert(
          message: '${channel ? 'cm' : 'dm'}:${row.n}',
          conversation: row.conversation,
          title: title,
          preview: String.fromCharCodes(row.body.runes.take(120)),
          sender: row.sender ?? (channel ? '' : title),
          group: channel || row.txtType == TxtType.signedPlain,
          sound: true,
          ts: row.ts,
        ),
        live: live,
      );
    } catch (e) {
      _log.i('alert_failed', {'err': e.runtimeType});
    }
  }

  /// A queued message does not say when it came: the sender's time, kept
  /// between the last moment the queue was empty and now.
  Future<int> _queuedTime(int senderTs) async {
    final now = _now;
    final from = await db.getMetaInt('drained_at') ?? 0;
    return senderTs.clamp(from > now ? now : from, now);
  }

  /// A message from a slot that was empty when the channels were read.
  Future<({String id, String name, List<int> secret})> _unknownSlot(int slot) async {
    ({String id, String name, List<int> secret})? c;
    try {
      c = await _channel(slot);
    } on CommandFailed {
      // the message must be stored all the same
    }
    if (c == null) return (id: channelIdOf(name: 'slot $slot')!, name: 'slot $slot', secret: const <int>[]);
    _slots[slot] = c;
    await _keepKey(c.id, toHex(c.secret));
    await db.replaceChannelSlots({for (final e in _slots.entries) e.key: (id: e.value.id, name: e.value.name)});
    _changed({'channels'});
    return c;
  }

  // ------------------------------------------------------------- contacts

  /// One listing after another: they share [_removed] and [_listing].
  Future<void> _readContacts(int gen) {
    final run = _reading.then((_) => gen == _gen ? _readContactsNow(gen) : null);
    _reading = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _readContactsNow(int gen) async {
    final since = await db.getMetaInt('contacts_since');
    final fullAt = await db.getMetaInt('contacts_full_at');
    // The radio's clock went back (a reboot without a battery clock): changes
    // since then carry times before [since] and would be missed.
    final clock = (await client.run(Commands.getTime())).seconds;
    final all = since == null || fullAt == null || _now - fullAt > 24 * 3600 || clock < since;
    final before = all ? await db.keysOnDevice() : const <String>{};
    final got = <RadioContact>[];
    final ContactListing l;
    _removed.clear();
    _listing = true;
    try {
      l = await client.listContacts(all ? 0 : since, got.add);
    } finally {
      _listing = false;
      // What came is good, also when the listing broke off; but one taken off
      // the radio meanwhile may have been listed before.
      await _putContacts([for (final c in got) if (!_removed.contains(c.publicKey)) c]);
    }
    if (gen != _gen) return;
    if (all) {
      // Not listed: deleted, or its frame was lost. The radio is asked.
      for (final key in before.difference({for (final c in got) c.publicKey})) {
        await _contactChanged(key);
        if (gen != _gen) return;
      }
      await db.setMeta('contacts_full_at', _now);
      await db.setMeta('contacts_since', l.lastMod);
    } else if (l.lastMod > since) {
      await db.setMeta('contacts_since', l.lastMod);
    }
    _log.i('contacts', {'full': all, 'total': l.total, 'got': l.received});
  }

  /// Contacts are being listed. Their rows are written at the end.
  @override
  bool _listing = false;

  /// Taken off the radio since the last listing began.
  final _removed = <String>{};

  @override
  Future<void> _offDevice(String key) async {
    _removed.add(key);
    await db.setOffDevice(key);
    _changed({'contacts'});
  }

  Future<void> _putContacts(List<RadioContact> list) async {
    if (list.isEmpty) return;
    await db.transaction(() async {
      for (final c in list) {
        await db.putContact(_row(c));
      }
    });
    _changed({'contacts', 'messages', 'read_markers', 'drafts', 'outbox'});
  }

  /// [edited]: changed by this app, which moves the radio's change time but
  /// does not mean that the contact was heard. The time is remembered, as every
  /// later listing brings it again.
  @override
  RadioContactsCompanion _row(RadioContact c, {bool heard = false, bool edited = false}) => RadioContactsCompanion.insert(
        publicKey: c.publicKey,
        name: c.name,
        type: c.type,
        flags: Value(c.flags),
        lastAdvert: Value(c.lastAdvert == 0 ? null : c.lastAdvert),
        lastSeen: heard ? Value(_now) : const Value.absent(),
        firstSeen: Value(_now),
        lat: Value(c.lat),
        lon: Value(c.lon),
        path: Value(c.outPathLen == null ? null : c.path),
        hops: Value(c.outPathLen?.hops),
        hashSize: Value(c.outPathLen?.hashSize),
        onDevice: const Value(true),
        pending: const Value(false),
        lastMod: edited ? const Value.absent() : Value(c.lastMod == 0 ? null : c.lastMod),
        editedMod: edited && !heard ? Value(c.lastMod) : const Value.absent(),
      );

  final _contactsToRead = <String, bool>{};
  Future<void>? _readingContacts;

  /// Not in [_chain]: it waits for a running listing (20 s over BLE), and
  /// acknowledgements must not.
  void _readAgain(String key, {bool heard = false}) {
    _contactsToRead[key] = heard || (_contactsToRead[key] ?? false);
    _readingContacts ??= () async {
      while (_contactsToRead.isNotEmpty && !_stopped) {
        final k = _contactsToRead.keys.first;
        await _contactChanged(k, heard: _contactsToRead.remove(k)!);
      }
    }()
        .catchError((Object e) => _log.i('contact_failed', {'err': e.runtimeType}))
        .whenComplete(() => _readingContacts = null);
  }

  /// Reads one contact again. The radio not knowing it is the only proof
  /// that it was deleted.
  @override
  Future<void> _contactChanged(String key, {bool heard = false, bool edited = false}) async {
    try {
      final c = (await client.run(Commands.getContact(key))).contact;
      _heardNew.remove(key);
      await db.putContact(_row(c, heard: heard, edited: edited));
    } on RadioRefused catch (e) {
      if (e.code != ErrCode.notFound) return;
      await _offDevice(key);
      final advert = _heardNew[key];
      if (heard && advert != null) {
        await db.putHeard(_row(advert, heard: true, edited: true), autoIgnore: await db.getMeta('auto_ignore') == '1');
      }
    } on CommandFailed {
      return; // the next listing has it
    }
    _changed({'contacts', 'messages', 'read_markers', 'drafts', 'outbox'});
  }

  // ------------------------------------------------------------- sending

  @override
  Future<void>? _sending;
  bool _sendAgain = false;

  /// The outbox has something new.
  @override
  void kickOutbox() {
    _sendAgain = true;
    _sending ??= _sendLoop().catchError((Object e) {
      _log.i('send_loop_failed', {'err': e.runtimeType});
    }).whenComplete(() => _sending = null);
  }

  Future<void> _sendLoop() async {
    while (_sendAgain && !_stopped) {
      _sendAgain = false;
      for (final r in await db.outboxIn(OutboxState.waiting)) {
        if (_clock().millisecondsSinceEpoch - r.createdAt > outboxStaleAfter.inMilliseconds) {
          await db.moveOutbox(r.clientId, from: {OutboxState.waiting}, to: OutboxState.stalled, error: 'radio_offline');
        } else if (_ready && !await _roomBusy(r.conversation)) {
          await _withName(() => _sendOne(r));
        } else {
          deadlines.set('stale', DateTime.fromMillisecondsSinceEpoch(r.createdAt).add(outboxStaleAfter + const Duration(seconds: 1)), kickOutbox);
        }
        _changed({'outbox'});
      }
    }
  }

  Future<void> _sendOne(RadioOutboxRow r) async {
    // The user may have discarded it meanwhile.
    if (!await db.moveOutbox(r.clientId, from: {OutboxState.waiting}, to: OutboxState.taken)) return;
    Future<void> end(String state, String error) =>
        _persist(() => db.moveOutbox(r.clientId, from: {OutboxState.taken}, to: state, error: error));
    // Two equal channel messages in one second would be one packet on air.
    final last = await db.lastOwnSenderTs(r.conversation);
    var ts = _now > last ? _now : last + 1;
    if (r.conversation.startsWith('d:')) {
      final key = r.conversation.substring(2);
      if ((await db.contact(key))?.type == NodeType.room.code) {
        final s = await db.session(key);
        final refused = _Rooms._postRefused(s);
        if (refused != null) return await end(OutboxState.failed, refused);
        ts = max(ts, (s!.floorTs ?? 0) + 1);
      }
    }
    final base = RadioMessagesCompanion.insert(
        conversation: r.conversation, dedup: '', body: r.body, ts: _now, senderTs: ts, own: const Value(true));
    try {
      if (r.conversation.startsWith('c:')) {
        final slot = _slots.entries.where((e) => 'c:${e.value.id}' == r.conversation).firstOrNull;
        if (slot == null) return await end(OutboxState.failed, 'not_found');
        final onAir = '$_selfName: ${r.body}';
        final region = (await db.channel(slot.value.id))?.region;
        final scope = region == null ? null : regionKey(region);
        late final MeshPacket packet;
        late final int gen;
        await _transmit(() {
          // Now, as the radio's default may change while others are sent.
          packet = MeshPacket.channelText(channelTextPayload(slot.value.secret, ts, onAir),
              scopeKey: scope ?? _defaultScope, hashSize: _hashSize);
          gen = _gen;
          return Commands.sendChannel(slot.key, ts, r.body);
        }, scope: scope, needsDefault: scope == null);
        final raw = packet.toBytes(), told = _EchoChecks._reportable(packet);
        final m = await _persist(() async => db.confirmSent(
            r.clientId,
            base.copyWith(
              dedup: Value(dedupKey(r.conversation, ts, TxtType.plain, onAir)),
              sender: Value(_selfName),
              packetHash: Value(packet.hash),
              rawPacket: Value(raw),
              region: Value(await db.regionOf(raw)),
              echoState: Value(told ? EchoState.waiting : EchoState.unknown),
            ),
            now: _clock().millisecondsSinceEpoch));
        if (m == null) return; // stopped
        if (told) _listenFor(m.n, packet, gen);
        _fileCopies(packet.hash); // a repeater can be faster than the database
      } else {
        final key = r.conversation.substring(2);
        if (key.length != 64) return await end(OutboxState.failed, 'recipient_unknown');
        final to = await db.contact(key);
        final plan = RetryPlan.of(await readDmRetry(db),
            path: to?.path,
            hashSize: to?.hashSize,
            keepPath: to?.noAutoFlood ?? false,
            saved: await db.savedPathRows(key));
        final sent = await _transmit(() => Commands.sendDirect(key, ts, r.body));
        final now = _clock().millisecondsSinceEpoch;
        final due = now + _wait(sent.timeoutMs, plan.interval).inMilliseconds;
        final m = await _persist(() => db.confirmSent(
            r.clientId,
            base.copyWith(
              dedup: Value(dedupKey(r.conversation, ts, TxtType.plain, r.body, author: 'own')),
              deliveryStatus: const Value('pending'),
              deliveryAttempt: const Value(1),
              deliveryMaxAttempts: Value(plan.attempts),
              deliveryPath: Value(to?.path),
              deliveryHashSize: Value(to?.hashSize),
            ),
            ack: sent.ack,
            dueAt: due,
            floodFrom: plan.floodFrom,
            legs: plan.legs,
            now: now));
        if (m == null) return; // stopped: "unknown" at the next start
        _awaitDelivery(m.n, due);
        _wake.sent(m.n, DateTime.fromMillisecondsSinceEpoch(due));
        // The answer can be faster than the database. In the chain: it may be
        // looking for the message at this moment.
        _inOrder(() async {
          if (_earlyAcks.remove(sent.ack) != null) await _acknowledged(sent.ack);
        });
      }
      _changed({'messages', 'acks', 'deliveries'});
      _log.i('sent', {'kind': r.conversation.substring(0, 1)});
    } on _ScopeNotSet {
      // Without a region of its own it is the one before that stayed.
      final own = r.conversation.startsWith('c:') && (await db.channel(r.conversation.substring(2)))?.region != null;
      await end(OutboxState.failed, own ? 'scope_timeout' : 'radio_rejected');
    } on RadioRefused catch (e) {
      await end(OutboxState.failed, e.code == ErrCode.notFound ? 'not_found' : 'radio_rejected');
    } on CommandFailed catch (e) {
      // Not written to the link: surely not sent, so it waits again.
      await (e.maybeDone ? end(OutboxState.unknown, 'radio_timeout') : end(OutboxState.waiting, 'radio_offline'));
    }
  }

  Future<void> _transmitting = Future.value();

  /// A region may still be set for the next sends.
  bool _scopeLeft = false;

  /// The key of the radio's default region; null: none.
  List<int>? _defaultScope;

  /// False: it may have changed since it was read.
  bool _defaultKnown = false;

  /// Sends a message into the region with key [scope], or the radio's default.
  /// One after another: a region set on the radio counts for everything it
  /// sends, also direct messages and its own answers, so it is taken back at
  /// once.
  ///
  /// [message] is made when its turn comes. [needsDefault]: it has to know the
  /// radio's default region.
  @override
  Future<T> _transmit<T extends RadioFrame>(RadioCommand<T> Function() message,
      {List<int>? scope, bool needsDefault = false}) {
    final sent = _transmitting.then((_) async {
      if (scope == null) {
        await _beforeSend(_dropScope);
        if (needsDefault && !_defaultKnown) await _beforeSend(_readDefaultScope);
      } else {
        _scopeLeft = true;
        await _beforeSend(() => client.run(Commands.setFloodScope(scope)));
      }
      // It may have changed its key, or be about to, while this waited.
      if (!_ready) throw const LinkDown('send', maybeDone: false);
      return client.run(message());
    });
    _transmitting = sent.then<void>((_) {}, onError: (_) {}).then((_) async {
      if (scope == null) return;
      try {
        await _dropScope();
      } catch (e) {
        _log.i('scope_left', {'err': e.runtimeType}); // the next send does it
      }
    });
    return sent;
  }

  /// The region comes before the message: when it fails, nothing was sent.
  Future<void> _beforeSend(Future<void> Function() set) async {
    for (var tries = 0;; tries++) {
      try {
        return await set();
      } on CommandTimeout {
        if (tries > 0) throw _ScopeNotSet();
      } on RadioRefused {
        throw _ScopeNotSet();
      } on LinkDown {
        throw const LinkDown('set_scope', maybeDone: false);
      }
    }
  }

  Future<void> _dropScope() async {
    if (!_scopeLeft) return;
    try {
      await client.run(Commands.clearFloodScope());
    } on RadioRefused {
      // firmware before regions
    }
    _scopeLeft = false;
  }

  Future<void> _readDefaultScope() async {
    _defaultKnown = false;
    DefaultScope d;
    try {
      d = await client.run(Commands.getDefaultScope());
    } on RadioRefused {
      d = const DefaultScope(null, []); // firmware before 1.15
    }
    final name = d.name;
    _defaultScope = name == null ? null : d.key;
    _defaultKnown = true;
    // One set by another app joins the list. Not one whose key is not made of
    // its name: the list could not say what it means.
    final known = name != null && isValidRegionName(name) && bytesEqual(regionKey(name), d.key);
    await db.setDefaultRegion(known ? name : null);
    await db.setMeta('unlisted_scope', known ? null : name);
    _changed({'regions', 'messages'});
  }

  /// Makes region [name] the radio's default; null: none. No message is sent
  /// meanwhile: its packet is remembered with the region it went into.
  Future<void> setDefaultRegion(String? name) => _edit(() {
        return _untransmitted(() => _setDefault(name));
      });

  /// Runs [work] while nothing is being sent.
  @override
  Future<T> _untransmitted<T>(Future<T> Function() work) {
    final run = _transmitting.then((_) => work());
    _transmitting = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _setDefault(String? name) async {
    _defaultKnown = false;
    try {
      await client.run(Commands.setDefaultScope(name, name == null ? const [] : regionKey(name)));
    } on CommandTimeout {
      // The answer may be lost: the radio says what it has.
    }
    await _readDefaultScope();
    if (!bytesEqual(_defaultScope ?? const [], name == null ? const [] : regionKey(name))) {
      throw const ActionFailed('refused_by_radio');
    }
  }

  /// How long to wait for an answer: what the radio expects and some more, but
  /// at least what the user set.
  @override
  Duration _wait(int estimateMs, Duration atLeast) {
    final expected = Duration(milliseconds: estimateMs * 6 ~/ 5) + answerMargin;
    return expected > atLeast ? expected : atLeast;
  }

  void _awaitDelivery(int message, int dueAt) =>
      deadlines.set('dm:$message', DateTime.fromMillisecondsSinceEpoch(dueAt), () => _retry(message), wakes: true);

  Future<void> _retries = Future.value();

  /// Not in [_chain]: a send waits for its reply, and an answer that comes
  /// meanwhile must be taken.
  void _retry(int message) {
    _retries = _retries.then((_) => _stopped ? null : _retryStep(message)).catchError((Object e) {
      _log.i('retry_failed', {'err': e.runtimeType});
      // Not lost: looked at again soon.
      if (!_stopped) deadlines.set('dm:$message', _clock().add(const Duration(seconds: 30)), () => _retry(message));
    });
  }

  /// The radio is back: what became due meanwhile goes on.
  @override
  void _resumeRetries() => unawaited(db.openDeliveries().then((open) {
        for (final d in open) {
          _awaitDelivery(d.message, d.dueAt);
        }
      }).catchError((Object e) => _log.i('resume_failed', {'err': e.runtimeType})));

  /// The message a step works on, and whether it was delivered or cancelled
  /// since: a step waits for the radio in between.
  int? _stepping;
  bool _stepOver = false;

  void _over(int message) {
    deadlines.cancel('dm:$message');
    _wake.done(message);
    _waited.remove(message);
    if (_stepping == message) _stepOver = true;
  }

  /// The attempt whose overdue answer was waited for a little longer.
  final _waited = <int, int>{};

  Future<void> _retryStep(int message) async {
    _stepping = message;
    _stepOver = false;
    try {
      await _step(message);
    } finally {
      _stepping = null;
    }
    // Delivered or cancelled while the step was changing the path.
    if (_stepOver) _putPathsBack();
  }

  /// No answer came in time: sends once more, or gives up.
  Future<void> _step(int message) async {
    final d = await db.delivery(message);
    final m = await db.message(message);
    if (d == null || m == null) return; // delivered or cancelled meanwhile
    final due = DateTime.fromMillisecondsSinceEpoch(d.dueAt), now = _clock();
    if (due.isAfter(now)) return _awaitDelivery(message, d.dueAt);
    final next = d.attempt + 1;
    if (next >= (m.deliveryMaxAttempts ?? 1) || now.difference(due) > retryTooLate) {
      await _giveUp(message);
      if (next >= (m.deliveryMaxAttempts ?? 1)) _unheard(m);
      return;
    }
    if (!_ready) {
      // [_resumeRetries] goes on; this only ends it when the radio stays away.
      deadlines.set('dm:$message', due.add(retryTooLate + const Duration(seconds: 1)), () => _retry(message));
      return;
    }
    // The phone slept: what woke it may be the answer, which is not read yet.
    if (now.difference(due) > const Duration(seconds: 5) && _waited[message] != d.attempt) {
      _waited[message] = d.attempt;
      final at = now.add(answerMargin);
      _wake.sent(message, at);
      deadlines.set('dm:$message', at, () => _retry(message), wakes: true);
      return;
    }
    // The lock of the last send ends about now, and a step asks the radio a few
    // things before it sends.
    _wake.busy(message);
    final key = m.conversation.substring(2);
    final settings = await readDmRetry(db);
    final byFlood = d.floodFrom != null && next >= d.floodFrom!;
    final leg = byFlood ? null : d.legs?.where((l) => l.from <= next).lastOrNull;
    if (byFlood || leg != null) {
      if (_stepOver) return;
      try {
        await _edit(() => leg == null ? _tryFlood(message, key, first: next == d.floodFrom) : _trySaved(message, key, leg));
      } on LinkDown {
        return _awaitLater(message);
      } on CommandTimeout {
        // Nothing of the message is on air: this attempt is still to come.
        deadlines.set('dm:$message', _clock().add(answerMargin), () => _retry(message), wakes: true);
        return;
      } on ActionFailed catch (e) {
        // Linked again, but not ready yet: [_resumeRetries] goes on.
        if (e.code != 'not_on_device') return _awaitLater(message);
        return _giveUp(message);
      } on RadioRefused catch (e) {
        if (e.code != ErrCode.notFound) rethrow;
        await _offDevice(key);
        return _giveUp(message);
      }
    }
    if (_stepOver) return;
    var ack = expectedAck(fromHex(publicKey), m.senderTs, next, m.body);
    var estimate = 0;
    try {
      // The same time as at first: the receiver knows it for a repeat.
      final sent = await _transmit(() {
        if (_stepOver) throw _NotNeeded();
        return Commands.sendDirect(key, m.senderTs, m.body, attempt: next);
      });
      ack = sent.ack;
      estimate = sent.timeoutMs;
    } on _NotNeeded {
      return;
    } on LinkDown catch (e) {
      if (!e.maybeDone) return _awaitLater(message);
      // It may be on air: counted, and its answer is expected.
    } on RadioRefused catch (e) {
      if (e.code == ErrCode.notFound) {
        await _offDevice(key);
        return _giveUp(message);
      }
      // No room for the packet right now: counted.
    } on CommandTimeout {
      // as above
    }
    final to = await db.contact(key);
    final flood = to?.path == null;
    final interval = Duration(seconds: settings[flood ? DmRetryField.floodInterval : DmRetryField.directInterval]);
    final at = _clock().add(_wait(estimate, interval));
    final open = await _persist(() => db.nextAttempt(message,
        attempt: next, ack: ack, dueAt: at.millisecondsSinceEpoch, now: _clock().millisecondsSinceEpoch,
        path: to?.path, hashSize: to?.hashSize));
    _log.i('retried', {'attempt': next, 'flood': flood, 'saved': leg != null});
    _changed({'messages', 'acks', 'deliveries'});
    _inOrder(() async {
      if (_earlyAcks.remove(ack) != null) await _acknowledged(ack);
    });
    if (open != true || _stepOver) return;
    _awaitDelivery(message, at.millisecondsSinceEpoch);
    _wake.sent(message, at);
  }

  /// The message that put a contact on a saved path last.
  final _pathBy = <String, int>{};

  /// Puts the contact on the saved path of [leg]. Other messages to it may have
  /// changed the path since the last try, so it is looked at each time.
  Future<void> _trySaved(int message, String key, PathLeg leg) async {
    // The user may have chosen a path while this waited for its turn.
    if (_stepOver || (await db.delivery(message))?.legs == null) return;
    final c = await _needed(key);
    if (!_RadioEdits._isOn(c, leg.path, leg.hashSize)) {
      await db.setPathTried(key, true);
      await _putOn(c, leg.path, leg.hashSize);
    }
    _pathBy[key] = message;
  }

  /// Drops the path, so the message floods. After the [first] time only when
  /// another message has changed it: what the radio learned since is better.
  Future<void> _tryFlood(int message, String key, {required bool first}) async {
    if (_stepOver || (!first && (_pathBy[key] ?? message) == message)) return;
    if ((await db.delivery(message))?.floodFrom == null) return; // as above
    if (await db.primaryPath(key) != null) await db.setPathTried(key, true);
    await client.run(Commands.resetPath(key));
    await _pathGone(key);
    _pathBy.remove(key);
  }

  /// For [WakePlan], in place of a message.
  static const _puttingBack = -1;

  /// Contacts left on a path of the retries get their primary one again, when no
  /// message needs the other any more. In line with the tries, never between
  /// the path of one and its send.
  @override
  void _putPathsBack() {
    _retries = _retries.then((_) async {
      if (_stopped) return;
      try {
        for (final key in await db.pathsToPutBack()) {
          if (!_ready) return; // at the next session
          _wake.busy(_puttingBack);
          await _edit(() => _putPathBack(key));
        }
      } finally {
        _wake.done(_puttingBack);
      }
    }).catchError((Object e) {
      _log.i('path_not_put_back', {'err': e.runtimeType});
      if (!_stopped) deadlines.set('paths', _clock().add(const Duration(seconds: 30)), _putPathsBack);
    });
  }

  Future<void> _putPathBack(String key) async {
    if (!((await db.contact(key))?.pathTried ?? false)) return; // the user chose another
    final p = await db.primaryPath(key);
    try {
      final c = await _needed(key);
      if (p == null) {
        // All were deleted meanwhile, also the one it is on: a new one is found.
        await client.run(Commands.resetPath(key));
        await _pathGone(key);
      } else if (!_RadioEdits._isOn(c, p.path, p.hashSize)) {
        await _putOn(c, p.path, p.hashSize);
      }
    } on ActionFailed {
      // not on the radio any more
    } on RadioRefused catch (e) {
      _log.i('path_refused', {'code': e.code}); // asking again would not help
    }
    await _pathChosen(key);
    _log.i('path_put_back');
  }

  /// The user's word: messages under way go on by this path only.
  @override
  Future<void> _pathByUser(String key) async {
    await db.dropPathPlans(key);
    await _pathChosen(key);
  }

  /// The path of the contact is what it should be: nothing is to be put back.
  Future<void> _pathChosen(String key) async {
    _pathBy.remove(key);
    await db.setPathTried(key, false);
  }

  @override
  Future<void> _pathGone(String key) async {
    await db.clearPath(key);
    _changed({'contacts'});
    // A listing under way may still bring the old one.
    if (_listing) _readAgain(key);
  }

  void _awaitLater(int message) =>
      deadlines.set('dm:$message', _clock().add(retryTooLate), () => _retry(message));

  @override
  Future<void> _giveUp(int message) async {
    _over(message);
    await db.failDelivery(message);
    _changed({'messages', 'deliveries'});
    _putPathsBack();
    kickOutbox(); // the next post to a room waited for it
  }

  /// The user wants no more tries. False: none was open. An answer that still
  /// comes turns the message to "delivered" all the same.
  Future<bool> cancelRetry(int message) async {
    _over(message);
    final open = await db.failDelivery(message);
    _changed({'messages', 'deliveries'});
    _putPathsBack();
    kickOutbox();
    return open;
  }

  Future<void> _acknowledged(int code) async {
    final message = await db.confirmDelivery(code);
    if (message == null) {
      _earlyAcks[code] = _clock();
      _earlyAcks.removeWhere((_, at) => _clock().difference(at) > const Duration(minutes: 1));
      return;
    }
    _over(message);
    if ((await db.message(message))?.conversation case final c? when c.startsWith('d:')) {
      await _roomHeard(c.substring(2), _now); // if it is one
    }
    _changed({'messages', 'deliveries'});
    _putPathsBack();
    kickOutbox();
  }

  /// Pull to refresh: what waits on the radio, then changed contacts. Throws
  /// a [CommandFailed].
  Future<void> refresh() async {
    if (!_ready) throw const LinkDown('refresh', maybeDone: false);
    await _drain();
    kickOutbox();
    await _readContacts(_gen);
  }

  // ------------------------------------------------------------- notices

  final _tables = <String>{};
  Timer? _notify;

  @override
  void _changed(Set<String> tables) {
    _tables.addAll(tables);
    if (_stopped) return;
    _notify ??= Timer(notifyDelay, _flushChanged);
  }

  void _flushChanged() {
    _notify = null;
    if (_tables.isEmpty) return;
    final t = {..._tables};
    _tables.clear();
    onChanged?.call(t);
  }
}
