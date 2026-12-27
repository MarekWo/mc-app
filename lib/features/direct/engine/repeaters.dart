part of 'radio_engine.dart';

/// Reading repeaters: docs/direct-mode-design.md, section 16. The login is that
/// of a room ([_Rooms.login]).
mixin _Repeaters on _Rooms {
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
