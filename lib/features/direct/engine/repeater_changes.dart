part of 'radio_engine.dart';

/// Changing repeaters over their console: docs/direct-mode-design.md, section 16.
/// The rules are those of `app/services/repeater_admin.py` in mc-webui; change both
/// together. The node's answer decides: nothing is read back.
mixin _RepeaterChanges on _Repeaters {
  /// One setting after another; one that fails stops no other. After a line without
  /// an answer, or with that of another line, nothing more is written; reading waits for the late answer, and ends
  /// when two in a row got none. What was done before a cancel counts.
  Future<Map<String, Map<String, Object?>>> _oneByOne(
      MeshWork work, String key, List<String> names, Future<Map<String, Object?>> Function(String name) step,
      {required bool reading}) async {
    final out = <String, Map<String, Object?>>{};
    String? over; // why the rest is not tried
    var silent = 0;
    for (final name in names) {
      if (over == null && work.isCancelled) over = 'cancelled';
      if (over != null && out.isEmpty) throw ActionFailed(over);
      if (over == null) {
        try {
          if (reading) await _lineFree(work, key);
          final got = await step(name);
          if (got['error'] == 'unexpected_reply') {
            // That of a line before: its own is still to come.
            _answerOpen(key);
            if (!reading) throw const _NoReply();
          }
          out[name] = got;
          silent = 0;
        } catch (e) {
          final f = actionFailedOfRadio(e);
          // Without `maybeDone` it did not even go out.
          final noReply = f.code == 'radio_timeout' && f.maybeDone;
          final goesOn = f.code == 'refused_by_radio' || noReply && reading && ++silent < 2;
          if (!goesOn) {
            if (out.isEmpty && !noReply) throw f;
            over = f.code == 'cancelled' ? 'cancelled' : 'not_tried';
          }
          // For a write `radio_timeout` says: it may have been done.
          final code = reading || f.code != 'radio_timeout' ? f.code : 'not_tried';
          out[name] = {'status': 'failed', 'error': !reading && f.maybeDone ? 'radio_timeout' : code};
        }
      } else {
        out[name] = {'status': 'failed', 'error': over};
      }
      work.onProgress?.call({'field': name, 'status': out[name]!['status'], 'done': out.length, 'total': names.length});
    }
    return out;
  }

  Future<Map<String, Object?>> readNodeSettings(MeshWork work, String key, List<String> fields) async {
    if (fields.isEmpty || !fields.every(repeaterSettingFields.contains)) throw const ActionFailed('invalid_input');
    return {
      'fields': await _oneByOne(work, key, fields.toSet().toList(),
          (f) async => settingRead((await _line(work, key, () => 'get $f')).reply), reading: true),
    };
  }

  /// All of [values] are checked before the first goes out. The admin password goes
  /// last: the others then go while the old one is known to work.
  Future<Map<String, Object?>> writeNodeSettings(MeshWork work, String key, Map<String, String> values) async {
    final lines = {for (final e in values.entries) e.key: settingLine(e.key, e.value)};
    if (lines.isEmpty || lines.values.any((l) => l == null || !_lineFits(l))) throw const ActionFailed('invalid_input');
    final names = [...lines.keys.where((f) => f != 'password'), if (lines.containsKey('password')) 'password'];
    final fields = await _oneByOne(work, key, names, (f) async {
      final r = await _line(work, key, () => lines[f]!, toTheEnd: true);
      return settingWritten(f, values[f]!, r.reply);
    }, reading: false);
    String? saved;
    if (fields['password']?['status'] == 'applied') {
      try {
        if ((await secrets.nodePassword(publicKey, key) ?? '').isNotEmpty) {
          saved = 'not_stored';
          await secrets.writeNodePassword(publicKey, key, values['password']!);
          saved = 'updated';
        }
      } catch (e) {
        saved = 'not_stored';
        _log.i('password_not_kept', {'err': e.runtimeType});
      }
    }
    return {'fields': fields, 'saved_password': ?saved};
  }

  Map<String, Object?> _said(String outcome, String reply) =>
      {'outcome': outcome, 'message': cliReplyMasked('', reply.trim())};

  Future<Map<String, Object?>> nodeAction(MeshWork work, String key, RepeaterAction action, {String? confirmName}) async {
    if (action == RepeaterAction.poweroff && !nodeNameConfirmed(confirmName, (await db.contact(key))?.name)) {
      throw const ActionFailed('invalid_input');
    }
    try {
      final r = await _line(work, key, () => actionLine(action, _now));
      return _said(replyOutcome(r.reply), r.reply);
    } on _NoReply {
      if (!actionIsSilent(action)) rethrow;
      return {'outcome': 'sent'};
    }
  }

  /// [prefix] '' removes all.
  Future<Map<String, Object?>> removeNodeNeighbours(MeshWork work, String key, String prefix) async {
    final line = neighbourRemoveLine(prefix);
    if (line == null) throw const ActionFailed('invalid_input');
    final r = await _line(work, key, () => line);
    return _said(replyOutcome(r.reply), r.reply);
  }

  // ------------------------------------------------------------- regions

  Future<Map<String, Object?>> nodeRegions(MeshWork work, String key) async {
    await _lineFree(work, key);
    final answer = await _line(work, key, () => 'region'), raw = answer.reply;
    // Every tree begins with it.
    if (!raw.trimLeft().startsWith('*')) throw const ActionFailed('bad_answer');
    final tree = parseRegionTree(raw);
    var scope = (known: false, name: null as String?);
    try {
      scope = parseDefaultScope((await _line(work, key, () => 'region default')).reply);
    } catch (e) {
      // The tree counts without it.
      if (!const {'radio_timeout', 'refused_by_radio'}.contains(actionFailedOfRadio(e).code)) rethrow;
    }
    return {
      'entries': [
        for (final r in tree.entries)
          {
            'name': r.name,
            'depth': r.depth,
            'parent': r.parent,
            'flood_allowed': r.floodAllowed,
            'is_home': r.isHome,
            'is_root': r.isRoot,
          },
      ],
      'truncated': tree.truncated || answer.cut,
      'default_known': scope.known,
      'default_scope': scope.name,
    };
  }

  Future<Map<String, Object?>> editNodeRegion(MeshWork work, String key, RegionEdit action, String name, String parent) async {
    final line = regionLine(action, name, parent);
    if (line == null) throw const ActionFailed('invalid_input');
    if (action == RegionEdit.move) return _moveRegion(work, key, line, name, parent == '*' ? '' : parent);
    final r = await _line(work, key, () => line);
    return _edited(action, name, r.reply);
  }

  Map<String, Object?> _edited(RegionEdit action, String name, String reply) {
    final outcome = regionOutcome(action, name, reply);
    return {..._said(outcome, reply), 'unsaved': outcome == 'applied' && regionUnsaved(action)};
  }

  /// `region put` of a region that is there moves it. The firmware lets a region
  /// go below one of its own, which cuts the branch off for good, and it allows
  /// flood again without a word. So the tree is read first, and "no flood" put
  /// back after.
  Future<Map<String, Object?>> _moveRegion(MeshWork work, String key, String line, String name, String parent) async {
    final answer = await _line(work, key, () => 'region'), raw = answer.reply;
    if (!raw.trimLeft().startsWith('*')) {
      final said = replyOutcome(raw);
      return _said(said == 'applied' ? 'failed' : said, raw);
    }
    final entries = parseRegionTree(raw).entries;
    // Of one that was cut in the middle neither the name nor the flags are sure.
    final whole = raw.endsWith('\n') && !answer.cut;
    final tree = RepeaterRegions(entries: whole ? entries : entries.sublist(0, entries.length - 1));
    RepeaterRegion? find(String n) => tree.entries.where((e) => e.name == n.replaceFirst(RegExp('^#+'), '')).firstOrNull;
    final region = find(name), under = parent.isEmpty ? null : find(parent);
    final why = region == null
        ? 'Unknown region: $name'
        : parent.isNotEmpty && under == null
            ? 'Unknown parent: $parent'
            : under != null && (under.name == region.name || tree.descendantsOf(region.name).contains(under.name))
                ? '$name cannot be moved below itself'
                : null;
    if (why != null) return _said('refused', why);
    work.check();
    final Map<String, Object?> done;
    try {
      done = _edited(RegionEdit.move, name, (await _line(work, key, () => line, toTheEnd: true)).reply);
    } on ActionFailed catch (e) {
      // It may be moved all the same, and let flood through.
      if (!e.maybeDone || region!.floodAllowed || await _denyFlood(key, name)) rethrow;
      throw const ActionFailed('flood_unsure', maybeDone: true);
    }
    if (done['outcome'] != 'applied' || region!.floodAllowed) return done;
    return {...done, 'flood_restored': await _denyFlood(key, name)};
  }

  /// After a move, also a cancelled one. True: the node said so.
  Future<bool> _denyFlood(String key, String name) async {
    try {
      final work = MeshWork();
      await _lineFree(work, key);
      return replyOutcome((await _line(work, key, () => 'region denyf $name')).reply) == 'applied';
    } catch (e) {
      _log.i('flood_not_restored', {'code': actionFailedOfRadio(e).code});
      return false;
    }
  }
}
