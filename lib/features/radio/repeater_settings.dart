// The repeater's settings (WebView migration part 3, testing week T13): the
// fields of the web UI's Settings pane, how their values travel (CLI text,
// `get <field>` / `set <field> <value>`), what the server checks before it
// sends a write, and the per-repeater state of reads and writes kept on the
// phone. Mirrors SETTINGS_SECTIONS in mc-webui `app/static/js/repeater-manage.js`
// and SETTING_FIELDS / check_setting in `app/domain/repeater_cli.py`.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/backend/cli_rules.dart' show maxCliBytes, maxOwnerInfoBytes, settingNumberFits;

enum SettingKind {
  /// One line of text.
  text,

  /// A password: masked, never kept on the phone.
  secret,
  number,

  /// on / off.
  onOff,

  /// 1 / 0, shown as a switch.
  zeroOne,

  /// One of [SettingSpec.options] (an unknown value read stays one too).
  choice,

  /// freq,bw,sf,cr.
  radio,

  /// Lines, sent joined by `|` (owner.info).
  multiline,
}

class SettingSpec {
  const SettingSpec(this.key, this.kind,
      {this.min,
      this.max,
      this.integer = false,
      this.step,
      this.options = const [],
      this.writeOnly = false,
      this.hardRange = false});

  /// The firmware's CLI name, never translated.
  final String key;
  final SettingKind kind;
  final num? min;
  final num? max;
  final bool integer;

  /// The value must be a multiple of this.
  final int? step;
  final List<String> options;

  /// Nothing to read back (the admin password).
  final bool writeOnly;

  /// Out of [min]..[max] is no value at all (a position); else the range,
  /// [integer] and [step] are those of the web pane, a warning only (the
  /// firmware decides).
  final bool hardRange;
}

enum SettingGroup { identity, passwords, radio, adverts, repeating, advanced }

/// The fields by group, in the order shown.
const settingGroups = <SettingGroup, List<SettingSpec>>{
  SettingGroup.identity: [
    SettingSpec('name', SettingKind.text),
    SettingSpec('lat', SettingKind.number, min: -90, max: 90, hardRange: true),
    SettingSpec('lon', SettingKind.number, min: -180, max: 180, hardRange: true),
    SettingSpec('owner.info', SettingKind.multiline),
  ],
  SettingGroup.passwords: [
    SettingSpec('password', SettingKind.secret, writeOnly: true),
    SettingSpec('guest.password', SettingKind.secret),
  ],
  SettingGroup.radio: [
    SettingSpec('radio', SettingKind.radio),
    SettingSpec('tx', SettingKind.number, min: 0, max: 30, integer: true),
    SettingSpec('radio.rxgain', SettingKind.onOff),
  ],
  SettingGroup.adverts: [
    SettingSpec('advert.interval', SettingKind.number, min: 0, max: 240, integer: true),
    SettingSpec('flood.advert.interval', SettingKind.number, min: 0, max: 168, integer: true),
    SettingSpec('flood.max', SettingKind.number, min: 0, max: 64, integer: true),
    SettingSpec('flood.max.unscoped', SettingKind.number, min: 0, max: 64, integer: true),
    SettingSpec('flood.max.advert', SettingKind.number, min: 0, max: 64, integer: true),
  ],
  SettingGroup.repeating: [
    SettingSpec('repeat', SettingKind.onOff),
    SettingSpec('allow.read.only', SettingKind.onOff),
    SettingSpec('multi.acks', SettingKind.zeroOne),
    SettingSpec('loop.detect', SettingKind.choice, options: ['off', 'minimal', 'moderate', 'strict']),
    SettingSpec('dutycycle', SettingKind.number, min: 1, max: 100),
  ],
  SettingGroup.advanced: [
    SettingSpec('path.hash.mode', SettingKind.number, min: 0, max: 2, integer: true),
    SettingSpec('rxdelay', SettingKind.number, min: 0, max: 20),
    SettingSpec('txdelay', SettingKind.number, min: 0, max: 2),
    SettingSpec('direct.txdelay', SettingKind.number, min: 0, max: 2),
    SettingSpec('int.thresh', SettingKind.number, min: 0, max: 255, integer: true),
    SettingSpec('agc.reset.interval', SettingKind.number, min: 0, max: 1020, integer: true, step: 4),
    SettingSpec('cad', SettingKind.onOff),
  ],
};

final settingSpecs = {for (final g in settingGroups.values) for (final s in g) s.key: s};

