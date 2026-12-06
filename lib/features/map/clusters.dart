// Grid clustering of map points: points whose projected pixels fall into
// the same [cell]-sized square at the current zoom are drawn as one circle
// with their count. Cheap enough for thousands of contacts on every camera
// move, with no plugin (flutter_map_marker_cluster lags flutter_map 8.4).
import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class Cluster<T> {
  Cluster(this.items, this.center);
  final List<T> items;
  final LatLng center;
}

List<Cluster<T>> clusterPoints<T>(
  List<T> items,
  LatLng Function(T) pos, {
  required double zoom,
  double cell = 64,
  Crs crs = const Epsg3857(),
}) {
  final z = zoom.floorToDouble();
  final cells = <math.Point<int>, List<T>>{};
  for (final it in items) {
    final p = crs.latLngToOffset(pos(it), z);
    final key = math.Point((p.dx / cell).floor(), (p.dy / cell).floor());
    (cells[key] ??= <T>[]).add(it);
  }
  return [
    for (final group in cells.values)
      Cluster(
        group,
        LatLng(
          group.map((g) => pos(g).latitude).reduce((a, b) => a + b) / group.length,
          group.map((g) => pos(g).longitude).reduce((a, b) => a + b) / group.length,
        ),
      ),
  ];
}
