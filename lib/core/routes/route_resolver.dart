// Routes on the map: which node each hop of a heard copy (or of a trace)
// was, and the lines to draw. Pure functions over hop hashes, contacts and
// the own radio, so the server client and a radio attached to the phone
// (direct mode) feed it the same way.
//
// The hop rules are the web UI Path Analyzer's (static/js/path-analyzer.js,
// paMatchContacts / paResolveHop / paDrawEcho), not new ones:
// - a hop hash matches every contact whose public key starts with it, of
//   any type (1-byte hashes often match several);
// - only matches with a usable position (geo-utils.js hasValidGps) count;
// - the user's pick for a hash wins while it is among those;
// - exactly one positioned match places the hop; several are candidates
//   (none placed, shown apart); none: position unknown;
// - an unplaced hop is left out of the line, and the line across it is
//   dashed;
// - the sender of a channel message is the first contact of that name with
//   a position (channel messages carry no sender key).
// Differs from the web UI on purpose (stage 4.9 brief): the line ends at our
// own radio, which heard the copy, and an own message starts there too.
import '../backend/mesh_models.dart';

/// A position on the map.
class GeoPoint {
  const GeoPoint(this.lat, this.lon);
  final double lat;
  final double lon;

  @override
  bool operator ==(Object other) => other is GeoPoint && other.lat == lat && other.lon == lon;

  @override
  int get hashCode => Object.hash(lat, lon);

  @override
  String toString() => '($lat, $lon)';
}

/// What became of one hop hash.
class HopMatch {
  const HopMatch({
    required this.token,
    this.contact,
    this.candidates = const [],
    this.unplaced = const [],
    this.picked = false,
  });

  /// Upper-case hex, as the route shows it.
  final String token;

  /// The node it was: set when exactly one match has a position, or the
  /// user picked one of them.
  final Contact? contact;

  /// Matches with a position (more than one: the hop is ambiguous).
  final List<Contact> candidates;

  /// Matches without a usable position.
  final List<Contact> unplaced;

  /// [contact] is the user's pick, not the only match.
  final bool picked;

  bool get placed => contact != null;
  bool get ambiguous => contact == null && candidates.length > 1;

  /// No positioned match at all.
  bool get unknownPosition => contact == null && candidates.length <= 1;
}

/// Hop hashes to contacts, with the matches of each hash kept (a route of
/// 200 copies has few distinct hashes; the contacts can be thousands).
class HopResolver {
  HopResolver(List<Contact> contacts)
      : _contacts = contacts,
        _keys = [for (final c in contacts) c.publicKey.toLowerCase()];
  final List<Contact> _contacts;
  final List<String> _keys;
  final Map<String, List<Contact>> _matches = {};

  /// Every contact whose key starts with [token] (case ignored).
  List<Contact> matches(String token) {
    final t = token.toLowerCase();
    return _matches[t] ??= [
      for (var i = 0; i < _contacts.length; i++)
        if (t.isNotEmpty && _keys[i].startsWith(t)) _contacts[i],
    ];
  }

  /// [picks]: hash (upper case) -> public key the user chose.
  HopMatch resolve(String token, {Map<String, String> picks = const {}}) {
    final up = token.toUpperCase();
    final all = matches(token);
    final geo = [for (final c in all) if (c.hasPosition) c];
    final unplaced = [for (final c in all) if (!c.hasPosition) c];
    final pick = picks[up];
    if (pick != null) {
      for (final c in geo) {
        if (c.publicKey == pick) return HopMatch(token: up, contact: c, candidates: geo, unplaced: unplaced, picked: true);
      }
    }
    if (geo.length == 1) return HopMatch(token: up, contact: geo.single, candidates: geo, unplaced: unplaced);
    return HopMatch(token: up, candidates: geo, unplaced: unplaced);
  }

  /// The sender of a channel message: the first contact named [name] with
  /// a position (paDrawEcho's origin).
  Contact? senderByName(String? name) {
    if (name == null || name.isEmpty) return null;
    for (final c in _contacts) {
      if (c.name == name && c.hasPosition) return c;
    }
    return null;
  }
}

enum RoutePointKind { origin, hop, own }

/// A placed point of a route, in order.
class RoutePoint {
  const RoutePoint({required this.at, required this.kind, this.hop, this.gapBefore = false, this.snr});
  final GeoPoint at;
  final RoutePointKind kind;

  /// Index of the hop in the route (0-based) for [RoutePointKind.hop].
  final int? hop;

  /// Hops between the previous point and this one could not be placed, or one
  /// of the two is not sure: a dashed line.
  final bool gapBefore;

  /// How this point heard the packet, when known (a trace: every hop; a
  /// heard copy: only our own radio, the copy's SNR).
  final double? snr;
}

