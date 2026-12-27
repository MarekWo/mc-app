// The mobile observer: publishes what the radio hears to MQTT brokers, as
// mc-webui does (app/observer.py). See docs/direct-mode-design.md, section 15.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:mc_protocol/mc_protocol.dart';

import '../../../core/app_info.dart';
import '../../../core/log.dart';
import '../engine/deadlines.dart';
import 'mqtt.dart';

/// A broker as the user set it up. Holds its password: never logged.
class ObserverBroker {
  const ObserverBroker({
    required this.id,
    required this.address,
    this.audience,
    this.username = '',
    this.password = '',
    this.needsIata = false,
  });

  /// Stays the same when the rest is changed.
  final String id;
  final MqttAddress address;

  /// Set: the radio signs a token for this name, and [username] and
  /// [password] are not used.
  final String? audience;
  final String username, password;

  /// It drops packets without a location code, and says nothing.
  final bool needsIata;

  Object get _all => (
        id, address.host, address.port, address.webSocketPath, address.tls, address.verify,
        audience, username, password, needsIata, //
      );
  @override
  bool operator ==(Object other) => other is ObserverBroker && other._all == _all;
  @override
  int get hashCode => _all.hashCode;
  @override
  String toString() => 'ObserverBroker(<redacted>)';
}

class ObserverSettings {
  const ObserverSettings(
      {this.enabled = false, this.iata = '', this.brokers = const [], this.wifiOnly = false, this.advertEvery});
  final bool enabled;

  /// The location code, or empty.
  final String iata;

  /// Only those switched on.
  final List<ObserverBroker> brokers;

  /// Nothing goes out over mobile data.
  final bool wifiOnly;

  /// Scheduled flood adverts, sent by the engine; null: none.
  final Duration? advertEvery;
}

enum BrokerState {
  /// Nothing goes on until [BrokerStatus.problem] is over.
  waiting,

  /// The radio is signing the token.
  signing,
  connecting,
  connected,
}

enum BrokerProblem {
  needsIata,

  /// The radio's firmware cannot sign.
  cannotSign,
  signFailed,

  /// The radio is away, and there is no token.
  radioAway,

  /// The broker does not take the login, or this radio.
  refused,

  /// No connection comes about.
  unreachable,
  lost,
}

class BrokerStatus {
  const BrokerStatus(this.state, {this.problem, this.published = 0, this.dropped = 0});
  final BrokerState state;

  /// The last one; null once connected.
  final BrokerProblem? problem;

  /// Packets; [dropped]: the broker was too slow to take them.
  final int published, dropped;
}

/// Told the broker, and pinged this often. Published packets do not count: the
/// answer to the ping is the only sign that a silent connection still works.
const observerKeepAlive = Duration(minutes: 15);

/// A radio gone for longer is "offline".
const radioAwayAfter = Duration(minutes: 1);

const _renewBefore = Duration(minutes: 5);
const _signAgainAfter = Duration(minutes: 5);
const _refusedAgainAfter = Duration(minutes: 10);

/// To connect and log in, or to answer a ping.
const _answerLimit = Duration(seconds: 30);
const _maxBackoff = Duration(minutes: 2);

/// A connection that lasted this long was a good one: the next try is soon.
const _goodAfter = Duration(minutes: 1);

class _Token {
  _Token(this.text, this.issued);
  final String text;
  final DateTime issued;
  bool refused = false;

  DateTime get renewAt => issued.add(observerTokenLife - _renewBefore);
}

/// Owned by the engine, which tells it about the radio. Nothing here waits in
/// the way of a message: [heard] only hands bytes on.
class RadioObserver {
  RadioObserver({
    required this.publicKey,
    required this.sign,
    required this.deadlines,
    required this._clock,
    this.dial = openMqttPipe,
  });

  final String publicKey;

  /// Signs with the radio's key; throws a [CommandFailed].
  final Future<Uint8List> Function(List<int> data) sign;
  final DeadlineQueue deadlines;
  final DateTime Function() _clock;
  final MqttDial dial;

  final _log = Log('observer');

  var _settings = const ObserverSettings();
  SelfInfo? _self;
  DeviceInfo? _device;

  /// The radio answers commands.
  bool _up = false;

  /// It is there, or left less than [radioAwayAfter] ago.
  bool _present = false;
  bool _stopped = false;
  bool _onWifi = true;

  final _links = <String, _BrokerLink>{};

  /// Links that are saying goodbye. The next one has the same client id, so
  /// it waits for them.
  final _closing = <String, Future<void>>{};