/// The fields `repeater.settings.read` takes (all but the admin password).
List<String> readableFields(Iterable<SettingSpec> specs) => [for (final s in specs) if (!s.writeOnly) s.key];

/// Radio parameters the firmware takes (help of the web pane).
const radioLimits = (freq: (150.0, 2500.0), bw: (7.0, 500.0), sf: (5, 12), cr: (5, 8));

/// Bytes of a node name (firmware 1.18) and of a password.
const maxNodeNameBytes = 31;
const maxSecretBytes = 15;

const _onWords = {'on', '1', 'true', 'yes'};

/// A value as the node sent it, in the form the editor gives back, so a
/// formatting quirk of the firmware never looks like a change. null: the
/// answer cannot be this field's (an on/off field that answers anything
/// else: up to firmware 1.16 `get radio.rxgain` fell through to `radio` on
/// boards without it).
String? settingFromWire(SettingSpec s, String raw) {
  final v = raw.trim();
  switch (s.kind) {
    case SettingKind.onOff:
      final low = v.toLowerCase();
      return low == 'on' || low == 'off' ? low : null;
    case SettingKind.zeroOne:
      return _onWords.contains(v.toLowerCase()) ? '1' : '0';
    case SettingKind.radio:
      return v.split(',').map((p) => p.trim()).join(',');
    case SettingKind.multiline:
      return multilineToWire(raw.split('|').join('\n'));
    case SettingKind.number:
      // `get dutycycle` says "70.0%".
      return v.endsWith('%') ? v.substring(0, v.length - 1).trim() : v;
    case SettingKind.text || SettingKind.secret || SettingKind.choice:
      return v;
  }
}

/// owner.info as sent: its lines trimmed, joined by `|`, no empty tail.
String multilineToWire(String text) => text
    .replaceAll('\r', '')
    .split('\n')
    .map((l) => l.trim())
    .join('|')
    .replaceFirst(RegExp(r'\|+$'), '');

/// owner.info as the editor shows it.
String multilineFromWire(String wire) => wire.split('|').join('\n');

/// The CLI command that writes [value] (the server's set_command).
String settingCommand(String key, String value) => key == 'password' ? 'password $value' : 'set $key $value';

bool _hasControl(String t) => t.runes.any((c) => c < 32 || c == 127);

/// A number as typed: a decimal comma (Polish keyboards) becomes a point.
String numberText(String text) => text.trim().replaceAll(',', '.');

/// Why [value] (as it would be sent) cannot be written to [s], as the server
/// checks it (check_setting), plus what is no value at all (not a number, a
/// position off the globe, radio parameters outside the firmware's limits);
/// null: fine. Codes: empty, control, long (bytes, see [settingMaxBytes]),
/// blank (blanks around a password), number, range, radio, command (the whole
/// command over [maxCliBytes]).
String? settingError(SettingSpec s, String value) {
  if (value.trim().isEmpty && s.key != 'owner.info') return 'empty';
  if (_hasControl(value)) return 'control';
  if (s.kind == SettingKind.secret) {
    if (utf8.encode(value).length > maxSecretBytes) return 'long';
    if (value != value.trim()) return 'blank';
  }
  if (s.key == 'name' && utf8.encode(value.trim()).length > maxNodeNameBytes) return 'long';
  if (s.key == 'owner.info' && utf8.encode(value.trim()).length > maxOwnerInfoBytes) return 'long';
  if (s.kind == SettingKind.number) {
    final n = num.tryParse(value.trim());
    if (n == null || !n.isFinite) return 'number';
    if (s.hardRange && _outOfRange(s, n) || !settingNumberFits(s.key, value)) return 'range';
  }
  if (s.kind == SettingKind.radio && radioParts(value) == null) return 'radio';
  if (utf8.encode(settingCommand(s.key, value.trim())).length > maxCliBytes) return 'command';
  return null;
}

bool _outOfRange(SettingSpec s, num n) => (s.min != null && n < s.min!) || (s.max != null && n > s.max!);

/// What the web pane would not offer for [value] (its ranges and steps): a
/// warning, the value can be written all the same and the node decides.
/// Codes: integer, range, step; null: none.
String? settingWarning(SettingSpec s, String value) {
  if (s.kind != SettingKind.number || s.hardRange) return null;
  final n = num.tryParse(value.trim());
  if (n == null) return null;
  if (s.integer && n != n.truncate()) return 'integer';
  if (_outOfRange(s, n)) return 'range';
  if (s.step != null && n.toInt() % s.step! != 0) return 'step';
  return null;
}

