// Channels (stage 4.7): what a channel is to the app, and the rules the
// server applies to names, keys and share links, so the app can check them
// before anything is sent and tell a joined channel from a new one.
//
// A channel key lets anyone read and write in the channel: it is shown only
// where the user asked for it (share) and never logged.
import 'dart:convert';

import 'package:crypto/crypto.dart';

/// One channel on the radio (GET /channels/{id}).
class ChannelInfo {
  const ChannelInfo({
    required this.id,
    required this.conversationId,
    required this.name,
    this.slot,
    this.region,
    this.isPublic = false,
  });

  /// `k` + 16 hex (from the key) or `n` + 16 hex (from the name).
  final String id;
  final String conversationId;
  final String name;

  /// Device slot today (reused after a delete, never an id).
  final int? slot;

  /// Region scope of its sends; null: none.
  final String? region;

  /// The Public channel in slot 0: it cannot be deleted.
  final bool isPublic;

  bool get hashtag => name.startsWith('#');
}

/// What it takes to join a channel (GET /channels/{id}/share). [key] lets
/// anyone in: shown on the share screen only, never stored or logged.
class ChannelShareInfo {
  const ChannelShareInfo({required this.name, required this.key, required this.uri, this.region});
  final String name;
  final String key;
  final String uri;
  final String? region;
}

/// A channel to join: from a meshcore://channel/add link (QR, another app,
/// a share card), a #name, or a typed name and key.
class ChannelInvite {
  const ChannelInvite({required this.name, this.key, this.regionScope});

  /// As written: a hashtag channel's key comes from the name, case included.
  final String name;

  /// 32 lower-case hex; null for a #name (its key comes from the name) or a
  /// new private channel (the server makes one up).
  final String? key;

  /// The region the sender scoped the channel to (`#pl` or `pl`); a name
  /// of this server's registry is looked up before joining.
  final String? regionScope;

  bool get hashtag => name.startsWith('#');

  /// The key the radio will use: the given one, else a #name's own. Null
  /// for a private channel without a key (a new one).
  String? get effectiveKey => key ?? (hashtag ? hashtagKeyHex(name) : null);

  /// The channel id the server will give it, when the key is known.
  String? get channelId {
    final k = effectiveKey;
    return k == null ? null : channelIdForKey(k);
  }

  /// The link [parseLink] reads. [key]: 32 hex.
  static String linkFor(String name, String key, {String? region}) =>
      'meshcore://channel/add?name=${Uri.encodeQueryComponent(name).replaceAll('+', '%20')}&secret=${key.toLowerCase()}'
      '${region == null ? '' : '&region_scope=${Uri.encodeQueryComponent(region)}'}';

  /// `meshcore://channel/add?name=..&secret=..[&region_scope=..]` (the
  /// official format; the server reads the same). Null when [text] is not
  /// one. A repeated parameter is refused: the link could show one channel
  /// and join another.
  static ChannelInvite? parseLink(String text) {
    final s = text.trim();
    final Uri u;
    try {
      u = Uri.parse(s);
    } on FormatException {
      return null;
    }
    if (u.scheme.toLowerCase() != 'meshcore' || u.host.toLowerCase() != 'channel' || u.path != '/add') {
      return null;
    }
    if (u.queryParametersAll.values.any((v) => v.length > 1)) return null;
    final name = (u.queryParameters['name'] ?? '').trim();
    final secret = (u.queryParameters['secret'] ?? '').trim().toLowerCase();
    if (name.isEmpty || channelNameError(name, hasKey: true) != null) return null;
    final String? key;
    if (secret.isEmpty) {
      if (!name.startsWith('#')) return null;
      key = null;
    } else {
      if (channelKeyError(secret) != null) return null;
      key = secret;
    }
    final scope = (u.queryParameters['region_scope'] ?? '').trim();
    return ChannelInvite(name: name, key: key, regionScope: scope.isEmpty ? null : scope);
  }
}

/// Why [name] cannot be a channel name; null when it can. [hasKey]: a key
/// comes with it (any name then); without one only a #name or letters,
/// digits, `_` and `-` (the server makes the key up).
ChannelNameError? channelNameError(String name, {required bool hasKey}) {
  final n = name.trim();
  if (n.isEmpty || n == '#') return ChannelNameError.empty;
  if (utf8.encode(n).length > 31) return ChannelNameError.tooLong;
  if (RegExp(r'[\x00-\x1f\x7f]').hasMatch(n)) return ChannelNameError.badChars;
  if (!hasKey && !n.startsWith('#') && !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(n)) {
    return ChannelNameError.badChars;
  }
  return null;
}

enum ChannelNameError { empty, tooLong, badChars }

/// Why [key] is no channel key (32 hex, not all zero); null when it is.
ChannelKeyError? channelKeyError(String key) {
  final k = key.trim().toLowerCase();
  if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(k)) return ChannelKeyError.format;
  // A slot with a null key catches every foreign packet sent with one.
  if (RegExp(r'^0+$').hasMatch(k)) return ChannelKeyError.allZero;
  return null;
}

enum ChannelKeyError { format, allZero }

/// The key of a #channel: SHA-256 of its name (# included, as written),
/// first 16 bytes (the firmware's and the server's rule).
String hashtagKeyHex(String name) => _hex(sha256.convert(utf8.encode(name.trim())).bytes.sublist(0, 16));

/// The server's channel id for a key: `k` + 16 hex of SHA-256 over it.
String channelIdForKey(String keyHex) {
  final k = keyHex.toLowerCase();
  final bytes = <int>[for (var i = 0; i + 1 < k.length; i += 2) int.parse(k.substring(i, i + 2), radix: 16)];
  return 'k${_hex(sha256.convert(bytes).bytes).substring(0, 16)}';
}

/// The registry name of [scope] (`#pl` or `pl`) among [names]. A leading #
/// does not count (the scope key is the same), case does: `PL` has another
/// key than `pl`, so it is not the sender's region. Null when not there.
String? matchRegion(String scope, Iterable<String> names) {
  String norm(String s) => s.trim().replaceFirst(RegExp(r'^#'), '');
  final want = norm(scope);
  if (want.isEmpty) return null;
  for (final n in names) {
    if (norm(n) == want) return n;
  }
  return null;
}

String _hex(List<int> bytes) => [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
