// Message text and status line rules, ported from the web UI so both show a
// message the same way: static/js/message-utils.js (processMessageContent),
// share-tokens.js (MCShare.parse), app.js (buildEchoPaths, quoteTo,
// generateAvatar, mentions autocomplete) and datetime-utils.js
// (formatTimestamp). Pure Dart, no widgets: the rules are unit-tested.
import 'dart:convert';
import 'dart:math' as math;

import '../../core/backend/mesh_backend.dart';

// ------------------------------------------------------------------ parts

/// One run of a message body. [quoted]: inside a `>` quote.
sealed class ChatPart {
  const ChatPart({this.quoted = false});
  final bool quoted;
}

class PlainPart extends ChatPart {
  const PlainPart(this.text, {super.quoted});
  final String text;
}

/// `@[name]`.
class MentionPart extends ChatPart {
  const MentionPart(this.name, {super.quoted});
  final String name;
}

/// `#name` in a channel (the web UI links it to the channel of that name).
class ChannelLinkPart extends ChatPart {
  const ChannelLinkPart(this.name, {super.quoted});

  /// Without the `#`.
  final String name;
}

class UrlPart extends ChatPart {
  const UrlPart(this.url, {super.quoted});
  final String url;
}

/// An e-mail address (the app's addition; the web UI leaves them as text).
class EmailPart extends ChatPart {
  const EmailPart(this.address, {super.quoted});
  final String address;
}

/// A shared contact, channel or position (MeshCore share formats).
class SharePart extends ChatPart {
  const SharePart(this.share, {super.quoted});
  final ShareToken share;
}

// ----------------------------------------------------------- share tokens

sealed class ShareToken {
  const ShareToken(this.raw);
  final String raw;
}

class ContactShare extends ShareToken {
  const ContactShare(super.raw, {required this.publicKey, required this.type, required this.name, this.uri});
  final String publicKey;
  final NodeType type;
  final String name;

  /// The `meshcore://contact/add` link it came as; null for the compact token.
  final String? uri;
}

class ChannelShare extends ShareToken {
  const ChannelShare(super.raw, {required this.name, this.secret, this.regionScope});
  final String name;
  final String? secret;
  final String? regionScope;

  bool get hashtag => name.startsWith('#');
}

class LocationShare extends ShareToken {
  const LocationShare(super.raw, {required this.lat, required this.lon});
  final double lat;
  final double lon;

  /// Six decimals, as the official app writes it.
  String get coords => '${lat.toStringAsFixed(6)},${lon.toStringAsFixed(6)}';
}

/// `<64-hex:type:name>` (the official app's compact contact token).
final _contactToken = RegExp(r'<([0-9a-fA-F]{64}):(\d{1,2}):([^>\n]{1,120})>');
final _meshcoreUri = RegExp(r'''meshcore://(contact|channel)/add\?[^\s<>"']+''', caseSensitive: false);

/// Bare `lat,lon`, both with at least 3 decimals, not inside a longer number.
final _location = RegExp(r'(?<![\w.])(-?\d{1,2}\.\d{3,10})\s*,\s*(-?\d{1,3}\.\d{3,10})(?![\w.])');
final _urlSpan = RegExp(r'''(?:https?|meshcore)://[^\s<>"']+''', caseSensitive: false);

NodeType _contactType(String? v) {
  final n = int.tryParse(v ?? '');
  return (n != null && n >= 1 && n <= 4) ? NodeType.of(n) : NodeType.chat;
}

bool validLatLon(double lat, double lon) =>
    lat.isFinite && lon.isFinite && lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180 && !(lat == 0 && lon == 0);

Map<String, String>? _query(String uri) {
  try {
    final u = Uri.parse(uri);
    // A repeated parameter: the web UI's URLSearchParams takes the first.
    final out = <String, String>{};
    u.queryParametersAll.forEach((k, v) => out[k] = v.isEmpty ? '' : v.first);
    return out;
  } on FormatException {
    return null;
  }
}

ShareToken? _shareUri(String raw, bool channel) {
  final q = _query(raw);
  if (q == null) return null;
  if (channel) {
    final name = (q['name'] ?? '').trim();
    final secret = (q['secret'] ?? '').trim().toLowerCase();
    final validSecret = RegExp(r'^[0-9a-f]{32}$').hasMatch(secret);
    if (name.isEmpty) return null;
    if (!validSecret && !name.startsWith('#')) return null;
    final scope = (q['region_scope'] ?? '').trim();
    return ChannelShare(raw, name: name, secret: validSecret ? secret : null, regionScope: scope.isEmpty ? null : scope);
  }
  final key = (q['public_key'] ?? '').trim().toLowerCase();
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) return null;
  return ContactShare(raw, publicKey: key, type: _contactType(q['type']), name: (q['name'] ?? '').trim(), uri: raw);
}