/// Bytes the field holds, for the counter under its editor; null: no limit
/// of its own.
int? settingMaxBytes(SettingSpec s) => s.kind == SettingKind.secret
    ? maxSecretBytes
    : s.key == 'name'
        ? maxNodeNameBytes
        : s.key == 'owner.info'
            ? maxOwnerInfoBytes
            : null;

/// freq, bw, sf, cr of a radio value within the firmware's limits; null: not one.
(double, double, int, int)? radioParts(String value) {
  final p = value.split(',').map((e) => e.trim()).toList();
  if (p.length != 4) return null;
  final freq = double.tryParse(p[0]), bw = double.tryParse(p[1]);
  final sf = int.tryParse(p[2]), cr = int.tryParse(p[3]);
  if (freq == null || bw == null || sf == null || cr == null) return null;
  final l = radioLimits;
  if (freq < l.freq.$1 || freq > l.freq.$2 || bw < l.bw.$1 || bw > l.bw.$2) return null;
  if (sf < l.sf.$1 || sf > l.sf.$2 || cr < l.cr.$1 || cr > l.cr.$2) return null;
  return (freq, bw, sf, cr);
}

// ------------------------------------------------------------------ state

/// What the phone knows of one field.
class SettingState {
  const SettingState({
    this.value,
    this.unsupported = false,
    this.at,
    this.fresh = false,
    this.readError,
    this.written,
  });

  /// The last value read or written (the editor's form); null: none known.
  final String? value;

  /// This firmware or board does not have it.
  final bool unsupported;

  /// When [value] (or [unsupported]) was learnt.
  final DateTime? at;

  /// Learnt since the app started (else remembered from an earlier read).
  final bool fresh;

  /// The last read of it failed (code); the value shown is older.
  final String? readError;

  /// How the last write of it went.
  final RepeaterSettingWritten? written;

  bool get known => value != null;

  SettingState copyWith({String? readError, RepeaterSettingWritten? written, bool clearRead = false, bool clearWritten = false}) =>
      SettingState(
        value: value,
        unsupported: unsupported,
        at: at,
        fresh: fresh,
        readError: clearRead ? null : (readError ?? this.readError),
        written: clearWritten ? null : (written ?? this.written),
      );
}

enum SettingsTask { read, write, action }

class RepeaterSettingsState {
  const RepeaterSettingsState({
    this.loaded = false,
    this.fields = const {},
    this.task,
    this.op,
    this.taskFields = const [],
    this.progress,
    this.error,
    this.lastWrite,
    this.rebootNeeded = false,
  });

  /// The remembered values are in.
  final bool loaded;
  final Map<String, SettingState> fields;

  /// What runs now (one at a time per repeater).
  final SettingsTask? task;
  final MeshOp<Object?>? op;

  /// The fields the read or write that runs is about.
  final List<String> taskFields;
  final OpProgress? progress;

  /// The last read or write that failed as a whole.
  final Object? error;

  /// The result of the last write.
  final RepeaterSettingsWritten? lastWrite;

  /// A write said some changes need a reboot (until a reboot is sent).
  final bool rebootNeeded;

  bool get busy => task != null;
  SettingState field(String key) => fields[key] ?? const SettingState();

  RepeaterSettingsState copyWith({
    bool? loaded,
    Map<String, SettingState>? fields,
    SettingsTask? task,
    MeshOp<Object?>? op,
    List<String>? taskFields,
    OpProgress? progress,
    Object? error,
    RepeaterSettingsWritten? lastWrite,
    bool? rebootNeeded,
    bool clearTask = false,
    bool clearError = false,
  }) =>
      RepeaterSettingsState(
        loaded: loaded ?? this.loaded,
        fields: fields ?? this.fields,
        task: clearTask ? null : (task ?? this.task),
        op: clearTask ? null : (op ?? this.op),
        taskFields: clearTask ? const [] : (taskFields ?? this.taskFields),
        progress: clearTask ? null : (progress ?? this.progress),
        error: clearError ? null : (error ?? this.error),
        lastWrite: lastWrite ?? this.lastWrite,
        rebootNeeded: rebootNeeded ?? this.rebootNeeded,
      );
}

// ------------------------------------------------------------------ memory