  /// By audience. Only in memory; a refused one is kept to know since when.
  final _tokens = <String, _Token>{};

  /// Whether the radio is there, or was a moment ago.
  bool get radioPresent => _present;

  int _heard = 0, _published = 0;

  /// Packets heard while it was on, and those that at least one broker got.
  int get packetsHeard => _heard;
  int get packetsPublished => _published;

  /// By the broker's id; empty while it does not run.
  Map<String, BrokerStatus> get brokers => {for (final e in _links.entries) e.key: e.value.status};

  void configure(ObserverSettings settings) {
    _settings = settings;
    _apply();
  }

  /// Read from the radio, at the start of a session and after a change.
  void radioIs(SelfInfo self, DeviceInfo device) {
    _self = self;
    _device = device;
    _apply();
  }

  void radioUp() {
    _up = _present = true;
    deadlines.cancel(_awayKey);
    _apply();
    for (final l in _links.values) {
      l.radioUp();
    }
  }

  void radioDown() {
    if (!_up) return;
    _up = false;
    deadlines.set(_awayKey, _clock().add(radioAwayAfter), () {
      _present = false;
      _apply();
    });
  }

  static const _awayKey = 'observer:away';

  /// Whether the phone's network is Wi-Fi (or a cable).
  void networkIs({required bool wifi}) {
    if (wifi == _onWifi) return;
    _onWifi = wifi;
    networkUp(); // what is open may be left from the other one
    _apply();
  }

  /// On, but not over this network.
  bool get waitsForWifi => _settings.enabled && _settings.wifiOnly && !_onWifi;

  void networkUp() {
    for (final l in _links.values) {
      l.networkUp();
    }
  }

  /// A packet as the radio reported it.
  void heard(RxLog f) {
    // The hash of one whose end is missing would be wrong.
    if (_links.isEmpty || f.cut || f.raw.isEmpty) return;
    _heard++;
    final to = [for (final l in _links.values) if (l.isConnected) l];
    if (to.isEmpty) return;
    final packet = mqttPublish(_topic('packets', _settings.iata),
        _json(observerPacket(f, name: _self!.name, publicKey: publicKey, now: _clock())));
    var any = false;
    for (final l in to) {
      any = l.publish(packet) || any;
    }
    if (any) _published++;
  }

  /// Says "offline" and closes; does not take longer than a few seconds.
  Future<void> stop() async {
    _stopped = true;
    deadlines.cancel(_awayKey);
    _apply();
    await Future.wait(_closing.values.toList());
  }

  String _topic(String kind, String iata) => observerTopic(kind, iata: iata, publicKey: publicKey);
  static List<int> _json(Map<String, String> m) => utf8.encode(jsonEncode(m));

  /// Brings the links in line with what is wanted now.
  void _apply() {
    final self = _self, device = _device;
    final wanted = <String, ObserverBroker>{
      if (!_stopped && _settings.enabled && !waitsForWifi && _present && self != null)
        for (final b in _settings.brokers) b.id: b,
    };
    for (final l in _links.values.toList()) {
      final id = l.broker.id;
      final same = l.broker == wanted[id] && l.iata == _settings.iata;
      if (same && l.self.name == self!.name) {
        l
          ..self = self
          ..device = device!;
        continue;
      }
      _links.remove(id);
      // A new name only: the radio is not away.
      final before = _closing[id], now = l.close(offline: !same);
      final closing = before == null ? now : Future.wait([before, now]).then<void>((_) {});
      _closing[id] = closing;
      unawaited(closing.whenComplete(() {
        if (identical(_closing[id], closing)) _closing.remove(id);
      }));
    }
    for (final b in wanted.values) {
      if (_links.containsKey(b.id)) continue;
      _links[b.id] = _BrokerLink(this, b, _settings.iata, self!, device!)..start(_closing[b.id]);
    }
  }
}

/// The way to one broker, kept open until [close].
class _BrokerLink {
  _BrokerLink(this._o, this.broker, this.iata, this.self, this.device);

  final RadioObserver _o;
  final ObserverBroker broker;
  final String iata;
  SelfInfo self;
  DeviceInfo device;

  /// Grows with every new beginning and end: what belongs to an older one is
  /// ignored.
  int _run = 0;
  bool _over = false;
  MqttConnection? _connection;
  _Token? _token;
  BrokerState _state = BrokerState.connecting;
  BrokerProblem? _problem;
  int _published = 0, _dropped = 0;