/// One route: its hops and the points that can be drawn.
class MeshRoute {
  const MeshRoute({required this.hops, required this.points});
  final List<HopMatch> hops;
  final List<RoutePoint> points;

  /// Something to draw (at least one line).
  bool get drawable => points.length > 1;
}

/// The route of [tokens] from [origin] (when known) to [end] (our radio,
/// when its position is known). [snrs]: per hop, how it heard the packet
/// (trace); [endSnr]: how [end] heard it. [doubtOrigin], [doubtEnd]: that
/// place is not sure, so the line from or to it is dashed.
MeshRoute buildRoute(
  HopResolver resolver,
  List<String> tokens, {
  GeoPoint? origin,
  GeoPoint? end,
  Map<String, String> picks = const {},
  List<double?>? snrs,
  double? endSnr,
  bool doubtOrigin = false,
  bool doubtEnd = false,
}) {
  final hops = [for (final t in tokens) resolver.resolve(t, picks: picks)];
  final points = <RoutePoint>[];
  if (origin != null) points.add(RoutePoint(at: origin, kind: RoutePointKind.origin));
  var gap = false;
  for (var i = 0; i < hops.length; i++) {
    final c = hops[i].contact;
    if (c == null) {
      gap = true;
      continue;
    }
    points.add(RoutePoint(
      at: GeoPoint(c.lat!, c.lon!),
      kind: RoutePointKind.hop,
      hop: i,
      gapBefore: gap && points.isNotEmpty || doubtOrigin && points.length == 1 && origin != null,
      snr: snrs != null && i < snrs.length ? snrs[i] : null,
    ));
    gap = false;
  }
  if (end != null) {
    points.add(RoutePoint(
        at: end,
        kind: RoutePointKind.own,
        gapBefore: points.isNotEmpty && (gap || doubtEnd || doubtOrigin && points.length == 1 && origin != null),
        snr: endSnr));
  }
  return MeshRoute(hops: hops, points: points);
}

/// A line between two points of one or more routes.
class RouteSegment {
  RouteSegment({required this.from, required this.to, required this.route, required this.dashed, List<double>? snrs})
      : snrs = snrs ?? [];
  final GeoPoint from;
  final GeoPoint to;

  /// Index of the route that drew it first.
  final int route;
  final bool dashed;

  /// SNR at the far end of every pass over this line (a trace goes out and
  /// back the same way).
  final List<double> snrs;
}

/// The lines of [routes], each drawn once: the route at [primary] first
/// (it claims shared lines), then the others in order, adding only what
/// differs (paDrawPaths: an alternative shows where it diverges instead of
/// hiding under the primary route). A line passed again within one route
/// keeps the SNR of each pass.
List<RouteSegment> routeLines(List<MeshRoute> routes, {int primary = 0}) {
  final order = [
    if (primary >= 0 && primary < routes.length) primary,
    for (var i = 0; i < routes.length; i++)
      if (i != primary) i,
  ];
  final seen = <String, RouteSegment>{};
  final out = <RouteSegment>[];
  for (final r in order) {
    final pts = routes[r].points;
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1].at, b = pts[i].at;
      if (a == b) continue;
      final key = ([a.toString(), b.toString()]..sort()).join('|');
      final had = seen[key];
      final snr = pts[i].snr;
      if (had != null) {
        if (had.route == r && snr != null) had.snrs.add(snr);
        continue;
      }
      final s = RouteSegment(from: a, to: b, route: r, dashed: pts[i].gapBefore, snrs: [?snr]);
      seen[key] = s;
      out.add(s);
    }
  }
  return out;
}

/// The copy to show first: the decoded one ([decoded]) when it came through
/// repeaters (Marek, 2026-12-10: the main route), else the one with the
/// fewest hops (ties: the first heard; paShortestEchoIdx, the web UI's
/// choice). [hops] per copy, null for a damaged one. Null: no copy came
/// through a repeater.
int? defaultCopy(List<int?> hops, {int? decoded}) {
  if (decoded != null && decoded >= 0 && decoded < hops.length && (hops[decoded] ?? 0) > 0) return decoded;
  int? best;
  for (var i = 0; i < hops.length; i++) {
    final h = hops[i];
    if (h == null || h == 0) continue;
    if (best == null || h < hops[best]!) best = i;
  }
  return best;
}

/// The hops of a trace result, in order, with what each heard; the step
/// without a hash is our radio hearing the way back.
({List<String> tokens, List<double?> snrs, double? endSnr}) traceTokens(List<({String? hash, double? snr})> steps) {
  final tokens = <String>[];
  final snrs = <double?>[];
  double? end;
  for (final s in steps) {
    if (s.hash == null) {
      end = s.snr;
    } else {
      tokens.add(s.hash!);
      snrs.add(s.snr);
    }
  }
  return (tokens: tokens, snrs: snrs, endSnr: end);
}