/// The values read last, per server and repeater, so the screen has
/// something to show before anything is read again over the mesh (as the
/// web pane's browser cache). Passwords are never kept.
abstract class SettingsMemoryStore {
  Future<Map<String, SettingState>> load(String serverId, String publicKey);
  Future<void> save(String serverId, String publicKey, Map<String, SettingState> fields);
}

Map<String, Object?> settingsToJson(Map<String, SettingState> fields) => {
      for (final e in fields.entries)
        if (settingSpecs[e.key]?.kind != SettingKind.secret && e.value.at != null && (e.value.known || e.value.unsupported))
          e.key: {
            if (e.value.unsupported) 'u': 1 else 'v': e.value.value,
            't': e.value.at!.millisecondsSinceEpoch,
          },
    };

Map<String, SettingState> settingsFromJson(Object? j) {
  if (j is! Map) return {};
  final out = <String, SettingState>{};
  for (final e in j.entries) {
    final spec = settingSpecs[e.key];
    final v = e.value;
    if (spec == null || spec.kind == SettingKind.secret || v is! Map) continue;
    final t = v['t'];
    final at = t is int ? DateTime.fromMillisecondsSinceEpoch(t) : null;
    if (v['u'] == 1) {
      out[spec.key] = SettingState(unsupported: true, at: at);
    } else if (v['v'] is String) {
      out[spec.key] = SettingState(value: v['v'] as String, at: at);
    }
  }
  return out;
}

/// One JSON file per server, `data_<server>_repeater_settings.json`:
/// removing the server deletes it with the server's data.
class FileSettingsMemoryStore implements SettingsMemoryStore {
  FileSettingsMemoryStore(this._dir);
  final Future<Directory> Function() _dir;
  Future<void> _queue = Future.value();

  Future<File> _file(String serverId) async =>
      File('${(await _dir()).path}/data_${serverId}_repeater_settings.json');

  Future<Map<String, Object?>> _all(String serverId) async {
    try {
      final f = await _file(serverId);
      if (!await f.exists()) return {};
      final j = jsonDecode(await f.readAsString());
      return j is Map<String, Object?> ? j : {};
    } catch (_) {
      return {};
    }
  }

  @override
  Future<Map<String, SettingState>> load(String serverId, String publicKey) async {
    await _queue;
    return settingsFromJson((await _all(serverId))[publicKey.toLowerCase()]);
  }

  @override
  Future<void> save(String serverId, String publicKey, Map<String, SettingState> fields) {
    final next = _queue.then((_) async {
      final all = await _all(serverId);
      final key = publicKey.toLowerCase();
      final j = settingsToJson(fields);
      if (j.isEmpty) {
        all.remove(key);
      } else {
        all[key] = j;
      }
      final f = await _file(serverId);
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(all), flush: true);
      await tmp.rename(f.path);
    });
    _queue = next.catchError((_) {});
    return next;
  }
}

final settingsMemoryStoreProvider = Provider<SettingsMemoryStore>(
  (ref) => FileSettingsMemoryStore(() => ref.read(appDirProvider.future)),
);

// ------------------------------------------------------------------ notifier

/// The settings of one repeater (server id, public key). Not disposed with
/// the page: a read or write that ends after the page closed still lands
/// here, and the page opened again shows it running.
class RepeaterSettings extends Notifier<RepeaterSettingsState> {
  RepeaterSettings(this.key);
  final (String, String) key;
  late final SettingsMemoryStore _store = ref.read(settingsMemoryStoreProvider);
  StreamSubscription<OpProgress>? _progress;

  @override
  RepeaterSettingsState build() {
    ref.onDispose(() => _progress?.cancel());
    Future(() async {
      Map<String, SettingState> f;
      try {
        f = await _store.load(key.$1, key.$2);
      } catch (_) {
        f = {};
      }
      // A read that started meanwhile keeps what it learnt.
      state = state.copyWith(loaded: true, fields: {...f, ...state.fields});
    });
    return const RepeaterSettingsState();
  }

  void _save() => unawaited(_store.save(key.$1, key.$2, state.fields).catchError((Object _) {}));

