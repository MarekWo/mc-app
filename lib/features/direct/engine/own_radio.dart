part of 'radio_engine.dart';

/// A UI that watches the packets heard says so again within this time.
const packetLease = Duration(seconds: 45);

/// The radio's own console, its Wi-Fi, its key and the way back to an empty
/// radio, and what it hears: docs/direct-mode-design.md, section 16.
mixin _OwnRadio on _RadioSettings {
  int get _protocol;
  int get _gen;
  bool get _stopped;
  bool get _identified;
  EngineLink get link;
  Duration get commandTimeout;
  DateTime Function() get _clock;
  set _ready(bool ready);
  @override
  Map<int, ({String id, String name, List<int> secret})> get _slots;
  Future<void> _otherRadio();
  String get _selfName;
  Future<T> _untransmitted<T>(Future<T> Function() work);
  void kickOutbox();
  void _resumeRetries();
  void _putPathsBack();
  void Function(Map<String, Object?> packet)? get onPacket;

  /// The answer to [line]; null when it is one that gets none. Neither is
  /// logged: they can hold a password.
  Future<String?> _ownLine(String line) async {
    if (_protocol < consoleProtocol) throw const ActionFailed.notSupported();
    final silent = ownLineIsSilent(line);
    try {
      final r = await client.run(Commands.cliLine(line, silent: silent));
      return r.cut ? '${r.text}…' : r.text;
    } on RadioRefused catch (e) {
      throw e.code == ErrCode.unsupportedCmd ? const ActionFailed.notSupported() : e;
    } on LinkDown catch (e) {
      if (!silent || !e.maybeDone) rethrow;
    } on CommandTimeout {
      if (!silent) rethrow;
    }
    return null;
  }

  /// A line of the user's, as typed. What it changed is read back.
  Future<Map<String, Object?>> ownConsole(String line) => _edit(() async {
        final time = Stopwatch()..start();
        // The radio forgets the messages in its queue.
        if (ownLineIsSilent(line)) await _drain();
        final reply = await _withName(() async {
          final sets = cliFirmwareText(line).startsWith('set ');
          try {
            final r = await _ownLine(line);
            if (sets) await _settingsChanged();
            return r;
          } on CommandTimeout {
            if (sets) await _settingsChanged(); // it may have been done
            rethrow;
          }
        });
        _log.i('own_console', {'silent': reply == null});
        return {'reply': reply ?? '', 'silent': reply == null, 'elapsed_ms': time.elapsedMilliseconds};
      });

  Future<void> _settingsChanged() async {
    try {
      final (self, device) = await _readBack();
      await _adopt(self, device);
    } on CommandFailed catch (e) {
      _log.i('settings_not_read', {'err': e.runtimeType}); // the next session does
    }
  }

  // ---- Wi-Fi

  static const _wifiOn = 'wifi.enabled', _wifiName = 'wifi.ssid', _wifiPassword = 'wifi.pwd';

  /// Null: this build has none. The password is not asked for: the radio would
  /// tell it.
  Future<Map<String, Object?>?> wifi() => _edit(() async {
        Future<String?> get(String what) async {
          final r = await _ownLine('get $what') ?? '';
          return r.startsWith('>') ? r.substring(1).replaceFirst(' ', '') : null;
        }

        final ssid = await get(_wifiName);
        if (ssid == null) return null;
        final ip = await get('wifi.ip');
        return {
          'ssid': ssid == '(not set)' ? '' : ssid,
          'enabled': await get(_wifiOn) == '1',
          'connected': await get('wifi.status') == 'connected',
          'ip': ip == null || ip.startsWith('(') ? null : ip,
        };
      });

  /// What is null stays. All of it counts after a restart of the radio.
  Future<void> setWifi({String? ssid, String? password, bool? enabled}) => _edit(() async {
        if (!wifiNameFits(ssid ?? 'x') || !wifiPasswordFits(password ?? '')) throw const ActionFailed('invalid_input');
        var begun = false;
        Future<void> set(String what, String value, String answer) async {
          try {
            final r = await _ownLine('set $what $value') ?? '';
            if (!r.startsWith(answer)) throw ActionFailed('refused_by_radio', maybeDone: begun);
            begun = true;
          } on CommandFailed catch (e) {
            final a = actionFailedOfRadio(e);
            throw ActionFailed(a.code, maybeDone: a.maybeDone || begun);
          }
        }

        if (ssid != null) await set(_wifiName, ssid, '> wifi.ssid is now $ssid');
        if (password != null) await set(_wifiPassword, password, '> wifi.pwd updated');
        if (enabled != null) await set(_wifiOn, enabled ? '1' : '0', '> wifi.enabled is now ${enabled ? 1 : 0}');
        _log.i('wifi_set');
      });

  // ---- the key

  static ActionFailed _keyFailure(RadioRefused e) => ActionFailed(switch (e.code) {
        ErrCode.disabled => 'key_disabled',
        ErrCode.illegalArg => 'invalid_key',
        ErrCode.unsupportedCmd => 'not_supported',
        _ => 'refused_by_radio',
      });

  /// The radio's private key (hex). Never logged, never stored.
  Future<String> exportKey() => _edit(() async {
        try {
          return toHex((await client.run(Commands.exportKey())).bytes);
        } on RadioRefused catch (e) {
          throw _keyFailure(e);
        }
      });

  /// Runs [work] with nothing sent, listed or renamed meanwhile.
  Future<T> _alone<T>(Future<T> Function() work) =>
      _withName(() => _untransmitted(() => _afterReading(work)));

  /// The radio is still the same one: what waited meanwhile goes on.
  void _goOn() {
    _ready = true;
    unawaited(_drain().then((_) => kickOutbox()));
    unawaited(_planAdvert());
    _resumeRetries(); // one that was due meanwhile was put off for long
    _putPathsBack();
  }

  /// Gives the radio another key; the result is its new public key. It is another
  /// radio then, and this engine lets go of it.
  Future<String> importKey(String hex) => _edit(() => _alone(() async {
        if (!isPrivateKeyHex(hex)) throw const ActionFailed('invalid_key');
        // These are still for the old one, and the radio keeps them.
        if (!await _drain()) throw const ActionFailed('radio_timeout');
        final gen = _gen;
        String key;
        _ready = false; // nothing of the new one may come under the old key
        try {
          try {
            key = ((await client.runUnit([Commands.importKey(fromHex(hex)), Commands.appStart('mc-app')])).last as SelfInfo)
                .publicKey;
          } on CommandTimeout {
            key = (await client.run(Commands.appStart('mc-app'))).publicKey;
            if (key == publicKey) {
              _goOn();
              throw const ActionFailed('radio_timeout');
            }
          }
        } on RadioRefused catch (e) {
          if (gen == _gen) _goOn();
          throw _keyFailure(e);
        } on CommandFailed {
          // Which one it is now is asked in the next session.
          if (gen == _gen) await client.transport.reset('key');
          throw const ActionFailed('key_unsure');
        }
        _log.i('key_imported', {'same': key == publicKey});
        if (gen != _gen) return key; // the new session finds out by itself
        key == publicKey ? _goOn() : await _otherRadio();
        return key;
      }));

  /// Wipes the radio. It gets a new key, so it is another radio afterwards, and
  /// only that proves it: over Wi-Fi it says nothing, over Bluetooth it closes the
  /// link, as a radio out of range does. True: it came back with another key, or
  /// shows the beginning of one in its Bluetooth name (B3; an ESP32 forgets its
  /// pairings too, so the key cannot be read). False: neither in time.
  Future<bool> factoryReset() => _edit(() async {
        final gen = _gen;
        await _alone(() async {
          await _drain(); // what cannot be read is lost, as the user was told
          if (gen != _gen) throw const LinkDown('factory_reset', maybeDone: false);
          _ready = false;
          try {
            await client.run(Commands.factoryReset());
          } on LinkDown catch (e) {
            if (!e.maybeDone) rethrow;
          } on RadioRefused {
            if (gen == _gen) _goOn();
            rethrow;
          } on CommandTimeout {
            // The link may outlive the radio it led to.
          }
          if (gen == _gen && client.transport is! ShowsName) await client.transport.reset('factory reset');
        });
        final byName = client.transport is ShowsName;
        if (client.transport case final ShowsName t when !_stopped) {
          final before = _selfName;
          if (await t.watchName('factory reset', (n) => nameProvesWipe(n, publicKey: publicKey, nameBefore: before),
              // A Heltec V4 came back after some 35 s: it formats its flash first.
              limit: commandTimeout * 12)) {
            _log.i('factory_reset', {'sure': true, 'by': 'name'});
            await _otherRadio();
            return true;
          }
        }
        for (final time = Stopwatch()..start(); time.elapsed < commandTimeout * (byName ? 4 : 6) && !_stopped;) {
          if (link == EngineLink.wrongRadio) {
            _log.i('factory_reset', {'sure': true});
            return true;
          }
          if (gen != _gen && _identified) throw const ActionFailed('not_wiped');
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        _log.i('factory_reset', {'sure': false});
        return false;
      });

  // ---- what it hears

  DateTime? _watchedUntil;

  bool get packetsWatched => _watchedUntil != null;

  void watchPackets(bool on) => _watchedUntil = on ? _clock().add(packetLease) : null;

  /// Passes a packet on while someone watches, with its text when it belongs to a
  /// channel of this radio.
  void _showPacket(RxLog f, MeshPacket? p) {
    final until = _watchedUntil;
    if (until == null) return;
    if (_clock().isAfter(until)) return watchPackets(false);
    String? channel, text;
    if (p != null && !f.cut && p.payloadType == PayloadType.grpTxt) {
      for (final c in _slots.values) {
        final t = c.secret.isEmpty ? null : openChannelText(c.secret, p.payload);
        if (t == null) continue;
        (channel, text) = (c.name, t.text);
        break;
      }
    }
    onPacket?.call({
      'at': _clock().millisecondsSinceEpoch, 'snr': f.snr, 'rssi': f.rssi, 'raw': toHex(f.raw), 'cut': f.cut, //
      'channel': ?channel, 'text': ?text,
    });
  }
}
