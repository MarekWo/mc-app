// The repeater console (WebView migration part 1, testing week T10): the
// rules of the server's `repeater.cli` the app needs before sending, and the
// per-repeater command history and transcript kept on the phone.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';

/// Bytes of one command (firmware 1.18; the server says when the radio
/// takes one less).
const maxCliBytes = 160;

/// Commands kept in the history of one repeater.
const maxCliHistory = 50;

/// Entries kept in the transcript of one repeater.
const maxCliTranscript = 100;

int cliBytes(String command) => utf8.encode(command).length;

/// A command as the node's firmware reads it: without leading blanks and the
/// optional two-byte `XX|` prefix, blanks collapsed, lower case. Mirrors
/// `_firmware_text` in mc-webui `app/domain/repeater_cli.py`.
String cliFirmwareText(String command) {
  List<int> raw = utf8.encode(command);
  List<int> lstrip(List<int> b) {
    var i = 0;
    while (i < b.length && b[i] == 0x20) {
      i++;
    }
    return b.sublist(i);
  }

  raw = lstrip(raw);
  while (raw.length > 2 && raw[2] == 0x7c) {
    raw = lstrip(raw.sublist(3));
  }
  final text = utf8.decode(raw, allowMalformed: true);
  return text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).join(' ').toLowerCase();
}

// What a remote node may not come back from: off for good, unreachable, or
// with another key. The server refuses these without `confirm_name` (400
// invalid_request, no field to tell it apart), so the app asks first. Keep in
// step with `_LOCK_OUT` in mc-webui `app/domain/repeater_cli.py`.
const _lockOut = [
  'poweroff',
  'shutdown',
  'erase',
  'start ota',
  'clkreboot',
  'tempradio',
  'set radio ',
  'set freq ',
  'set prv.key',
];

/// The server wants the repeater's name along with this command.
bool cliNeedsName(String command) {
  final t = '${cliFirmwareText(command)} ';
  return _lockOut.any(t.startsWith);
}

// Commands that carry a secret after their words.
const _secretWords = ['password', 'set guest.password', 'set prv.key'];

/// The command with its secret replaced, or null when it carries none. Such
/// commands are never kept in the history; the transcript keeps them masked.
String? cliMasked(String command) {
  final t = cliFirmwareText(command);
  for (final w in _secretWords) {
    if (t.startsWith('$w ')) return '$w ••••';
  }
  return null;
}

/// One command and what came of it.
class CliEntry {
  const CliEntry({
    required this.id,
    required this.command,
    required this.at,
    this.reply,
    this.errorCode,
    this.errorMessage,
    this.maybeDone = false,
    this.elapsedMs,
  });

  /// Unique in its transcript.
  final int id;

  /// As sent, or masked ([cliMasked]).
  final String command;
  final DateTime at;

  /// Null while waiting and when it failed.
  final String? reply;
  final String? errorCode;

  /// The server's own words for a refusal (400).
  final String? errorMessage;
  final bool maybeDone;
  final int? elapsedMs;

  bool get failed => errorCode != null;

  /// Neither a reply nor an error yet.
  bool get open => reply == null && !failed;

  /// What goes back into the input on a tap: a masked secret is not.
  String get retype => command.endsWith(' ••••') ? command.substring(0, command.length - 4) : command;

  Map<String, Object?> toJson() => {
        'id': id,
        'command': command,
        'at': at.millisecondsSinceEpoch,
        'reply': ?reply,
        'error': ?errorCode,
        'message': ?errorMessage,
        if (maybeDone) 'maybe_done': true,
        'elapsed_ms': ?elapsedMs,
      };

  static CliEntry? fromJson(Object? j) {
    if (j is! Map || j['command'] is! String || j['id'] is! num) return null;
    return CliEntry(
      id: (j['id'] as num).toInt(),
      command: j['command'] as String,
      at: DateTime.fromMillisecondsSinceEpoch((j['at'] as num?)?.toInt() ?? 0),
      reply: j['reply'] as String?,
      errorCode: j['error'] as String?,
      errorMessage: j['message'] as String?,
      maybeDone: j['maybe_done'] == true,
      elapsedMs: (j['elapsed_ms'] as num?)?.toInt(),
    );
  }
}

/// The history (oldest first, no repeats) and transcript of one repeater.
class CliMemory {
  const CliMemory({this.history = const [], this.transcript = const []});
  final List<String> history;
  final List<CliEntry> transcript;

