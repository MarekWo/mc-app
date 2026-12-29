// Routes drawn on the map (stage 4.9): the copies of a message, a trace,
// and the nodes a discovery found. Lines and markers only; which node a hop
// was is decided in core/routes/route_resolver.dart (the web UI's rules).
//
// Look as the web UI Path Analyzer: the shown route red with numbered hops,
// the sender green, ambiguous candidates amber; the other copies in light
// colours of their own, each line drawn once. No name tags on the route
// (Marek, 2026-12-15: they overlapped on every route): the names are in the
// legend under the map, and a tap on a point opens its bubble.
import 'dart:ui' as ui;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/mesh_backend.dart';
import '../../core/routes/route_resolver.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart' show agoText, nodeIcon, nodeTypeLabel;
import 'map_page.dart' show osmTileUrl, tileUserAgent;

/// Every map pans and zooms but never turns: north stays up, as in the
/// web UI (Marek, 2026-12-10: a two-finger touch turned it with no way back).
const mapInteraction = InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate);

/// The shown route (PA_PATH_COLOR).
const routeColor = Color(0xFFDC3545);

/// The sender (paDrawEcho's origin marker).
const routeOriginColor = Color(0xFF198754);

/// Candidates of an ambiguous hop.
const routeCandidateColor = Color(0xFFD39E00);

/// Every repeater, under the routes.
const routeBaseColor = Color(0xFF6F42C1);

/// The other copies, by copy index (PA_ALT_PATH_COLORS).
const routeAltColors = [
  Color(0xFF4DABF7),
  Color(0xFF20C997),
  Color(0xFFFF922B),
  Color(0xFFE599F7),
  Color(0xFF94D82D),
];

Color routeAltColor(int copy) => routeAltColors[copy % routeAltColors.length];

LatLng latLngOf(GeoPoint p) => LatLng(p.lat, p.lon);

/// OSM tiles with the User-Agent the policy asks for (see map_page.dart).
TileProvider osmTileProvider() => NetworkTileProvider(headers: {'User-Agent': tileUserAgent()});

TileLayer osmTileLayer(TileProvider tiles) =>
    TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: 'it.wojtaszek.mcapp', tileProvider: tiles);

/// Always visible (the OSM policy: never behind a toggle).
Widget osmAttribution() => SimpleAttributionLayer.singleLink(
      alignment: Alignment.bottomLeft,
      text: '© OpenStreetMap contributors',
      onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'), mode: LaunchMode.externalApplication),
    );

/// A camera over [points] filling the map (none: null), at most at street
/// level. More room on the right ([right]): the names run to the right of the
/// points; a map without names (a route) passes less.
CameraFit? fitPoints(Iterable<GeoPoint> points, {double maxZoom = 15, double right = 140}) {
  final pts = [for (final p in points) latLngOf(p)];
  if (pts.isEmpty) return null;
  if (pts.length == 1) pts.add(pts.first);
  return CameraFit.coordinates(
    coordinates: pts,
    padding: EdgeInsets.fromLTRB(28, 36, right, 56), // the attribution bar at the bottom
    maxZoom: maxZoom,
    minZoom: 3,
  );
}

/// Opacity of the background of name tags: the map shows through (Marek,
/// 2026-12-10: solid tags hid the map).
const mapLabelAlpha = 0.55;

/// A name tag next to a point.
Widget mapLabel(BuildContext context, String text, {Color? border}) {
  final scheme = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
    decoration: BoxDecoration(
      color: scheme.surface.withValues(alpha: mapLabelAlpha),
      borderRadius: BorderRadius.circular(4),
      border: border == null ? null : Border.all(color: border),
    ),
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: scheme.onSurface)),
  );
}

/// A marker whose dot sits on the point and whose label runs to its right.
Marker labelledMarker(GeoPoint at, Widget dot, Widget? label, {double dotSize = 24, VoidCallback? onTap, Key? key}) =>
    Marker(
      key: key,
      point: latLngOf(at),
      width: dotSize + 2 * 130,
      height: dotSize,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.deferToChild,
        child: Row(children: [
          const SizedBox(width: 130),
          SizedBox(width: dotSize, height: dotSize, child: dot),
          SizedBox(
            width: 130,
            // The label may be taller than the dot (large system text).
            child: label == null
                ? null
                : OverflowBox(
                    maxHeight: double.infinity,
                    alignment: Alignment.centerLeft,
                    child: Padding(padding: const EdgeInsets.only(left: 4), child: label),
                  ),
          ),
        ]),
      ),
    );

