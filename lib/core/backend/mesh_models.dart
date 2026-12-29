// Models of contacts, rooms and the own radio (stage 4.4), part of the
// MeshBackend boundary (ADR-002): screens use these, never generated types.
import 'dart:math' as math;

import 'notify_models.dart' show RoomViewers;
import 'radio_models.dart';

/// MeshCore node type.
enum NodeType {
  chat(1),
  repeater(2),
  room(3),
  sensor(4),
  unknown(0);

  const NodeType(this.code);
  final int code;

  static NodeType of(int? code) =>
      NodeType.values.firstWhere((t) => t.code == code, orElse: () => NodeType.unknown);
}

/// Contact flag bits on the radio (firmware; mc-webui CONTACT_FLAG_FIELDS).
abstract final class ContactFlags {
  static const favourite = 0x01;
}

/// What came of [MeshBackend.takeContacts]; the rest was there as it is.
typedef TakenContacts = ({int added, int updated});

class Contact {
  const Contact({
    required this.publicKey,
    required this.name,
    required this.type,
    this.flags = 0,
    this.lastSeen,
    this.lastAdvert,
    this.firstSeen,
    this.lat,
    this.lon,
    this.path,
    this.outPathLen,
    this.hashSize,
    this.onDevice = false,
    this.pending = false,
    this.blocked = false,
    this.ignored = false,
    this.protected = false,
    this.noAutoFlood = false,
    this.muted = false,
    this.source,
    this.conversationId,
  });

  /// 64 hex, lowercase.
  final String publicKey;
  final String name;
  final NodeType type;

  /// Flags byte on the radio (favourite = bit 0).
  final int flags;

  /// Unix seconds (server clock): last heard of in any way.
  final int? lastSeen;

  /// Unix seconds: its last advert.
  final int? lastAdvert;
  final int? firstSeen;
  final double? lat;
  final double? lon;

  /// Hex path on the radio; '' = direct; null = flood, unknown or not on the radio.
  final String? path;
  final int? outPathLen;

  /// Bytes per hop of [path], 1 to 3.
  final int? hashSize;

  /// On the radio (else known to the server only: the cache).
  final bool onDevice;
  final bool pending;
  final bool blocked;
  final bool ignored;
  final bool protected;

  /// DM retries keep the path (no flood fallback).
  final bool noAutoFlood;

  /// No alerts for its messages ([Cap.contactMute]).
  final bool muted;
  final String? source;

  /// `d:<public key>`.
  final String? conversationId;

  bool get favourite => flags & ContactFlags.favourite != 0;

  /// What this contact may ask of our radio (flag bits 0x02, 0x04, 0x08).
  TelemetryPermissions get telemetryPermissions => TelemetryPermissions.ofFlags(flags);

  /// When it was last heard, on the server's clock. [lastAdvert] is the
  /// node's own clock (one node's said 2102): only a fallback.
  int? get heardAt => lastSeen ?? lastAdvert;

  /// Usable position (see [validPosition]).
  bool get hasPosition => validPosition(lat, lon);

  /// Hops of the path on the radio; 0 = direct; null = flood or unknown.
  int? get hops {
    final p = path;
    if (p == null) return null;
    if (p.isEmpty) return 0;
    final size = hashSize ?? 1;
    return p.length ~/ (2 * size);
  }

  /// Path as hop hashes, e.g. `a1,b2`; '' for direct, null for flood.
  String? get pathLabel => formatPath(path, hashSize);
}

/// The rule of the web UI's maps (static/js/geo-utils.js hasValidGps):
/// finite, within range, and neither component zero (firmware sends 0 for
/// "no fix"; a corrupted advert can carry a latitude of 1642).
bool validPosition(double? lat, double? lon) {
  if (lat == null || lon == null) return false;
  if (!lat.isFinite || !lon.isFinite) return false;
  if (lat == 0 || lon == 0) return false;
  return lat.abs() <= 90 && lon.abs() <= 180;
}