  /// [command] moved to the end of the history.
  CliMemory remember(String command) {
    final h = [...history.where((c) => c != command), command];
    return CliMemory(history: h.length > maxCliHistory ? h.sublist(h.length - maxCliHistory) : h, transcript: transcript);
  }

  CliMemory withTranscript(List<CliEntry> t) =>
      CliMemory(history: history, transcript: t.length > maxCliTranscript ? t.sublist(t.length - maxCliTranscript) : t);

  Map<String, Object?> toJson() => {
        'history': history,
        'transcript': [for (final e in transcript) e.toJson()],
      };

  static CliMemory fromJson(Object? j) {
    if (j is! Map) return const CliMemory();
    return CliMemory(
      history: [for (final c in (j['history'] as List?) ?? const []) if (c is String) c],
      transcript: [
        for (final e in (j['transcript'] as List?) ?? const [])
          ?CliEntry.fromJson(e),
      ],
    );
  }
}

/// Where the consoles keep their memory.
abstract class CliMemoryStore {
  Future<CliMemory> load(String serverId, String publicKey);
  Future<void> save(String serverId, String publicKey, CliMemory memory);

  /// The favourite commands, shared by every console; null: never changed.
  Future<List<String>?> loadFavorites();

  /// [list] null: back to the defaults.
  Future<void> saveFavorites(List<String>? list);
}

/// One JSON file per server, `data_<server>_repeater_console.json` in the
/// app's directory: removing the server deletes it with the server's data.
class FileCliMemoryStore implements CliMemoryStore {
  FileCliMemoryStore(this._dir);
  final Future<Directory> Function() _dir;
  Future<void> _queue = Future.value();

  Future<File> _file(String serverId) async => File('${(await _dir()).path}/data_${serverId}_repeater_console.json');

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
  Future<CliMemory> load(String serverId, String publicKey) async {
    await _queue; // a save still writing
    return CliMemory.fromJson((await _all(serverId))[publicKey.toLowerCase()]);
  }

  Future<File> _favoritesFile() async => File('${(await _dir()).path}/repeater_console_favorites.json');