/// Our radio: a house where a radio stands, the usual blue dot where the
/// phone is ([phone]). The ring around the dot is wider than a hop's circle:
/// it shows from under a repeater next door on a map zoomed out.
Marker ownRadioMarker(GeoPoint at, String name, {bool phone = false}) => Marker(
      key: Key(phone ? 'own-phone' : 'own-radio'),
      point: latLngOf(at),
      width: phone ? 48 : 32,
      height: phone ? 48 : 32,
      child: phone
          ? Stack(alignment: Alignment.center, children: [
              // Not in the way of a tap on what lies under it.
              IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 2),
                  ),
                ),
              ),
              Tooltip(
                message: name,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
            ])
          : Tooltip(message: name, child: const Icon(Icons.home, color: Colors.red, size: 30)),
    );

/// A point of the shown route that was tapped: a hop (its number) or the
/// sender ([hop] null), for the bubble over it.
class RouteTap {
  const RouteTap({required this.at, required this.name, this.hop, this.contact});
  final GeoPoint at;
  final String name;
  final int? hop;

  /// The node, when it is a contact of ours.
  final Contact? contact;

  @override
  bool operator ==(Object other) => other is RouteTap && other.at == at && other.hop == hop && other.name == name;
  @override
  int get hashCode => Object.hash(at, hop, name);
}

/// A dot of the shown route, with a tap target larger than the dot.
Marker _tapDot(GeoPoint at, Widget dot, {double size = 24, VoidCallback? onTap, Key? key}) => Marker(
      key: key,
      point: latLngOf(at),
      width: 40,
      height: 40,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(child: SizedBox(width: size, height: size, child: dot)),
      ),
    );

/// The bubble over a tapped point of a route: what the node is, and
/// [onDetails] (its contact page) when it is a contact of ours.
Marker routeBubble(BuildContext context, RouteTap tap, {VoidCallback? onDetails, VoidCallback? onClose}) {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final c = tap.contact;
  final lines = [
    if (c != null) nodeTypeLabel(l10n, c.type),
    if (c != null) c.publicKey.substring(0, 8).toUpperCase(),
    if (c?.lastAdvert != null) l10n.routeBubbleAdvert(agoText(l10n, c!.lastAdvert)),
  ];
  return Marker(
    key: const Key('route-bubble'),
    point: latLngOf(tap.at),
    width: 240,
    height: 150,
    // Above the point, its tail on it.
    alignment: Alignment.topCenter,
    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8),
        color: theme.colorScheme.surfaceContainerHigh,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onDetails,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    if (c != null) ...[Icon(nodeIcon(c.type), size: 16), const SizedBox(width: 4)],
                    Flexible(
                      child: Text(
                        tap.hop == null ? tap.name : '${tap.hop! + 1}. ${tap.name}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ]),
                  if (lines.isNotEmpty)
                    Text(lines.join(' · '), style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
              if (onDetails != null) const Icon(Icons.chevron_right, size: 20),
            ]),
          ),
        ),
      ),
      CustomPaint(size: const Size(14, 8), painter: _Tail(theme.colorScheme.surfaceContainerHigh)),
      const SizedBox(height: 12), // to the middle of the dot
    ]),
  );
}

class _Tail extends CustomPainter {
  const _Tail(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Tail old) => old.color != color;
}

