part of 'radio_engine.dart';

/// Fields of [RadioEngine.configure], named as the server's device.configure.
abstract final class RadioField {
  static const name = 'name';
  static const lat = 'lat';
  static const lon = 'lon';

  /// 0 not in adverts, 1 in them.
  static const advertLocation = 'advert_location';

  /// The whole byte is the radio's; the three modes come one by one.
  static const telemetryBase = 'telemetry_base';
  static const telemetryLocation = 'telemetry_location';
  static const telemetryEnvironment = 'telemetry_environment';
  static const hashSize = 'hash_size';
  static const txPower = 'tx_power';

  /// {freq: kHz, bw: Hz, sf, cr}
  static const radio = 'radio';

  static const _telemetryShift = {telemetryBase: 0, telemetryLocation: 2, telemetryEnvironment: 4};
}

/// When the radio last sent a flood advert for the app ([RadioDb] meta).
const _lastAdvertMeta = 'last_flood_advert';

/// A smaller difference is left alone, as mc-webui does it.
const clockDrift = 30;

/// A phone that thinks it is earlier than this (2026-01-01) does not know the
/// time: the radio's clock cannot be put back afterwards.
const _saneTime = 1767225600;

/// The radio's own settings, clock and counters. A setting is judged by what
/// the radio reports afterwards: an answer may be lost.
mixin _RadioSettings on _RadioEdits {
  Future<void> _adopt(SelfInfo self, DeviceInfo device);
  set _selfName(String name);
  int get _now;
  bool get _contactsRead;

  /// Asks the radio for its settings. The command would end a listing of
  /// contacts under way, so it waits for that and holds the next one off.
  Future<SelfInfo> _readSelf() => _afterReading(() => client.run(Commands.appStart('mc-app')));

  Future<T> _afterReading<T>(Future<T> Function() work) {
    final run = _reading.then((_) => work());
    _reading = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _reading = Future.value();

  /// A channel message is remembered with its sender's name, so none is sent
  /// while the name changes.
  Future<T> _withName<T>(Future<T> Function() work) {
    final run = _naming.then((_) => work());
    _naming = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<void> _naming = Future.value();

  Future<void> _rename(String name) => _withName(() async {
        try {
          await client.run(Commands.setName(name));
          _selfName = utf8.decode(cutUtf8(name, 31));
        } on CommandTimeout {
          _selfName = (await _readSelf()).name;
        }
      });

  /// Changes of what is stored of the radio, when it could not be asked.
  Future<void> _merge(Map<String, Object?> changes) async {
    final raw = await db.getMeta('self');
    if (raw != null) await db.setMeta('self', jsonEncode({...jsonDecode(raw) as Map, ...changes}));
  }

  Future<(SelfInfo, DeviceInfo)> _readBack() async {
    for (var tries = 0;; tries++) {
      try {
        return (await _readSelf(), await client.run(Commands.deviceQuery()));
      } on CommandTimeout {
        if (tries > 0) rethrow;
      }
    }
  }

  static String _codeOf(Object? e) => switch (e) {
        null => 'not_stored',
        LinkDown() => 'radio_offline',
        CommandTimeout() => 'radio_timeout',
        RadioRefused() => 'radio_rejected',
        _ => 'app_internal',
      };

  /// Writes the given settings one by one, the radio parameters last. One that
  /// fails stops no other, unless the link is gone. Per field null (the radio
  /// has it) or why not; and the name it has now. Throws when nothing was done.
  Future<Map<String, Object?>> configure(Map<String, Object?> fields) => _edit(() async {
        final failures = <String, Object?>{};
        LinkDown? gone;
        Future<void> step(Iterable<String> names, Future<void> Function() write) async {
          final here = [for (final n in names) if (fields.containsKey(n)) n];
          if (here.isEmpty) return;
          Object? failure = gone;
          if (gone == null) {
            try {
              await write();
            } on LinkDown catch (e) {
              if (failures.isEmpty) rethrow;
              failure = gone = e;
            } on CommandFailed catch (e) {
              failure = e;
            }
          }
          for (final n in here) {
            failures[n] = failure;
          }
        }

        final name = fields[RadioField.name] as String?;
        await step([RadioField.name], () => _rename(name!));
        await step([RadioField.lat, RadioField.lon], () async {
          final now = fields.containsKey(RadioField.lat) && fields.containsKey(RadioField.lon)
              ? null
              : await _readSelf();
          await client.run(Commands.setPosition((fields[RadioField.lat] as num? ?? now!.lat).toDouble(),
              (fields[RadioField.lon] as num? ?? now!.lon).toDouble()));
        });
        int? telemetry;
        await step([RadioField.advertLocation, ...RadioField._telemetryShift.keys], () async {
          // One command sets them all, manual approval too.
          final now = await _readSelf();
          await client.run(Commands.setOther(
            manualAdd: now.manualAdd,
            telemetry: telemetry = _telemetry(now.telemetry, fields),
            advertLocation: fields[RadioField.advertLocation] as int? ?? now.advertLocation,
            multiAcks: now.multiAcks,
          ));
        });
        await step([RadioField.hashSize],
            () => client.run(Commands.setPathHashSize(fields[RadioField.hashSize]! as int)));
        await step([RadioField.txPower], () => client.run(Commands.setTxPower(fields[RadioField.txPower]! as int)));
        final radio = fields[RadioField.radio] as Map?;
        await step([RadioField.radio], () async {
          // Client repeat goes off when it is not said, so it is asked for first.
          final repeat = (await client.run(Commands.deviceQuery())).clientRepeat;
          await client.run(Commands.setRadioParams(
              freqKhz: radio!['freq'] as int, bwHz: radio['bw'] as int, sf: radio['sf'] as int, cr: radio['cr'] as int,
              repeat: repeat));
        });

        var done = const <String, bool>{};
        String? kept;
        if (gone == null) {
          try {
            final (self, device) = await _readBack();
            await _adopt(self, device);
            kept = self.name;
            done = _has(fields, self, device);
          } on CommandFailed catch (e) {
            _log.i('settings_not_read', {'err': e.runtimeType});
            bool ok(String f) => failures.containsKey(f) && failures[f] == null;
            kept = name == null ? null : utf8.decode(cutUtf8(name, 31));
            await _merge({
              if (ok(RadioField.name)) 'name': kept,
              for (final f in const [RadioField.lat, RadioField.lon])
                if (ok(f)) f: (fields[f]! as num).toDouble(),
              if (ok(RadioField.advertLocation)) 'advertLocation': fields[RadioField.advertLocation],
              if (RadioField._telemetryShift.keys.any(ok)) 'telemetry': telemetry,
              if (ok(RadioField.hashSize)) 'hashSize': fields[RadioField.hashSize],
              if (ok(RadioField.txPower)) 'txPower': fields[RadioField.txPower],
              if (ok(RadioField.radio)) ...{
                'freqKhz': radio!['freq'], 'bwHz': radio['bw'], 'sf': radio['sf'], 'cr': radio['cr'],
              },
            });
          }
        }
        final out = {
          for (final f in failures.entries)
            f.key: (done[f.key] ?? f.value == null) ? null : _codeOf(f.value),
        };
        _log.i('configured', {'fields': out.keys.join(','), 'failed': out.values.nonNulls.join(',')});
        return {'fields': out, 'name': kept};
      });

  static int _telemetry(int now, Map<String, Object?> fields) {
    var v = now;
    for (final e in RadioField._telemetryShift.entries) {
      final mode = fields[e.key] as int?;
      if (mode != null) v = v & ~(3 << e.value) | mode << e.value;
    }
    return v & 0x3F;
  }

  static Map<String, bool> _has(Map<String, Object?> want, SelfInfo self, DeviceInfo device) {
    // Kept as floats by the firmware, and cut off on their way out.
    bool near(Object? a, num b, num slack) => a is num && (a - b).abs() <= slack;
    return {
      for (final MapEntry(key: k, value: v) in want.entries)
        k: switch (k) {
          RadioField.name => v == self.name,
          RadioField.lat => near(v, self.lat, 2.5e-6),
          RadioField.lon => near(v, self.lon, 2.5e-6),
          RadioField.advertLocation => v == self.advertLocation,
          RadioField.hashSize => v == device.pathHashSize,
          RadioField.txPower => v == self.txPower,
          RadioField.radio => v is Map &&
              near(v['freq'], self.freqKhz, 1) &&
              near(v['bw'], self.bwHz, 1) &&
              v['sf'] == self.sf &&
              v['cr'] == self.cr,
          _ => v == self.telemetry >> RadioField._telemetryShift[k]! & 3,
        },
    };
  }

  /// 0: the radio's own. Never logged, never stored.
  Future<void> setPin(int pin) => _edit(() async {
        if (pin != 0 && (pin < 100000 || pin > 999999)) throw const ActionFailed('invalid_input');
        await client.run(Commands.setPin(pin));
        // Taken: a link lost from here on does not undo it.
        var own = pin != 0;
        try {
          own = (await client.run(Commands.deviceQuery())).hasOwnPin ?? own;
        } on CommandFailed catch (e) {
          _log.i('pin_not_read', {'err': e.runtimeType});
        }
        await _merge({'ownPin': own});
        if (own != (pin != 0)) throw const ActionFailed('refused_by_radio');
      });

  Future<void> _planAdvert();

  /// The same as [_lastAdvertMeta], also when that could not be written: a
  /// flood goes over the whole mesh, and must not repeat for that.
  int? _lastAdvert;

  /// A flood of the user's own puts the next scheduled one off.
  Future<void> sendAdvert({required bool flood}) => _sendAdvert(flood: flood);

  /// [unless] is asked when it is its turn.
  Future<void> _sendAdvert({required bool flood, Future<bool> Function()? unless}) => _edit(() async {
        if (unless != null && await unless()) return;
        var maybeSent = true;
        try {
          await client.run(Commands.sendAdvert(flood: flood));
        } on CommandFailed catch (e) {
          maybeSent = e.maybeDone;
          rethrow;
        } finally {
          if (flood && maybeSent) {
            _lastAdvert = _now;
            await db.setMeta(_lastAdvertMeta, _now);
            await _planAdvert();
          }
        }
      });

  /// The radio forgets the messages in its queue: they are read first.
  Future<void> reboot() => _edit(() async {
        await _drain();
        try {
          await client.run(Commands.reboot());
        } on LinkDown catch (e) {
          if (!e.maybeDone) rethrow;
        } on CommandTimeout {
          // It never answers. Over a link that does not notice, the questions
          // that follow a timeout stay without an answer and reset it.
        }
        _log.i('rebooted');
      });

  // ---- the clock

  Future<Map<String, Object?>> clock() async {
    _needReady('clock');
    final radio = (await client.run(Commands.getTime())).seconds, phone = _now;
    return {'radio': radio, 'phone': phone, 'offset': radio - phone};
  }

  /// Sets the radio's clock from the phone's, forward only. 'outcome': set,
  /// in_sync, or ahead (nothing was sent). Not even a reboot puts it back: the
  /// firmware then starts from the newest change of a contact.
  Future<Map<String, Object?>> syncClock({int slack = 0}) => _edit(() async {
        final before = await clock();
        final offset = before['offset']! as int;
        if (offset >= -slack) return {...before, 'outcome': offset > clockDrift ? 'ahead' : 'in_sync'};
        if (_now < _saneTime) throw const ActionFailed('phone_clock');
        // Changes made by the slow clock would be older than the last listing.
        if (!_contactsRead) await db.setMeta('contacts_full_at', 0);
        final to = _now;
        CommandTimeout? lost;
        try {
          await client.run(Commands.setTime(to));
        } on CommandTimeout catch (e) {
          lost = e;
        }
        final after = await clock();
        if ((after['radio']! as int) < to) throw lost ?? const ActionFailed('refused_by_radio');
        _log.i('clock_set', {'by': -offset});
        return {...after, 'outcome': 'set'};
      });

  int? _clockCheckedAt;

  /// After the contacts of a session were read, then every hour: a radio
  /// without a battery clock starts in the past.
  Future<void> _keepClock() async {
    final last = _clockCheckedAt;
    if (!_ready || !_contactsRead || _now < _saneTime) return;
    if (last != null && _now - last < 3600 && _now >= last) return;
    _clockCheckedAt = _now;
    try {
      final c = await syncClock(slack: clockDrift);
      if (c['outcome'] == 'ahead') _log.i('clock_ahead', {'by': c['offset']});
    } catch (e) {
      _log.i('clock_failed', {'err': e.runtimeType});
    }
  }

  // ---- counters

  /// What the radio can tell; a part its firmware does not have stays out.
  /// Kept as the last reading.
  Future<Map<String, Object?>> stats() async {
    _needReady('stats');
    final out = <String, Object?>{};
    CommandFailed? failure;
    Future<void> part(Future<Map<String, Object?>> Function() read) async {
      try {
        out.addAll(await read());
      } on LinkDown {
        rethrow;
      } on CommandFailed catch (e) {
        failure = e;
      }
    }

    await part(() async {
      final b = await client.run(Commands.battery());
      return {'batteryMv': b.millivolts, 'usedKb': b.usedKb, 'totalKb': b.totalKb};
    });
    await part(() async {
      final c = await client.run(Commands.coreStats());
      return {'uptime': c.uptimeS, 'errors': c.errors, 'queue': c.queue};
    });
    await part(() async {
      final r = await client.run(Commands.radioStats());
      return {'rssi': r.lastRssi, 'snr': r.lastSnr, 'noise': r.noiseFloor, 'txAir': r.txAirS, 'rxAir': r.rxAirS};
    });
    await part(() async {
      final p = await client.run(Commands.packetStats());
      return {
        'recv': p.received, 'sent': p.sent, 'floodTx': p.sentFlood, 'directTx': p.sentDirect,
        'floodRx': p.receivedFlood, 'directRx': p.receivedDirect, 'recvErrors': p.receiveErrors,
      };
    });
    if (out.isEmpty) throw failure!;
    out['at'] = _now;
    await db.setMeta('stats', jsonEncode(out));
    return out;
  }

  /// The radio's own sensors; nothing goes on air.
  Future<List<Map<String, Object?>>> ownTelemetry() async {
    _needReady('own_telemetry');
    final t = await client.run(Commands.ownTelemetry());
    return [for (final v in decodeLpp(t.lpp)) {'channel': v.channel, 'type': v.type, 'value': v.value}];
  }
}
