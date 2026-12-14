// The repeater console (WebView migration part 1, testing week T10): the
// rules of the server's `repeater.cli` the app needs before sending, and the
// per-repeater command history and transcript kept on the phone.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';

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
    required this.command,
    required this.at,
    this.reply,
    this.errorCode,
    this.errorMessage,
    this.maybeDone = false,
    this.elapsedMs,
  });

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

  Map<String, Object?> toJson() => {
        'command': command,
        'at': at.millisecondsSinceEpoch,
        'reply': ?reply,
        'error': ?errorCode,
        'message': ?errorMessage,
        if (maybeDone) 'maybe_done': true,
        'elapsed_ms': ?elapsedMs,
      };

  static CliEntry? fromJson(Object? j) {
    if (j is! Map || j['command'] is! String) return null;
    return CliEntry(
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