  /// Tries in a row without a good connection.
  int _failures = 0;
  DateTime? _connectedAt;

  /// When the connections began that may still hang.
  final _dialing = <DateTime>[];

  /// What ends the waiting besides time.
  bool _forRadio = false, _forNetwork = false;

  BrokerStatus get status => BrokerStatus(_state, problem: _problem, published: _published, dropped: _dropped);
  bool get isConnected => _state == BrokerState.connected;

  DateTime get _now => _o._clock();
  String _key(String what) => 'observer:${broker.id}:$what';
  void _at(String what, DateTime at, void Function() run) => _o.deadlines.set(_key(what), at, run);
  void _cancelAll() {
    for (final k in const ['retry', 'limit', 'ping', 'renew']) {
      _o.deadlines.cancel(_key(k));
    }
  }

  void _set(BrokerState s, [BrokerProblem? p]) {
    if (s == _state && p == _problem) return;
    _state = s;
    _problem = p;
    _o._log.i('broker', {'state': s.name, 'problem': p?.name});
  }

  Future<void> start(Future<void>? after) async {
    final run = _run;
    if (after != null) await after;
    if (run == _run) await _open();
  }

  Future<void> close({required bool offline}) async {
    final c = _connection;
    if (offline && isConnected) _publishStatus('offline');
    _over = true;
    _run++;
    _connection = null;
    _cancelAll();
    await c?.finish();
  }

  void radioUp() {
    if (_state == BrokerState.waiting && _forRadio) unawaited(_open());
  }

  void networkUp() {
    if (_state == BrokerState.connecting || _state == BrokerState.waiting && _forNetwork) {
      _drop(); // one under way may hang in the network before
      _failures = 0;
      _dialing.clear();
      unawaited(_open());
    } else if (isConnected) {
      _ping(); // it may be left from the network before
    }
  }

  bool publish(Uint8List packet) {
    final sent = _connection!.send(packet);
    sent ? _published++ : _dropped++;
    return sent;
  }

  void _publishStatus(String status) => _connection!.send(mqttPublish(
      _o._topic('status', iata),
      RadioObserver._json(
          observerStatus(status, radio: self, device: device, client: 'mc-app/$appVersion', now: _now)),
      retain: true));

  // ---- connecting

  Future<void> _open() async {
    final run = ++_run;
    _cancelAll();
    if (broker.needsIata && iata.isEmpty) return _wait(BrokerProblem.needsIata);
    if (broker.audience case final audience?) {
      if (!await _haveToken(audience) || run != _run) return;
    }
    _set(BrokerState.connecting, _problem);
    // Each one that hangs may hold a socket (see [openMqttPipe]).
    final started = _now;
    _dialing.removeWhere((at) => started.difference(at).abs() > const Duration(minutes: 30));
    if (_dialing.length >= 5) return _failed(BrokerProblem.unreachable);
    _dialing.add(started);
    _limit(_answerLimit, BrokerProblem.unreachable);
    final MqttPipe pipe;
    try {
      pipe = await _o.dial(broker.address);
      _dialing.remove(started);
    } catch (e) {
      // One that ran out of time may still hold it.
      if (e is! TimeoutException) _dialing.remove(started);
      _o._log.i('not_reached', {'err': e.runtimeType});
      if (run == _run) _failed(BrokerProblem.unreachable);
      return;
    }
    if (run != _run) return pipe.close().ignore();
    final token = _token;
    _connection = MqttConnection(
      pipe,
      MqttLogin(
        // Not the one of mc-webui: a broker drops the older of two alike. At
        // most 23 characters.
        clientId: 'mc-app_${_o.publicKey.substring(0, 12)}_'
            '${sha256.convert(utf8.encode(broker.id)).toString().substring(0, 3)}',
        username: token == null ? broker.username : observerUsername(_o.publicKey),
        password: token == null ? broker.password : token.text,
        willTopic: _o._topic('status', iata),
        will: RadioObserver._json(observerLastWill(name: self.name, publicKey: _o.publicKey, now: _now)),
        keepAlive: observerKeepAlive,
      ),
      onAnswer: _answered,
      onPong: () {
        _o.deadlines.cancel(_key('limit'));
        _at('ping', _now.add(observerKeepAlive), _ping);
      },
      onLost: (why) {
        _o._log.i('lost', {'why': why});
        _failed(isConnected ? BrokerProblem.lost : BrokerProblem.unreachable);
      },
    );
  }

