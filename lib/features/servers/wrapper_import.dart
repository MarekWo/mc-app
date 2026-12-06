// Addresses saved by the mc-webui WebView app, the previous app under the
// same application id (ADR-005 point 4). On the first start after the update
// they are offered for pairing instead of an empty form.
import 'package:flutter/services.dart';

import '../../core/log.dart';
import 'server_config.dart';

class WrapperServer {
  const WrapperServer({required this.baseUrl, this.proxyUser, this.proxyPassword});

  final String baseUrl;

  /// The reverse-proxy login the old app saved for this host.
  final String? proxyUser;
  final String? proxyPassword;

  @override
  String toString() => 'WrapperServer($baseUrl, proxy: ${proxyUser != null})';
}

class WrapperImport {
  static const _channel = MethodChannel('mc_app/wrapper');
  static final _log = Log('import');

  /// What the old app saved, newest first, minus addresses in [known].
  /// Null when it could not be read (try again next start).
  static Future<List<WrapperServer>?> read({Iterable<String> known = const []}) async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>('read');
      final out = parse(raw ?? const {}, known: known);
      _log.i('read', {'found': out.length});
      return out;
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (e) {
      _log.i('read_failed', {'code': e.code});
      return null;
    }
  }

  /// [raw]: `url` (current address), `history` (recent, newest first),
  /// `users` / `passwords` (host -> proxy login).
  static List<WrapperServer> parse(Map<String, Object?> raw, {Iterable<String> known = const []}) {
    final users = _strMap(raw['users']);
    final passwords = _strMap(raw['passwords']);
    // An address counts as paired when host and port match: the old app may
    // have saved it with a path or another scheme than the one paired
    // (seen on the phone in 4.3: the offer stayed after pairing).
    String key(String url) {
      final u = Uri.parse(url);
      return '${u.host.toLowerCase()}:${u.hasPort ? u.port : (u.scheme == 'http' ? 80 : 443)}';
    }
    final seen = {
      for (final k in known)
        if (normalizeBaseUrl(k) != null) key(normalizeBaseUrl(k)!),
    };
    final out = <WrapperServer>[];
    final candidates = [
      if (raw['url'] is String) raw['url'] as String,
      if (raw['history'] is List) ...(raw['history'] as List).whereType<String>(),
    ];
    for (final c in candidates) {
      final base = normalizeBaseUrl(c);
      if (base == null || !seen.add(key(base))) continue;
      final host = Uri.parse(base).host;
      final user = users[host];
      out.add(WrapperServer(
        baseUrl: base,
        proxyUser: user == null || user.isEmpty ? null : user,
        proxyPassword: user == null || user.isEmpty ? null : passwords[host],
      ));
    }
    return out;
  }

  static Map<String, String> _strMap(Object? v) => v is Map
      ? {
          for (final e in v.entries)
            if (e.key is String && e.value is String) e.key as String: e.value as String,
        }
      : const {};

  /// The old app kept proxy passwords in plain preferences; once the offer
  /// is done they are dropped (paired servers keep theirs in secure storage).
  static Future<void> clearSecrets() async {
    try {
      await _channel.invokeMethod<void>('clearSecrets');
    } on MissingPluginException {
      // not Android
    }
  }

  /// Removes the old app's notification channels (left over after the update).
  static Future<void> deleteOldChannels() async {
    try {
      await _channel.invokeMethod<void>('deleteOldChannels');
    } on MissingPluginException {
      // not Android
    }
  }
}