  Future<T?> _run<T>(SettingsTask task, List<String> fields, Future<MeshOp<T>> Function(MeshBackend) start) async {
    state = state.copyWith(task: task, taskFields: fields, clearError: true, progress: null);
    try {
      final b = await ref.read(backendProvider(key.$1).future);
      final op = await start(b);
      state = state.copyWith(op: op);
      _progress = op.progress.listen((p) {
        if (state.op?.id == op.id) state = state.copyWith(progress: p);
      });
      return await op.result;
    } catch (e) {
      state = state.copyWith(error: e);
      return null;
    } finally {
      // Not awaited: a cancel need not complete before the state moves on.
      unawaited(_progress?.cancel());
      _progress = null;
      state = state.copyWith(clearTask: true);
    }
  }

  /// Reads [fields] from the node, in order. A field that failed keeps what
  /// was known of it, marked with the failure.
  Future<void> read(List<String> fields) async {
    if (state.busy || fields.isEmpty) return;
    final got = await _run(SettingsTask.read, fields, (b) => b.readRepeaterSettings(key.$2, fields));
    if (got == null) return;
    final now = DateTime.now();
    final next = {...state.fields};
    for (final f in fields) {
      final spec = settingSpecs[f];
      final r = got[f];
      if (spec == null || r == null) continue;
      final old = next[f] ?? const SettingState();
      if (r.hasValue) {
        final v = settingFromWire(spec, r.value!);
        next[f] = v == null
            ? SettingState(unsupported: true, at: now, fresh: true)
            // It answers a write that got no reply.
            : SettingState(value: v, at: now, fresh: true, written: old.written?.done ?? false ? old.written : null);
      } else if (r.status == 'unsupported') {
        next[f] = SettingState(unsupported: true, at: now, fresh: true);
      } else {
        next[f] = old.copyWith(readError: r.error ?? 'failed');
      }
    }
    state = state.copyWith(fields: next);
    _save();
  }

  /// Writes [values] (as sent). What the node took becomes the known value;
  /// an unsupported one is no longer known. Returns the result, null when
  /// the write failed as a whole ([RepeaterSettingsState.error]).
  Future<RepeaterSettingsWritten?> write(Map<String, String> values) async {
    if (state.busy || values.isEmpty) return null;
    final fields = values.keys.toList();
    final got = await _run(SettingsTask.write, fields, (b) => b.writeRepeaterSettings(key.$2, values));
    if (got == null) return null;
    final now = DateTime.now();
    final next = {...state.fields};
    var reboot = false;
    for (final f in fields) {
      final w = got.fields[f] ?? const RepeaterSettingWritten(status: 'failed', error: 'no_result');
      final old = next[f] ?? const SettingState();
      final secret = settingSpecs[f]?.writeOnly ?? false;
      if (w.status == 'reboot_required') reboot = true;
      if (w.done) {
        next[f] = SettingState(value: secret ? null : values[f], at: now, fresh: true, written: w);
      } else if (w.status == 'unsupported') {
        next[f] = SettingState(unsupported: true, at: now, fresh: true, written: w);
      } else {
        next[f] = old.copyWith(written: w);
      }
    }
    state = state.copyWith(fields: next, lastWrite: got, rebootNeeded: state.rebootNeeded || reboot);
    _save();
    return got;
  }

  /// Runs [action]; the outcome, null when it failed ([RepeaterSettingsState.error]).
  Future<RepeaterOutcome?> action(RepeaterAction action, {String? confirmName}) async {
    if (state.busy) return null;
    final got = await _run(
        SettingsTask.action, const [], (b) => b.repeaterAction(key.$2, action, confirmName: confirmName));
    if (got != null && action == RepeaterAction.reboot && (got.outcome == 'sent' || got.applied)) {
      state = state.copyWith(rebootNeeded: false);
    }
    return got;
  }

  /// Stops waiting (a read: the fields not read yet come back cancelled).
  Future<void> cancel() async {
    final op = state.op;
    if (op != null && op.cancellable) await op.cancel();
  }

  /// Forgets the outcome of the last write of every field (a new edit).
  void clearWritten() {
    if (state.fields.values.every((f) => f.written == null)) return;
    state = state.copyWith(fields: {for (final e in state.fields.entries) e.key: e.value.copyWith(clearWritten: true)});
  }

  /// The page opened again with nothing running: the outcomes of the last
  /// write and the last failure are old news (what was learnt stays).
  void forgetOutcomes() {
    if (state.busy) return;
    clearWritten();
    state = RepeaterSettingsState(loaded: state.loaded, fields: state.fields, rebootNeeded: state.rebootNeeded);
  }
}

final repeaterSettingsProvider =
    NotifierProvider.family<RepeaterSettings, RepeaterSettingsState, (String, String)>(RepeaterSettings.new);