/// Share tokens in [text], ordered and not overlapping (MCShare.parse).
List<(int, ShareToken)> parseShares(String text) {
  final found = <(int, int, ShareToken)>[];
  for (final m in _contactToken.allMatches(text)) {
    found.add((
      m.start,
      m.end - m.start,
      ContactShare(m[0]!, publicKey: m[1]!.toLowerCase(), type: _contactType(m[2]), name: m[3]!.trim()),
    ));
  }
  for (final m in _meshcoreUri.allMatches(text)) {
    final t = _shareUri(m[0]!, m[1]!.toLowerCase() == 'channel');
    if (t != null) found.add((m.start, m.end - m.start, t));
  }
  final urls = [for (final m in _urlSpan.allMatches(text)) (m.start, m.end)];
  for (final m in _location.allMatches(text)) {
    final lat = double.parse(m[1]!), lon = double.parse(m[2]!);
    if (!validLatLon(lat, lon)) continue;
    if (urls.any((u) => m.start < u.$2 && m.end > u.$1)) continue;
    found.add((m.start, m.end - m.start, LocationShare(m[0]!, lat: lat, lon: lon)));
  }
  found.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : b.$2.compareTo(a.$2));
  final out = <(int, ShareToken)>[];
  var consumed = -1;
  for (final f in found) {
    if (f.$1 < consumed) continue;
    out.add((f.$1, f.$3));
    consumed = f.$1 + f.$2;
  }
  return out;
}

// ---------------------------------------------------------- the pipeline

// Private-use markers stand in for the HTML the web UI builds, so the same
// regular expressions (anchors included) apply in the same order.
const _shOpen = '\uE000', _shClose = '\uE001';
const _mOpen = '\uE010', _mClose = '\uE011';
const _cOpen = '\uE012', _cClose = '\uE013';
const _qOpen = '\uE014', _qClose = '\uE015';
const _uOpen = '\uE016', _uClose = '\uE017';

/// The line break after a legacy quote (the web UI's <br>: not a line start
/// for the quote rule).
const _br = '\uE018';
final _markers = RegExp('[\uE000-\uE01F]');

/// No line break or share token inside a name (the app's rule; the web UI
/// would let them in and render oddly).
final _mention = RegExp('@\\[([^\\]\\n\uE000\uE001]+)\\]');
/// For [isEmojiOnly] and the like: the web UI's rule.
final _mentionAny = RegExp(r'@\[([^\]]+)\]');
/// The web UI matches on escaped HTML, where `"`, `'`, `<`, `>` and `&`
/// end in `;`, a prefix it accepts: so these count as a prefix too.
final _channelLink = RegExp(r'''(^|[\s.,!?:;()\[\]"'<>&])#([a-zA-Z0-9_-]{2,})''');
final _legacyQuote = RegExp(r'»([^«]+)«\s*');

/// A quote line: at a line start, or right after a mention.
final _quote = RegExp('(^|\\n|$_mClose[ \\t]*)>[ \\t]*([^\\n]*)');

/// The web UI's URL rule (http/https only).
final _url = RegExp(r'(https?://[^\s<>"{}|\\^`\[\]' '\uE000-\uE01F' r']+)');
final _email = RegExp(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}");