/// `a1b2` with hash size 1 -> `a1,b2`; null stays null; '' stays ''.
String? formatPath(String? path, int? hashSize) {
  if (path == null || path.isEmpty) return path;
  final w = 2 * (hashSize ?? 1);
  final hops = <String>[];
  for (var i = 0; i + w <= path.length; i += w) {
    hops.add(path.substring(i, i + w));
  }
  return hops.join(',');
}

/// A typed path (`a1,b2`, `a1 b2`, `a1b2`) as hex, checked against
/// [hashSize]. Returns null when it is not a valid path.
String? parsePath(String input, int hashSize) {
  final hex = input.toLowerCase().replaceAll(RegExp(r'[\s,:>-]'), '');
  if (!RegExp(r'^[0-9a-f]*$').hasMatch(hex)) return null;
  final w = 2 * hashSize;
  if (hex.length % w != 0) return null;
  final max = const {1: 63, 2: 32, 3: 21}[hashSize] ?? 0;
  if (hex.length ~/ w > max) return null;
  return hex;
}

/// Distance in km between two positions (haversine).
double distanceKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double d) => d * 3.141592653589793 / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final s1 = math.sin(dLat / 2), s2 = math.sin(dLon / 2);
  final a = s1 * s1 + math.cos(rad(lat1)) * math.cos(rad(lat2)) * s2 * s2;
  return 2 * r * math.asin(math.min(1.0, math.sqrt(a)));
}


/// A contact waiting for approval (manual approval on the radio).
class PendingContact {
  const PendingContact({
    required this.publicKey,
    required this.name,
    required this.type,
    this.lastAdvert,
    this.lat,
    this.lon,
  });

  final String publicKey;
  final String name;
  final NodeType type;
  final int? lastAdvert;
  final double? lat;
  final double? lon;
}

/// A saved path DM retries may use (mc-webui multi-path).
class SavedPath {
  const SavedPath({
    required this.id,
    required this.path,
    required this.hashSize,
    required this.label,
    required this.primary,
    required this.order,
  });

  final int id;
  final String path;
  final int hashSize;
  final String label;
  final bool primary;
  final int order;
}

/// How new contacts get onto the radio (device.autoadd).
class AutoAddPolicy {
  const AutoAddPolicy({
    required this.manual,
    required this.supported,
    this.types = const {},
    this.overwriteOldest,
    this.hopLimit,
    this.autoIgnore = false,
  });

  /// New contacts wait for approval.
  final bool manual;

  /// The firmware has the auto-add config (types, overwrite, hops).
  final bool supported;

  /// chat, repeater, room, sensor -> auto-added.
  final Map<String, bool> types;
  final bool? overwriteOldest;

  /// null: no limit; 0: direct only; k: up to k hops.
  final int? hopLimit;

  /// With manual approval: adverts of unknown nodes are marked ignored.
  final bool autoIgnore;
}

/// The link to a contact: a QR / meshcore:// URI and the share card text.
class ContactLink {
  const ContactLink({required this.uri, this.card});
  final String uri;
  final String? card;
}

/// A contact read from a meshcore:// link or a QR code, before it is added.
class ContactInvite {
  const ContactInvite({this.uri, this.publicKey, this.name, this.type = NodeType.chat});

  /// The original link (sent to the server as it is, so a signed advert
  /// keeps its signature).
  final String? uri;
  final String? publicKey;
  final String? name;
  final NodeType type;