/// The layers of [routes]: [primary] decorated (numbered hops, candidates),
/// the others in [colors] (a plain line and where it ends). [visible]: the
/// routes to draw besides [primary]. [onPoint]: a tap on a hop or the sender
/// of [primary]; [bubble] is drawn over everything. [endName]: the route
/// ends at a node, not at our radio (a sent direct message: the recipient).
List<Widget> routeLayers(
  BuildContext context, {
  required List<MeshRoute> routes,
  required int? primary,
  required Set<int> visible,
  required Color Function(int route) colors,
  required String Function(Contact c) nameOf,
  GeoPoint? own,
  String? ownName,
  bool ownIsPhone = false,
  String? originName,
  Contact? originContact,
  String? endName,
  Contact? endContact,
  bool snrLabels = false,
  List<Contact> base = const [],
  void Function(int hop, HopMatch match, Contact candidate)? onCandidate,
  void Function(RouteTap tap)? onPoint,
  Marker? bubble,
}) {
  final drawn = [
    for (var i = 0; i < routes.length; i++)
      if (i == primary || visible.contains(i)) i,
  ];
  // Lines of the routes drawn, in their own index order with [primary]
  // first, so a shared line is the primary's.
  final subset = [for (final i in drawn) routes[i]];
  final segs = routeLines(subset, primary: primary == null ? -1 : drawn.indexOf(primary));
  final lines = <Polyline>[
    for (final s in segs)
      if (drawn[s.route] != primary)
        Polyline(
          points: [latLngOf(s.from), latLngOf(s.to)],
          color: colors(drawn[s.route]),
          strokeWidth: 2,
          pattern: s.dashed ? StrokePattern.dashed(segments: const [8, 10]) : const StrokePattern.solid(),
        ),
    for (final s in segs)
      if (drawn[s.route] == primary)
        Polyline(
          points: [latLngOf(s.from), latLngOf(s.to)],
          color: routeColor.withValues(alpha: 0.9),
          strokeWidth: 2.5,
          pattern: s.dashed ? StrokePattern.dashed(segments: const [10, 12]) : const StrokePattern.solid(),
        ),
  ];
  final markers = <Marker>[];
  // The hops of another copy where its own lines turn, as small dots in its
  // colour (a line bending where nothing is drawn read as a glitch), and
  // where it ends, when it added a line of its own: often its only
  // difference is the last hop.
  final ownLines = {for (final s in segs) drawn[s.route]};
  final primaryPoints = {
    if (primary != null && primary < routes.length) for (final p in routes[primary].points) p.at,
  };
  for (final i in drawn) {
    if (i == primary || !ownLines.contains(i)) continue;
    final ends = {
      for (final s in segs)
        if (drawn[s.route] == i) ...[s.from, s.to],
    };
    final pts = routes[i].points.where((p) => p.kind == RoutePointKind.hop).toList();
    for (final p in pts) {
      if (p == pts.last || !ends.contains(p.at) || primaryPoints.contains(p.at)) continue;
      markers.add(Marker(
        point: latLngOf(p.at),
        width: 18,
        height: 18,
        child: Tooltip(
          message: nameOf(routes[i].hops[p.hop!].contact!),
          child: Center(
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: colors(i), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
            ),
          ),
        ),
      ));
    }
    if (pts.isEmpty) continue;
    markers.add(Marker(
      point: latLngOf(pts.last.at),
      width: 14,
      height: 14,
      child: Container(
        decoration: BoxDecoration(color: colors(i), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
      ),
    ));
  }
  if (primary != null && primary < routes.length) {
    final r = routes[primary];
    for (final (i, h) in r.hops.indexed) {
      if (!h.ambiguous) continue;
      for (final c in h.candidates) {
        markers.add(labelledMarker(
          GeoPoint(c.lat!, c.lon!),
          Container(
            decoration: BoxDecoration(
              color: routeCandidateColor.withValues(alpha: 0.35),
              shape: BoxShape.circle,
              border: Border.all(color: routeCandidateColor, width: 2),
            ),
            alignment: Alignment.center,
            child: Text('${i + 1}?', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
          ),
          null,
          dotSize: 22,
          onTap: onCandidate == null ? null : () => onCandidate(i, h, c),
        ));
      }
    }
    for (final p in r.points) {
      switch (p.kind) {
        case RoutePointKind.origin:
          if (originName != null) {
            markers.add(_tapDot(
              p.at,
              Container(
                decoration: BoxDecoration(
                  color: routeOriginColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              size: 16,
              key: const Key('route-origin'),
              onTap: onPoint == null ? null : () => onPoint(RouteTap(at: p.at, name: originName, contact: originContact)),
            ));
          }
        case RoutePointKind.hop:
          final h = r.hops[p.hop!];
          final hop = p.hop!;
          markers.add(_tapDot(
            p.at,
            Container(
              decoration: BoxDecoration(color: routeColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              alignment: Alignment.center,
              child: Text('${hop + 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            key: Key('route-hop-$hop'),
            onTap: onPoint == null
                ? null
                : () => onPoint(RouteTap(at: p.at, name: nameOf(h.contact!), hop: hop, contact: h.contact)),
          ));
        case RoutePointKind.own:
          if (endName != null) {
            markers.add(_tapDot(
              p.at,
              Container(
                decoration: BoxDecoration(
                  color: routeOriginColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              size: 16,
              key: const Key('route-end'),
              onTap: onPoint == null ? null : () => onPoint(RouteTap(at: p.at, name: endName, contact: endContact)),
            ));
          }
      }
    }
  }
  if (snrLabels && primary != null) {
    for (final s in segs) {
      // Across unplaced hops the SNR belongs to a hop not drawn.
      if (drawn[s.route] != primary || s.snrs.isEmpty || s.dashed) continue;
      markers.add(Marker(
        point: LatLng((s.from.lat + s.to.lat) / 2, (s.from.lon + s.to.lon) / 2),
        width: 110,
        height: 20,
        child: OverflowBox(maxHeight: double.infinity, child: mapLabel(context, '${s.snrs.map((v) => v.toStringAsFixed(1)).join(' / ')} dB')),
      ));
    }
  }
  return [
    if (base.isNotEmpty)
      CircleLayer(circles: [
        for (final c in base)
          CircleMarker(
            point: LatLng(c.lat!, c.lon!),
            radius: 4,
            color: routeBaseColor.withValues(alpha: 0.45),
            borderColor: routeBaseColor,
            borderStrokeWidth: 1,
          ),
      ]),
    PolylineLayer(polylines: lines),
    // Our radio under the hops: a repeater next door would hide under it.
    MarkerLayer(markers: [
      if (own != null) ownRadioMarker(own, ownName ?? AppLocalizations.of(context).ownRadio, phone: ownIsPhone),
      ...markers,
    ]),
    if (bubble != null) MarkerLayer(markers: [bubble]),
  ];
}

/// Every hop of a route: its node, its candidates to pick from, or why it
/// is not on the map (paBuildLegend). [snrs]: per hop (a trace).
class HopLegend extends StatelessWidget {
  const HopLegend({
    super.key,
    required this.route,
    required this.picks,
    required this.onPick,
    required this.onReset,
    this.snrs,
  });
  final MeshRoute route;
  final Map<String, String> picks;

  /// [publicKey] null: undo the pick of [token].
  final void Function(String token, String? publicKey) onPick;
  final VoidCallback onReset;
  final List<double?>? snrs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hops = route.hops;
    final anyPick = hops.any((h) => picks.containsKey(h.token));
    String names(List<Contact> list) {
      final n = [for (final c in list.take(3)) c.name];
      return list.length > 3 ? '${n.join(', ')}…' : n.join(', ');
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (!route.points.any((p) => p.kind == RoutePointKind.hop))
        Text(l10n.routeMapNothingPlaced, style: theme.textTheme.bodySmall),
      for (final (i, h) in hops.indexed)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, runSpacing: 2, children: [
            Text('${i + 1}. ${h.token}', style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600)),
            if (h.placed) ...[
              Text('— ${h.contact!.name}'),
              if (h.picked)
                InkWell(
                  onTap: () => onPick(h.token, null),
                  child: Icon(Icons.cancel_outlined, size: 18, semanticLabel: l10n.routeMapUndoPick),
                ),
            ] else if (h.ambiguous) ...[
              Text('— ${l10n.routeMapCandidates(h.candidates.length)}:', style: const TextStyle(color: routeCandidateColor)),
              for (final cand in h.candidates)
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  label: Text(cand.name.isEmpty ? cand.publicKey.substring(0, 8) : cand.name),
                  onPressed: () => onPick(h.token, cand.publicKey),
                ),
            ] else
              Text(
                '— ${h.unplaced.isEmpty ? l10n.routeMapUnknownNode : l10n.routeMapUnplaced(names(h.unplaced))}',
                style: theme.textTheme.bodyMedium?.copyWith(color: routeCandidateColor),
              ),
            if (snrs != null && i < snrs!.length && snrs![i] != null)
              Text('${snrs![i]!.toStringAsFixed(2)} dB', style: theme.textTheme.bodySmall),
          ]),
        ),
      if (anyPick)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            icon: const Icon(Icons.undo, size: 18),
            label: Text(l10n.routeMapResetPicks),
            onPressed: onReset,
          ),
        ),
    ]);
  }
}