  @override
  Future<List<String>?> loadFavorites() async {
    await _queue;
    try {
      final f = await _favoritesFile();
      if (!await f.exists()) return null;
      final j = jsonDecode(await f.readAsString());
      return j is List ? [for (final c in j) if (c is String) c] : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveFavorites(List<String>? list) {
    final next = _queue.then((_) async {
      final f = await _favoritesFile();
      if (list == null) {
        if (await f.exists()) await f.delete();
        return;
      }
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(list), flush: true);
      await tmp.rename(f.path);
    });
    _queue = next.catchError((_) {});
    return next;
  }

  @override
  Future<void> save(String serverId, String publicKey, CliMemory memory) {
    final next = _queue.then((_) async {
      final all = await _all(serverId);
      final key = publicKey.toLowerCase();
      if (memory.history.isEmpty && memory.transcript.isEmpty) {
        all.remove(key);
      } else {
        all[key] = memory.toJson();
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

final cliMemoryStoreProvider =
    Provider<CliMemoryStore>((ref) => FileCliMemoryStore(() => ref.read(appDirProvider.future)));

/// A console's memory and the command in flight.
class CliConsoleState {
  const CliConsoleState({this.loaded = false, this.memory = const CliMemory(), this.pending, this.op, this.dropped = 0});
  final bool loaded;
  final CliMemory memory;

  /// The id of the entry waiting for its reply.
  final int? pending;
  final MeshOp<RepeaterCliReply>? op;

  /// Entries the transcript lost at its front since it was loaded.
  final int dropped;

  bool get sending => pending != null;

  CliConsoleState copyWith({CliMemory? memory, int? dropped, MeshOp<RepeaterCliReply>? op}) => CliConsoleState(
        loaded: loaded,
        memory: memory ?? this.memory,
        pending: pending,
        op: op ?? this.op,
        dropped: dropped ?? this.dropped,
      );
}

/// The console of one repeater (server id, public key). Not disposed with
/// the page: a reply that comes after the page closed still lands in the
/// transcript, and a page opened again shows the command still waiting.
class CliConsole extends Notifier<CliConsoleState> {
  CliConsole(this.key);
  final (String, String) key;
  late final CliMemoryStore _store = ref.read(cliMemoryStoreProvider);

  @override
  CliConsoleState build() {
    Future(() async {
      CliMemory m;
      try {
        m = await _store.load(key.$1, key.$2);
      } catch (_) {
        m = const CliMemory();
      }
      state = CliConsoleState(loaded: true, memory: m);
    });
    return const CliConsoleState();
  }

  void _set(CliConsoleState s) {
    state = s;
    unawaited(_store.save(key.$1, key.$2, s.memory).catchError((Object _) {}));
  }

  CliConsoleState _withTranscript(CliConsoleState s, List<CliEntry> t, {CliMemory? memory, int? pending, bool keepPending = true}) {
    final m = (memory ?? s.memory).withTranscript(t);
    return CliConsoleState(
      loaded: true,
      memory: m,
      pending: keepPending ? (pending ?? s.pending) : pending,
      op: keepPending ? s.op : null,
      dropped: s.dropped + t.length - m.transcript.length,
    );
  }

  /// Sends [command] (trimmed, checked by the page). Throws nothing: the
  /// outcome goes into the transcript.
  Future<void> send(String command, {String? confirmName}) async {
    if (!state.loaded || state.sending) return;
    final masked = cliMasked(command);
    final last = state.memory.transcript.isEmpty ? 0 : state.memory.transcript.last.id;
    final now = DateTime.now();
    final id = now.microsecondsSinceEpoch > last ? now.microsecondsSinceEpoch : last + 1;
    final entry = CliEntry(id: id, command: masked ?? command, at: now);
    final mem = masked == null ? state.memory.remember(command) : state.memory;
    _set(_withTranscript(state, [...mem.transcript, entry], memory: mem, pending: id));

    CliEntry done;
    try {
      final b = await ref.read(backendProvider(key.$1).future);
      final op = await b.repeaterCli(key.$2, command, confirmName: confirmName);
      state = state.copyWith(op: op);
      final r = await op.result;
      done = CliEntry(id: id, command: entry.command, at: now, reply: r.reply, elapsedMs: r.elapsedMs);
    } catch (e) {
      final a = e is ActionFailed ? e : ActionFailed('$e');
      done = CliEntry(
        id: id,
        command: entry.command,
        at: now,
        errorCode: a.code,
        errorMessage: a.message,
        maybeDone: a.maybeDone,
      );
    }
    _set(_withTranscript(state, [for (final e in state.memory.transcript) e.id == id ? done : e], keepPending: false));
  }

  void clearHistory() => _set(state.copyWith(memory: CliMemory(transcript: state.memory.transcript)));

  /// Empties the window; a command still waiting stays (its reply comes
  /// into it).
  void clearOutput() {
    final t = state.memory.transcript;
    final keep = [for (final e in t) if (e.id == state.pending) e];
    _set(state.copyWith(memory: CliMemory(history: state.memory.history, transcript: keep), dropped: state.dropped + t.length - keep.length));
  }
}

final cliConsoleProvider =
    NotifierProvider.family<CliConsole, CliConsoleState, (String, String)>(CliConsole.new);

/// The quick commands under the console window until the user changes them
/// (as the web pane).
const defaultCliFavorites = ['ver', 'clock', 'get name', 'get radio', 'get tx', 'neighbors'];

/// At most this many favourites.
const maxCliFavorites = 30;

/// The favourite commands (the chips under every console window).
class CliFavorites extends Notifier<List<String>> {
  late final CliMemoryStore _store = ref.read(cliMemoryStoreProvider);
  bool _changed = false;

  @override
  List<String> build() {
    Future(() async {
      try {
        final saved = await _store.loadFavorites();
        if (saved != null && !_changed) state = saved;
      } catch (_) {
        // the defaults
      }
    });
    return defaultCliFavorites;
  }

  void _set(List<String>? list) {
    _changed = true;
    state = list ?? defaultCliFavorites;
    unawaited(_store.saveFavorites(list).catchError((Object _) {}));
  }

  /// False when it is there already or the list is full.
  bool add(String command) {
    final c = command.trim();
    if (c.isEmpty || state.contains(c) || state.length >= maxCliFavorites) return false;
    _set([...state, c]);
    return true;
  }

  void remove(String command) => _set([...state.where((c) => c != command)]);

  /// [to]: the index after the move (ReorderableListView.onReorderItem).
  void move(int from, int to) {
    final l = [...state];
    l.insert(to, l.removeAt(from));
    _set(l);
  }

  void reset() => _set(null);
}

final cliFavoritesProvider = NotifierProvider<CliFavorites, List<String>>(CliFavorites.new);