  /// `meshcore://contact/add?name=..&public_key=..&type=..` or a bare 64-hex
  /// key. Null when [text] is none of these. A signed advert
  /// (`meshcore://<hex>`) is kept as a URI only (the server checks it).
  static ContactInvite? parse(String text) {
    final s = text.trim();
    if (RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(s)) {
      return ContactInvite(publicKey: s.toLowerCase());
    }
    final Uri u;
    try {
      u = Uri.parse(s);
    } on FormatException {
      return null;
    }
    if (u.scheme.toLowerCase() != 'meshcore') return null;
    if (u.host.toLowerCase() == 'contact' && u.path == '/add') {
      // A repeated parameter could show one contact here and add another
      // (the server takes the first value, Dart the last): refuse it.
      if (u.queryParametersAll.values.any((v) => v.length > 1)) return null;
      final key = (u.queryParameters['public_key'] ?? '').toLowerCase();
      if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) return null;
      final type = NodeType.of(int.tryParse(u.queryParameters['type'] ?? '1'));
      return ContactInvite(
        uri: s,
        publicKey: key,
        name: u.queryParameters['name'],
        type: type == NodeType.unknown ? NodeType.chat : type,
      );
    }
    // Signed advert: meshcore://<hex>
    final rest = s.substring(s.indexOf('://') + 3);
    if (RegExp(r'^[0-9a-fA-F]{100,}$').hasMatch(rest)) return ContactInvite(uri: s);
    return null;
  }

  /// `meshcore://contact/add?...` for [name] / [publicKey] / [type], as the
  /// server builds it (MeshCore docs/qr_codes.md).
  static String linkFor(String publicKey, String name, NodeType type) {
    final t = type == NodeType.unknown ? 1 : type.code;
    return 'meshcore://contact/add?name=${Uri.encodeQueryComponent(name).replaceAll('+', '%20')}'
        '&public_key=${publicKey.toLowerCase()}&type=$t';
  }
}

/// A room server and the radio's session with it.
class RoomInfo {
  const RoomInfo({
    required this.publicKey,
    required this.name,
    required this.conversationId,
    required this.canPost,
    this.loggedIn = false,
    this.role,
    this.stale = false,
    this.hasPassword = false,
    this.autoLogin = false,
    this.lastLoginAt,
    this.lastHeard,
    this.muted = false,
    this.viewers,
  });

  final String publicKey;
  final String name;
  final String conversationId;

  /// The caller may post now.
  final bool canPost;
  final bool loggedIn;

  /// admin, read_write, read_only, guest.
  final String? role;

  /// The radio reconnected since the login: log in again.
  final bool stale;

  /// A password is saved on the server.
  final bool hasPassword;
  final bool autoLogin;
  final int? lastLoginAt;
  final int? lastHeard;

  /// Owners only: posts do not notify.
  final bool muted;

  /// Owners only: what viewers may do; null when not told.
  final RoomViewers? viewers;
}

/// The radio of the server, as far as the app needs it.
class OwnRadio {
  const OwnRadio({this.publicKey, this.name, this.lat, this.lon});
  final String? publicKey;
  final String? name;
  final double? lat;
  final double? lon;
  bool get hasPosition => validPosition(lat, lon);
}

/// Who this device is on the server.
enum DeviceRole { owner, viewer, unknown }

/// A sender name blocked as such (GET /blocklist).
class BlockedName {
  const BlockedName({required this.name, this.since});
  final String name;

  /// Unix seconds it was blocked; null: not known.
  final int? since;
}

/// A contact blocked by its key.
class BlockedContact {
  const BlockedContact({required this.name, required this.publicKey});
  final String name;
  final String publicKey;
}

/// Who is blocked on the server: names and contacts.
class BlockedList {
  const BlockedList({this.names = const [], this.contacts = const []});
  final List<BlockedName> names;
  final List<BlockedContact> contacts;

  bool get isEmpty => names.isEmpty && contacts.isEmpty;
}

/// A write the server refused or that did not finish. [maybeDone]: the
/// radio may have carried it out (timeout after it was given the command).
/// What the server's web UI offers this app (API revision 8).
class WebUiSupport {
  const WebUiSupport({this.signOn = false, this.embed = false});

  /// `auth.web_session`: the web view can be signed in from the device token.
  final bool signOn;