/// Splits a message body into parts, as the web UI renders it: share tokens,
/// then `@[mentions]`, `#channel` links (channels only), `>` quotes and
/// links. E-mail addresses are linked as well (not in the web UI).
List<ChatPart> parseMessage(String text, {bool channelLinks = true}) {
  if (text.isEmpty) return const [];
  // Markers inside the text itself would be read as structure.
  final clean = text.replaceAll(_markers, '\uFFFD');
  final shares = parseShares(clean);
  final buf = StringBuffer();
  var at = 0;
  for (var i = 0; i < shares.length; i++) {
    final (idx, t) = shares[i];
    buf
      ..write(clean.substring(at, idx))
      ..write('$_shOpen$i$_shClose');
    at = idx + t.raw.length;
  }
  buf.write(clean.substring(at));
  var s = buf.toString();

  s = s.replaceAllMapped(_mention, (m) => '$_mOpen${m[1]}$_mClose');
  if (channelLinks) {
    s = s.replaceAllMapped(_channelLink, (m) => '${m[1]}$_cOpen${m[2]}$_cClose');
  }
  s = s.replaceAllMapped(_legacyQuote, (m) => '$_qOpen${m[1]}$_qClose$_br');
  s = s.replaceAllMapped(_quote, (m) {
    if (m[2]!.trim().isEmpty) return m[0]!;
    return '${m[1]}$_qOpen${m[2]}$_qClose';
  });
  // Links are not looked for inside mentions or channel links.
  s = _outsideOf(s, _mOpen, _mClose, (t) => t.replaceAllMapped(_url, (m) => '$_uOpen${m[1]}$_uClose'));

  final parts = <ChatPart>[];
  var quoted = false;
  final plain = StringBuffer();
  void flush() {
    if (plain.isEmpty) return;
    _emailSplit(plain.toString(), quoted, parts);
    plain.clear();
  }

  String readUntil(int from, String close) {
    final end = s.indexOf(close, from);
    return end < 0 ? s.substring(from) : s.substring(from, end);
  }

  for (var i = 0; i < s.length;) {
    final ch = s[i];
    switch (ch) {
      case _qOpen:
        flush();
        quoted = true;
        i++;
      case _qClose:
        flush();
        quoted = false;
        i++;
      case _br:
        plain.write('\n');
        i++;
      case _mOpen || _cOpen || _uOpen || _shOpen:
        flush();
        final close = switch (ch) {
          _mOpen => _mClose,
          _cOpen => _cClose,
          _uOpen => _uClose,
          _ => _shClose,
        };
        final body = readUntil(i + 1, close);
        switch (ch) {
          case _mOpen:
            parts.add(MentionPart(_strip(body), quoted: quoted));
          case _cOpen:
            parts.add(ChannelLinkPart(body, quoted: quoted));
          case _uOpen:
            parts.add(UrlPart(_strip(body), quoted: quoted));
          default:
            final n = int.tryParse(body);
            if (n != null && n < shares.length) parts.add(SharePart(shares[n].$2, quoted: quoted));
        }
        i += body.length + 2;
      default:
        plain.write(ch);
        i++;
    }
  }
  flush();
  return parts;
}

String _strip(String s) => s.replaceAll(_markers, '');

/// Applies [f] to the text outside `open..close` spans.
String _outsideOf(String s, String open, String close, String Function(String) f) {
  final out = StringBuffer();
  var at = 0;
  while (true) {
    final o = s.indexOf(open, at);
    if (o < 0) break;
    final c = s.indexOf(close, o);
    if (c < 0) break;
    out
      ..write(f(s.substring(at, o)))
      ..write(s.substring(o, c + 1));
    at = c + 1;
  }
  out.write(f(s.substring(at)));
  return out.toString();
}

void _emailSplit(String text, bool quoted, List<ChatPart> out) {
  var at = 0;
  for (final m in _email.allMatches(text)) {
    if (m.start > at) out.add(PlainPart(text.substring(at, m.start), quoted: quoted));
    out.add(EmailPart(m[0]!, quoted: quoted));
    at = m.end;
  }
  if (at < text.length) out.add(PlainPart(text.substring(at), quoted: quoted));
}

// The analyzer checks patterns without the unicode flag (\p{...} works).
final _emojiOnly = RegExp(
  // ignore: valid_regexps
  r'^[\p{Extended_Pictographic}\p{Emoji_Modifier}\p{Emoji_Modifier_Base}\p{Emoji_Component}\uFE0F\u200D\s]+$',
  unicode: true,
);

// ignore: valid_regexps
final _pictographic = RegExp(r'\p{Extended_Pictographic}', unicode: true);

/// The web UI enlarges a message that is only emoji (mentions aside). Its
/// rule also takes digits, `#` and `*` (emoji components), so "73" grew
/// large there; here one pictograph at least is needed.
bool isEmojiOnly(String text) {
  final rest = text.replaceAll(_mentionAny, '').trim();
  return rest.isNotEmpty && _emojiOnly.hasMatch(rest) && _pictographic.hasMatch(rest);
}

// ---------------------------------------------------------- reply, quote

/// What "reply" puts in the composer.
String replyPrefix(String name) => '@[$name] ';

/// The web UI's default quote length (chat settings `quote_max_bytes`, not
/// in /api/v1).
const quoteMaxBytesDefault = 20;

/// [text] cut to at most [maxBytes] UTF-8 bytes, never inside a character.
String truncateToBytes(String text, int maxBytes) {
  if (utf8.encode(text).length <= maxBytes) return text;
  final out = StringBuffer();
  var used = 0;
  for (final r in text.runes) {
    final ch = String.fromCharCode(r);
    final n = utf8.encode(ch).length;
    if (used + n > maxBytes) break;
    out.write(ch);
    used += n;
  }
  return out.toString();
}