  void _answered(int code) {
    if (isConnected) return;
    switch (code) {
      case MqttAnswer.ok:
        _o.deadlines.cancel(_key('limit'));
        _connectedAt = _now;
        _set(BrokerState.connected);
        _publishStatus('online');
        _at('ping', _now.add(observerKeepAlive), _ping);
        if (_token case final t?) _at('renew', t.renewAt, _renew);
      case MqttAnswer.badLogin || MqttAnswer.notAuthorized:
        final t = _token;
        t?.refused = true;
        _drop();
        _wait(BrokerProblem.refused, until: (t?.issued ?? _now).add(_refusedAgainAfter));
      default:
        _o._log.i('not_accepted', {'code': code});
        _failed(BrokerProblem.unreachable);
    }
  }

  void _ping() {
    _connection!.ping();
    _limit(_answerLimit, BrokerProblem.lost);
  }

  /// The end of a connection, without a word to the broker.
  void _drop() {
    _run++;
    _cancelAll();
    _connection?.abort();
    _connection = null;
  }

  void _failed(BrokerProblem why) {
    _drop();
    final since = _connectedAt;
    _connectedAt = null;
    if (since != null && _now.difference(since) >= _goodAfter) _failures = 0;
    final s = 1 << _failures.clamp(0, 7);
    _failures++;
    final pause = Duration(seconds: s);
    _wait(why, until: _now.add(pause > _maxBackoff ? _maxBackoff : pause), forNetwork: true);
  }

  void _wait(BrokerProblem why, {DateTime? until, bool forRadio = false, bool forNetwork = false}) {
    _forRadio = forRadio;
    _forNetwork = forNetwork;
    if (until != null) _at('retry', until, _open);
    _set(BrokerState.waiting, why);
  }

  /// [why] when nothing came within [time]. After a sleep the answer may be
  /// here and only not looked at yet: a little more time then.
  void _limit(Duration time, BrokerProblem why, {bool more = true}) {
    final due = _now.add(time);
    _at('limit', due, () {
      if (more && _now.difference(due) > const Duration(seconds: 5)) {
        return _limit(const Duration(seconds: 10), why, more: false);
      }
      _o._log.i('no_answer');
      _failed(why);
    });
  }

  // ---- the token

  /// Puts a token that can be used into [_token]. False: there is none, and
  /// what comes next is arranged for.
  Future<bool> _haveToken(String audience) async {
    final run = _run;
    final old = _o._tokens[audience], now = _now;
    // The phone's clock may have been set back.
    if (old != null && !now.isBefore(old.issued)) {
      final again = old.issued.add(_refusedAgainAfter);
      if (old.refused && now.isBefore(again)) {
        _wait(BrokerProblem.refused, until: again);
        return false;
      }
      if (!old.refused && now.isBefore(old.renewAt)) {
        _token = old;
        return true;
      }
    }
    if (!_o._up) {
      _wait(BrokerProblem.radioAway, forRadio: true);
      return false;
    }
    _set(BrokerState.signing, _problem);
    try {
      _token = await _sign(audience);
      return true;
    } catch (e) {
      if (run != _run) return false;
      switch (e) {
        case LinkDown():
          _wait(BrokerProblem.radioAway, forRadio: true);
        case RadioRefused(code: ErrCode.unsupportedCmd):
          _wait(BrokerProblem.cannotSign, forRadio: true); // it may get new firmware
        default:
          _wait(BrokerProblem.signFailed, until: _now.add(_signAgainAfter), forRadio: true);
      }
      return false;
    }
  }

  Future<_Token> _sign(String audience) async {
    final at = _now;
    final input = observerSigningInput(_o.publicKey, audience, at.millisecondsSinceEpoch ~/ 1000);
    try {
      return _o._tokens[audience] = _Token(observerToken(input, await _o.sign(utf8.encode(input))), at);
    } catch (e) {
      _o._log.i('not_signed', {'err': e.runtimeType});
      rethrow;
    }
  }

  /// A new token first, then a new connection with it. No "offline" between.
  Future<void> _renew() async {
    final run = _run;
    void later() => _at('renew', _now.add(_signAgainAfter), _renew);
    if (!_o._up) return later();
    try {
      await _sign(broker.audience!);
    } catch (_) {
      // The old one may go on working; if not, a new one is made then.
      if (run == _run) later();
      return;
    }
    if (run != _run) return;
    final old = _connection;
    final next = ++_run;
    _connection = null;
    _cancelAll();
    _set(BrokerState.connecting);
    await old?.finish();
    if (next == _run && !_over) await _open();
  }
}