  /// `web.embed`: deep links and the app look (`embed=app`, theme, language).
  final bool embed;

  /// Both: the hybrid screens are offered; otherwise today's plain web UI.
  bool get hybrid => signOn && embed;

  static const none = WebUiSupport();
}

/// A one-time code for the web view's sign-on. Valid about a minute; never
/// log or show it.
class WebSignOnCode {
  const WebSignOnCode({required this.code, required this.signinPath});
  final String code;

  /// Always `/auth/app-signin` today.
  final String signinPath;

  @override
  String toString() => 'WebSignOnCode(<redacted>)';
}

class ActionFailed implements Exception {
  const ActionFailed(this.code, {this.maybeDone = false, this.message, this.channel, this.field, this.reason});

  /// This connection can never do it (see `Capabilities`): trying again is
  /// of no use.
  const ActionFailed.notSupported() : this('not_supported');

  /// The radio is not connected now: nothing was done, it may work later.
  const ActionFailed.notConnected() : this('not_connected');

  /// The radio the app talks to directly is not linked now.
  const ActionFailed.radioOffline({bool maybeDone = false}) : this('radio_offline', maybeDone: maybeDone);

  bool get isNotSupported => code == 'not_supported';

  /// The server or the radio could not be reached.
  bool get isNotReachable => const {
        'not_connected',
        'radio_offline',
        'unreachable',
        'network',
        'timeout',
      }.contains(code);

  final String code;
  final bool maybeDone;

  /// Revision 10 validation errors: the request field and why it was refused
  /// (`required`, `invalid`, `out_of_range`, `taken`, ...). Null otherwise.
  final String? field;
  final String? reason;

  /// The server's own words (`error.message`), for a 400 that explains
  /// what was wrong; null when it gave none.
  final String? message;

  /// 409 channel_exists: the id of the channel that is there already.
  final String? channel;

  @override
  String toString() => 'ActionFailed($code${maybeDone ? ', maybe done' : ''})';
}

/// A node that answered a zero-hop discovery (`mesh.discover`, the
/// firmware's DISCOVER_RESPONSE). Carries no name, position or owner: those
/// come from the contact with that key, if one is known.
class DiscoveredNode {
  const DiscoveredNode({required this.key, required this.type, this.snr, this.snrThere, this.rssi});

  /// Lower-case hex: the whole key (64), or its first 8 bytes (16) when the
  /// node sent only those.
  final String key;
  final NodeType type;

  /// How our radio heard its answer (dB).
  final double? snr;

  /// How it heard our request (dB).
  final double? snrThere;
  final int? rssi;

  bool get fullKey => key.length == 64;

  /// The `{nodes: [...]}` result; unreadable entries are skipped.
  static List<DiscoveredNode> listOf(Object? res) {
    final raw = res is Map ? res['nodes'] : null;
    if (raw is! List) return const [];
    double? d(Object? v) => v is num ? v.toDouble() : null;
    return [
      for (final n in raw)
        if (n is Map && n['pubkey'] is String && RegExp(r'^[0-9a-fA-F]+$').hasMatch(n['pubkey'] as String))
          DiscoveredNode(
            key: (n['pubkey'] as String).toLowerCase(),
            type: NodeType.of((n['node_type'] as num?)?.toInt()),
            snr: d(n['SNR']),
            snrThere: d(n['SNR_in']),
            rssi: (n['RSSI'] as num?)?.toInt(),
          ),
    ];
  }
}

/// The contact [node] is: the one with its key, or, for a key prefix, the
/// only contact starting with it. Null: not known (or the prefix matches
/// several).
Contact? contactOfDiscovered(List<Contact> contacts, DiscoveredNode node) {
  Contact? found;
  for (final c in contacts) {
    if (node.fullKey ? c.publicKey == node.key : c.publicKey.startsWith(node.key)) {
      if (node.fullKey) return c;
      if (found != null) return null;
      found = c;
    }
  }
  return found;
}