/// `@[name] >line` per line, then a new line for the answer (insertQuote).
String quoteBlock(String name, String quoted) =>
    '@[$name] ${quoted.split('\n').map((l) => '>$l').join('\n')}\n';

/// Puts [insert] into [text] at the selection; returns the new text and the
/// cursor after the insert. An invalid selection appends.
(String, int) insertAt(String text, int selStart, int selEnd, String insert) {
  var a = selStart, b = selEnd;
  if (a < 0 || b < 0 || a > text.length || b > text.length) {
    a = b = text.length;
  }
  if (a > b) (a, b) = (b, a);
  final out = text.substring(0, a) + insert + text.substring(b);
  return (out, a + insert.length);
}

// ------------------------------------------------------------- mentions

/// The `@query` being typed before [cursor], or null (handleMentionInput:
/// the last `@` before the cursor with no blank after it).
({int start, String query})? mentionQueryAt(String text, int cursor) {
  if (cursor < 0 || cursor > text.length) return null;
  final before = text.substring(0, cursor);
  final at = before.lastIndexOf('@');
  if (at < 0) return null;
  final q = before.substring(at + 1);
  if (RegExp(r'\s').hasMatch(q)) return null;
  // A finished `@[name]` is not a query.
  if (q.startsWith('[') && q.contains(']')) return null;
  return (start: at, query: q.startsWith('[') ? q.substring(1) : q);
}

/// Replaces `@query` (from [start] to [cursor]) with `@[name] `.
(String, int) applyMention(String text, int start, int cursor, String name) {
  final m = '@[$name] ';
  return (text.substring(0, start) + m + text.substring(cursor), start + m.length);
}

/// Names matching [query] anywhere (case-insensitive), at most [limit]:
/// [recent] (this conversation's senders, newest first) before [others].
List<String> mentionCandidates(String query, Iterable<String> recent, Iterable<String> others, {int limit = 10}) {
  final q = query.toLowerCase();
  final seen = <String>{};
  final out = <String>[];
  for (final n in [...recent, ...others]) {
    if (n.isEmpty || n.contains(']') || !seen.add(n)) continue;
    if (!n.toLowerCase().contains(q)) continue;
    out.add(n);
    if (out.length >= limit) break;
  }
  return out;
}

// --------------------------------------------------------------- avatars

int _toInt32(int v) => (v & 0xFFFFFFFF) >= 0x80000000 ? (v & 0xFFFFFFFF) - 0x100000000 : v & 0xFFFFFFFF;

/// Hue of a sender's colour, as the web UI's getAvatarColor (hsl(h, 65%,
/// 45%)). JavaScript wraps only the shift to 32 bits; the sum does not.
int avatarHue(String name) {
  var hash = 0;
  for (final c in name.codeUnits) {
    final shifted = _toInt32(_toInt32(hash) << 5);
    hash = c + (shifted - hash);
  }
  return hash.abs() % 360;
}

final _emojiSeq = RegExp(
  // ignore: valid_regexps
  r'(\p{Emoji_Presentation}|\p{Emoji}\uFE0F)(\u200D(\p{Emoji_Presentation}|\p{Emoji}\uFE0F))*',
  unicode: true,
);

/// The first emoji of a name (shown instead of initials).
String? firstEmoji(String name) => _emojiSeq.firstMatch(name)?[0];

/// One or two letters: the first letters of the first two words.
String initials(String name) {
  final clean = name.replaceAll(_emojiSeq, '').trim();
  if (clean.isEmpty) return '?';
  final words = clean.split(RegExp(r'[\s_\-]+')).where((w) => w.isNotEmpty).toList();
  String first(String w) => String.fromCharCode(w.runes.first);
  if (words.length >= 2) return (first(words[0]) + first(words[1])).toUpperCase();
  if (words.length == 1) return first(words[0]).toUpperCase();
  return '?';
}

// ---------------------------------------------------------------- routes

/// `a1b2` -> [A1, B2] by [hashSize] bytes per hop; not hex: empty.
List<String> routeSegments(String? path, int? hashSize) {
  if (path == null || path.isEmpty || !RegExp(r'^[0-9a-fA-F]+$').hasMatch(path)) return const [];
  final w = 2 * ((hashSize == null || hashSize < 1) ? 1 : hashSize);
  return [
    for (var i = 0; i < path.length; i += w) path.substring(i, math.min(i + w, path.length)).toUpperCase(),
  ];
}

