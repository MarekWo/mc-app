import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// The app's only logger.
///
/// Rules: never pass tokens, passwords, Authorization headers, message texts
/// or full server addresses. Pass event names and small structured facts.
/// [redact] is applied to every value as a second line of defence.
///
/// Debug builds print to the console. Any build also writes to [sink] when
/// the user switched the diagnostic log on (Settings): a file in the app's
/// own external storage, one per isolate, so a release build on a phone can
/// be measured (adb pull) without being debuggable.
class Log {
  Log(this.tag);

  final String tag;

  /// Where lines go besides the console; null: nowhere.
  static LogSink? sink;

  static final _secretLike = RegExp(
      r'(token|password|authorization|x-mc-token)\s*[:=]\s*(?!Basic <redacted>)\S+',
      caseSensitive: false);
  static final _basicAuth = RegExp(r'Basic\s+[A-Za-z0-9+/=]+');
  static final _userInfo = RegExp(r'(https?|wss?)://[^/@\s]+@');

  static String redact(String s) => s
      .replaceAll(_basicAuth, 'Basic <redacted>')
      .replaceAllMapped(_secretLike, (m) => '${m[1]}=<redacted>')
      .replaceAllMapped(_userInfo, (m) => '${m[1]}://<redacted>@');

  void i(String event, [Map<String, Object?> facts = const {}]) {
    final s = sink;
    if (!kDebugMode && s == null) return;
    final f = facts.entries.map((e) => '${e.key}=${redact('${e.value}')}');
    final line = '[$tag] $event ${f.join(' ')}';
    if (kDebugMode) debugPrint(line);
    s?.write(line);
  }
}

abstract interface class LogSink {
  void write(String line);
}

/// Appends timestamped lines to `<dir>/<name>.log`; at [maxBytes] the file
/// moves to `<name>.1.log` (one old file kept).
class FileLogSink implements LogSink {
  FileLogSink(Directory dir, String name, {this.maxBytes = 2 * 1024 * 1024})
      : _file = File(p.join(dir.path, '$name.log')),
        _old = File(p.join(dir.path, '$name.1.log')) {
    dir.createSync(recursive: true);
  }

  final File _file;
  final File _old;
  final int maxBytes;
  int _sinceCheck = 0;

  @override
  void write(String line) {
    try {
      final now = DateTime.now();
      _file.writeAsStringSync('${now.toIso8601String()} $line\n',
          mode: FileMode.append, flush: true);
      if (++_sinceCheck >= 100) {
        _sinceCheck = 0;
        if (_file.lengthSync() > maxBytes) {
          if (_old.existsSync()) _old.deleteSync();
          _file.renameSync(_old.path);
        }
      }
    } catch (_) {
      // A full or missing disk must never break the app.
    }
  }
}
