import 'package:flutter/foundation.dart';

/// The app's only logger.
///
/// Rules: never pass tokens, passwords, Authorization headers, message texts
/// or full server addresses. Pass event names and small structured facts.
/// [redact] is applied to every value as a second line of defence.
class Log {
  Log(this.tag);

  final String tag;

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
    if (!kDebugMode) return;
    final f = facts.entries.map((e) => '${e.key}=${redact('${e.value}')}');
    debugPrint('[$tag] $event ${f.join(' ')}');
  }
}