/// `A1\u2192B2\u2192C3`, or `A1\u2192\u2026\u2192D4` past three hops (as the route
/// map's list; Marek, 2026-12-18: four 3-byte hops took two lines).
String shortRoute(String? path, int? hashSize) {
  final s = routeSegments(path, hashSize);
  if (s.length > 3) return '${s.first}\u2192\u2026\u2192${s.last}';
  return s.join('\u2192');
}

/// One heard copy as the paths list shows it.
class EchoView {
  const EchoView({required this.segments, this.snr, required this.hashSize, this.delivered = false, this.damaged = false});
  final List<String> segments;
  final double? snr;
  final int hashSize;

  /// The copy the radio decoded (the others were dropped as duplicates).
  final bool delivered;

  /// The stored path is damaged.
  final bool damaged;

  bool get direct => segments.isEmpty && !damaged;
  int get hops => segments.length;
}

/// The copies of [m] for the list (buildEchoPaths): the one matching the
/// message's hop count and SNR (within one 0.25 dB step) is marked
/// delivered. Own messages have none delivered.
List<EchoView> echoViews(ChatMessage m, List<EchoInfo> echoes) {
  final views = <EchoView>[];
  var marked = false;
  for (final e in echoes) {
    final size = e.hashSize ?? m.hashSize ?? 1;
    final segs = routeSegments(e.path, size);
    var delivered = false;
    if (!marked && !m.own && m.hops != null && e.path != null) {
      final snrOk = m.snr == null || e.snr == null || (e.snr! - m.snr!).abs() <= 0.26;
      if (segs.length == m.hops && snrOk) delivered = marked = true;
    }
    views.add(EchoView(segments: segs, snr: e.snr, hashSize: size, delivered: delivered, damaged: e.path == null));
  }
  return views;
}

/// Repeaters that repeated an own message: distinct first hops, upper case
/// (the web UI's echo badge).
List<String> echoRepeaters(List<EchoInfo> echoes, int? messageHashSize) {
  final size = echoes.isNotEmpty ? (echoes.first.hashSize ?? messageHashSize ?? 1) : (messageHashSize ?? 1);
  final out = <String>[];
  for (final e in echoes) {
    final p = e.path;
    if (p == null || p.isEmpty) continue;
    final first = p.substring(0, math.min(2 * size, p.length)).toUpperCase();
    if (!out.contains(first)) out.add(first);
  }
  return out;
}

// ------------------------------------------------------------------ time

/// Today: the clock; yesterday: [yesterday] + clock; older: date + clock
/// (formatTimestamp). [clock] and [date] format a local DateTime.
String messageTime(
  int tsSeconds, {
  required DateTime now,
  required String yesterday,
  required String Function(DateTime) clock,
  required String Function(DateTime) date,
}) {
  final d = DateTime.fromMillisecondsSinceEpoch(tsSeconds * 1000);
  bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  if (sameDay(d, now)) return clock(d);
  final y = DateTime(now.year, now.month, now.day - 1);
  if (sameDay(d, y)) return '$yesterday ${clock(d)}';
  return '${date(d)} ${clock(d)}';
}

/// Index (in [messages], oldest first) of the first unread message from
/// someone else, or null: none, or never read (the web UI shows no divider
/// then, every message would be "new").
int? unreadDividerIndex(List<ChatMessage> messages, int readTs) {
  if (readTs <= 0) return null;
  for (var i = 0; i < messages.length; i++) {
    final m = messages[i];
    if (!m.own && m.ts > readTs) return i;
  }
  return null;
}

// ------------------------------------------------------------- geography

/// Distance in metres and an 8-point compass bearing from (lat1, lon1).
(double, String) distanceAndBearing(double lat1, double lon1, double lat2, double lon2) {
  double rad(double d) => d * math.pi / 180;
  const r = 6371000.0;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.sin(dLon / 2) * math.sin(dLon / 2);
  final dist = 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  final y = math.sin(dLon) * math.cos(rad(lat2));
  final x = math.cos(rad(lat1)) * math.sin(rad(lat2)) - math.sin(rad(lat1)) * math.cos(rad(lat2)) * math.cos(dLon);
  final deg = (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  const compass = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
  return (dist, compass[(deg / 45).round() % 8]);
}

/// `850 m`, `3.2 km`, `42 km`.
String formatDistance(double m) {
  if (!m.isFinite) return '';
  if (m < 1000) return '${m.round()} m';
  if (m < 10000) return '${(m / 1000).toStringAsFixed(1)} km';
  return '${(m / 1000).round()} km';
}
