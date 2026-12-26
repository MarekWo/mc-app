part of 'radio_engine.dart';

/// What the user changes on the radio: contacts, channels and the rules for new
/// nodes. One change at a time, each read back from the radio before it is
/// believed. Throws [ActionFailed] or a [CommandFailed].
mixin _RadioEdits {
  String get publicKey;
  RadioDb get db;
  DeviceSecretStore get secrets;
  RadioClient get client;
  bool get _ready;
  int get _maxChannels;
  Map<int, ({String id, String name, List<int> secret})> get _slots;
  Map<String, RadioContact> get _heardNew;
  void _changed(Set<String> tables);
  Future<void> _contactChanged(String key, {bool edited});
  RadioContactsCompanion _row(RadioContact c, {bool edited});
  Future<({String id, String name, List<int> secret})?> _channel(int slot);
  Future<void> _keepKey(String channelId, String hex);
  Future<void> _drain();
  Future<void> _offDevice(String key);
  Future<void> _pathGone(String key);
  Future<void> _pathByUser(String key);
  bool get _listing;
  Log get _log;

  /// The whole byte: the bits that are not ours go back as they were.
  int _manualAdd = 0;

  /// The answer to a change of it was lost.
  bool _manualUnsure = false;

  Future<void> _editing = Future.value();

  Future<T> _edit<T>(Future<T> Function() change) {
    final run = _editing.then((_) {
      _needReady('edit');
      return change();
    });
    _editing = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  /// Linked, but still reading its channels: that is over in seconds.
  void _needReady(String what) {
    if (_ready) return;
    if (client.isUp) throw const ActionFailed('radio_starting');
    throw LinkDown(what, maybeDone: false);
  }

  // ---- contacts

  static const _contactTables = {'contacts', 'messages', 'read_markers', 'drafts', 'outbox'};

  /// The radio's own record; null: it does not have the contact.
  Future<RadioContact?> _onRadio(String key) async {
    try {
      return (await client.run(Commands.getContact(key))).contact;
    } on RadioRefused catch (e) {
      if (e.code == ErrCode.notFound) return null;
      rethrow;
    }
  }

  Future<void> _put(RadioContact c) async {
    try {
      await client.run(Commands.putContact(c));
    } on RadioRefused catch (e) {
      if (e.code == ErrCode.tableFull) throw const ActionFailed('contacts_full');
      rethrow;
    }
    await db.putContact(_row(c, edited: true));
    // What the radio made of it (a name cut short).
    await _contactChanged(c.publicKey, edited: true);
    _changed(_contactTables);
  }

  void _notOwn(String key) {
    if (key == publicKey) throw const ActionFailed('own_key');
  }

  /// Adds a contact, or renames one the radio has: its flags and path stay.
  Future<String> addContact(String key, String name, int type) => _edit(() async {
        _notOwn(key);
        final known = await _onRadio(key) ?? await _known(key);
        await _put(known?.copyWith(name: name, type: type) ?? RadioContact(publicKey: key, name: name, type: type));
        return key;
      });

  /// What the phone remembers of a contact that is not on the radio. Its path
  /// may be long out of date, so the radio finds a new one.
  Future<RadioContact?> _known(String key) async {
    final r = await db.contact(key);
    return r == null
        ? null
        : RadioContact(
            publicKey: key,
            name: r.name,
            type: r.type == 0 ? 1 : r.type,
            flags: r.flags,
            lastAdvert: r.lastAdvert ?? 0,
            lat: r.lat ?? 0,
            lon: r.lon ?? 0);
  }

  /// A signed advert from a link. The radio checks the signature and takes it
  /// as if heard; where its rules do not add the node, the user's wish does.
  Future<String> importAdvert(String hex) => _edit(() async {
        final AdvertInfo? a;
        try {
          a = AdvertInfo.parse(fromHex(hex));
        } on FormatException {
          throw const ActionFailed('invalid_advert');
        }
        if (a == null) throw const ActionFailed('invalid_advert');
        _notOwn(a.publicKey);
        final had = await _onRadio(a.publicKey) != null;
        _heardNew.remove(a.publicKey);
        await client.run(Commands.importContact(fromHex(hex)));
        for (var i = 0; i < 10; i++) {
          final heard = _heardNew[a.publicKey];
          if (heard != null) {
            await _put(heard);
            return a.publicKey;
          }
          if (had || await _onRadio(a.publicKey) != null) {
            await _contactChanged(a.publicKey, edited: true);
            return a.publicKey;
          }
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
        // The radio said nothing of it: the signature is wrong.
        throw const ActionFailed('invalid_advert');
      });

  /// Puts contacts the phone knows on the radio. An outcome per key.
  Future<Map<String, String>> pushContacts(List<String> keys) => _edit(() async {
        final out = <String, String>{};
        for (final k in keys) {
          if (await _onRadio(k) != null) {
            await _contactChanged(k, edited: true);
            out[k] = 'on_device';
            continue;
          }
          final c = await _known(k);
          if (c == null) {
            out[k] = 'not_known';
            continue;
          }
          try {
            await _put(c);
            out[k] = 'approved';
          } on ActionFailed catch (e) {
            out[k] = e.code;
          }
        }
        return out;
      });

  /// Off the radio; the phone still knows it.
  Future<void> removeContact(String key) => _edit(() async {
        try {
          await client.run(Commands.removeContact(key));
        } on RadioRefused catch (e) {
          if (e.code != ErrCode.notFound) rethrow; // gone already
        }
        _heardNew.remove(key);
        await _offDevice(key);
      });

  Future<RadioContact> _needed(String key) async {
    final c = await _onRadio(key);
    if (c != null) return c;
    await _offDevice(key);
    throw const ActionFailed('not_on_device');
  }

  Future<void> setFlag(String key, int bit, bool on) => _edit(() async {
        final c = await _needed(key);
        await _put(c.copyWith(flags: on ? c.flags | bit : c.flags & ~bit & 0xFF));
      });

  /// [path]: hex, '' for a direct neighbour.
  Future<void> setPath(String key, String path, int hashSize) => _edit(() async {
        if (hashSize < 1 || hashSize > 3 || path.length % (2 * hashSize) != 0 || path.length > 128) {
          throw const ActionFailed('invalid_input');
        }
        await _putOn(await _needed(key), path, hashSize);
        await _pathByUser(key);
      });

  Future<void> _putOn(RadioContact c, String path, int hashSize) =>
      _put(c.copyWith(path: path, outPathLen: PathLen(path.length ~/ (2 * hashSize), hashSize)));

  static bool _isOn(RadioContact c, String path, int hashSize) =>
      c.outPathLen != null && c.path == path && c.outPathLen!.hashSize == hashSize;

  Future<void> resetPath(String key) => _edit(() async {
        await _needed(key);
        await client.run(Commands.resetPath(key));
        await _pathGone(key);
        await _pathByUser(key);
      });

  Future<void> shareAdvert(String key) => _edit(() async {
        try {
          await client.run(Commands.shareContact(key));
        } on RadioRefused catch (e) {
          // It keeps the last advert of a node only once it has heard one.
          throw ActionFailed(e.code == ErrCode.notFound ? 'not_on_device' : 'no_advert');
        }
      });

  /// manual_add_contacts, the auto-add byte and the hop limit; the last two
  /// null on firmware without them.
  Future<Map<String, Object?>> autoAdd() => _edit(_readAutoAdd);

  Future<Map<String, Object?>> _readAutoAdd() async {
    // The only command that tells it also ends a listing under way.
    if (_manualUnsure && !_listing) {
      _manualAdd = (await client.run(Commands.appStart('mc-app'))).manualAdd;
      _manualUnsure = false;
    }
    try {
      final a = await client.run(Commands.getAutoAdd());
      _log.i('auto_add', {'manual': _manualAdd, 'config': a.config, 'hops': a.maxHops});
      return {'manual': _manualAdd, 'config': a.config, 'maxHops': a.maxHops};
    } on RadioRefused {
      return {'manual': _manualAdd, 'config': null, 'maxHops': null};
    }
  }

  Future<Map<String, Object?>> setAutoAdd({required int manual, required int config, required int maxHops}) =>
      _edit(() async {
        final now = await _readAutoAdd();
        if (now['config'] != null && (now['config'] != config || now['maxHops'] != maxHops)) {
          await client.run(Commands.setAutoAdd(config, maxHops));
        }
        final byte = (_manualAdd & ~1 & 0xFF) | (manual & 1);
        if (byte != _manualAdd || _manualUnsure) {
          try {
            await client.run(Commands.setManualAdd(byte));
          } on CommandTimeout {
            _manualUnsure = true;
            rethrow;
          }
          _manualAdd = byte;
          _manualUnsure = false;
        }
        return _readAutoAdd();
      });

  // ---- channels

  /// Joins a channel; its id. [unlessNamed]: the key was made up here, so a
  /// channel of the same name counts as the same (a repeat after a lost answer
  /// must not add a second one).
  Future<String> addChannel(String name, String secretHex, {bool unlessNamed = false}) => _edit(() async {
        final secret = fromHex(secretHex);
        final id = channelIdOf(secret: secret)!;
        void refuse() {
          for (final c in _slots.values) {
            if (c.id == id || (unlessNamed && c.name.trim().toLowerCase() == name.toLowerCase())) {
              throw ActionFailed('channel_exists', channel: c.id);
            }
          }
        }

        refuse();
        // A queued message names its channel by slot only: read them first.
        await _drain();
        for (var slot = 1; slot < _maxChannels; slot++) {
          if (_slots.containsKey(slot)) continue;
          final there = await _channel(slot);
          if (there != null) {
            // Put there by another app since the session began.
            await _setSlot(slot, there);
            refuse();
            continue;
          }
          await _writeChannel(slot, name, secret);
          final c = await _channel(slot);
          if (c == null || c.id != id) throw const ActionFailed('refused_by_radio');
          await _setSlot(slot, c);
          return id;
        }
        throw const ActionFailed('no_free_slot');
      });

  /// Takes a channel off the radio and forgets what was said in it. False: it
  /// was in two slots and is still in one.
  Future<bool> deleteChannel(String id) => _edit(() async {
        final slot = _slots.entries.where((e) => e.value.id == id).map((e) => e.key).fold(-1, (a, b) => a > b ? a : b);
        if (slot >= 0) {
          await _drain();
          final there = await _channel(slot);
          if (there != null && there.id != id) {
            await _setSlot(slot, there);
            throw const ActionFailed('channel_changed');
          }
          if (there != null) {
            // First, so that nothing is sent to it: the radio would send into an
            // empty slot too, with a key of zeros.
            final was = _slots.remove(slot)!;
            try {
              await _writeChannel(slot, '', List.filled(16, 0));
              if (await _channel(slot) != null) throw const ActionFailed('refused_by_radio');
            } catch (_) {
              _slots[slot] ??= was;
              rethrow;
            }
          }
          await _setSlot(slot, null);
          if (_slots.values.any((c) => c.id == id)) return false;
        }
        await db.deleteChannel(id);
        try {
          await secrets.deleteChannelKey(publicKey, id);
        } catch (_) {
          // An orphaned key opens nothing here any more.
        }
        _changed({'channels', 'messages', 'read_markers', 'drafts', 'outbox'});
        return true;
      });

  /// A lost answer is no failure: what the slot holds is read afterwards.
  Future<void> _writeChannel(int slot, String name, List<int> secret) async {
    try {
      await client.run(Commands.setChannel(slot, name, secret));
    } on CommandTimeout {
      // read back by the caller
    }
  }

  Future<void> _setSlot(int slot, ({String id, String name, List<int> secret})? c) async {
    if (c == null) {
      _slots.remove(slot);
    } else {
      _slots[slot] = c;
      await _keepKey(c.id, toHex(c.secret));
    }
    await db.replaceChannelSlots({for (final e in _slots.entries) e.key: (id: e.value.id, name: e.value.name)});
    _changed({'channels'});
  }
}
