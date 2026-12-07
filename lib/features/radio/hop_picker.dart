// Picking trace hops among the repeaters the app knows (on the radio and in
// the server's cache): by a piece of the name or the key, or on a map.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../map/map_page.dart' show osmTileUrl, tileUserAgent;

/// Repeaters whose name contains [query] (any case) or whose key contains
/// it (hex); on the radio first, then the most recently heard.
List<Contact> filterRepeaters(List<Contact> all, String query) {
  final q = query.trim().toLowerCase();
  final hex = q.replaceAll(RegExp(r'[\s:]'), '');
  final out = [
    for (final c in all)
      if (c.type == NodeType.repeater &&
          (q.isEmpty ||
              c.name.toLowerCase().contains(q) ||
              (RegExp(r'^[0-9a-f]+$').hasMatch(hex) && c.publicKey.contains(hex))))
        c,
  ];
  out.sort((a, b) {
    if (a.onDevice != b.onDevice) return a.onDevice ? -1 : 1;
    return (b.heardAt ?? 0).compareTo(a.heardAt ?? 0);
  });
  return out;
}

/// Hex characters per hop: those of the hops already there, else the
/// radio's path hash size (3 bytes is cut to 2: a trace takes 1, 2, 4, 8).
int traceHopWidth(List<String> hops, int? radioHashSize) {
  if (hops.isNotEmpty && const {2, 4, 8, 16}.contains(hops.first.length)) return hops.first.length;
  return 2 * (radioHashSize == 3 ? 2 : (radioHashSize ?? 1));
}

/// A search sheet over the known repeaters; the chosen one or null.
Future<Contact?> searchRepeater(BuildContext context, List<Contact> all) => showModalBottomSheet<Contact>(
      context: context,
      isScrollControlled: true,
      builder: (s) => _RepeaterSearch(all: all),
    );

class _RepeaterSearch extends StatefulWidget {
  const _RepeaterSearch({required this.all});
  final List<Contact> all;

  @override
  State<_RepeaterSearch> createState() => _RepeaterSearchState();
}

class _RepeaterSearchState extends State<_RepeaterSearch> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = filterRepeaters(widget.all, _q);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                autofocus: true,
                autocorrect: false,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: l10n.hopSearch,
                  helperText: l10n.hopSearchHint,
                ),
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(child: Text(l10n.hopNoMatch))
                  : ListView.builder(
                      itemCount: list.length > 100 ? 100 : list.length,
                      itemBuilder: (_, i) {
                        final c = list[i];
                        return ListTile(
                          leading: Icon(Icons.cell_tower, color: c.onDevice ? Theme.of(context).colorScheme.primary : null),
                          title: Text(c.name.isEmpty ? c.publicKey.substring(0, 12) : c.name),
                          subtitle: Text(
                            '${c.publicKey.substring(0, 8)} · ${c.onDevice ? l10n.storedOnRadio : l10n.storedInCache} · ${agoText(l10n, c.heardAt)}',
                          ),
                          onTap: () => Navigator.pop(context, c),
                        );
                      },
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Repeaters with a position on a map; a tap on one returns it.
class RepeaterMapPicker extends StatefulWidget {
  const RepeaterMapPicker({super.key, required this.all, this.own});
  final List<Contact> all;
  final OwnRadio? own;

  @override
  State<RepeaterMapPicker> createState() => _RepeaterMapPickerState();
}

class _RepeaterMapPickerState extends State<RepeaterMapPicker> {
  final _map = MapController();
  late final TileProvider _tiles = NetworkTileProvider(headers: {'User-Agent': tileUserAgent()});

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final reps = [for (final c in filterRepeaters(widget.all, '')) if (c.hasPosition) c];
    final own = widget.own;
    final start = startCameraFor(reps, own);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.hopPickOnMap)),
      body: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: own != null && own.hasPosition ? LatLng(own.lat!, own.lon!) : const LatLng(52.0, 19.0),
            initialZoom: 10,
            initialCameraFit: start,
            minZoom: 2,
          ),
          children: [
            TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: 'it.wojtaszek.mcapp', tileProvider: _tiles),
            MarkerLayer(markers: [
              if (own != null && own.hasPosition)
                Marker(
                  point: LatLng(own.lat!, own.lon!),
                  width: 28,
                  height: 28,
                  child: Icon(Icons.home, color: scheme.error),
                ),
              for (final c in reps)
                Marker(
                  point: LatLng(c.lat!, c.lon!),
                  width: 120,
                  height: 48,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, c),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.cell_tower, color: c.onDevice ? Colors.deepPurple : Colors.grey.shade700, size: 26),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        color: scheme.surface.withValues(alpha: 0.8),
                        child: Text(c.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                      ),
                    ]),
                  ),
                ),
            ]),
            SimpleAttributionLayer.singleLink(
              alignment: Alignment.bottomLeft,
              text: '© OpenStreetMap contributors',
              onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'),
                  mode: LaunchMode.externalApplication),
            ),
          ],
        ),
        Positioned(
          top: 8,
          left: 8,
          right: 8,
          child: Card(
            child: Padding(padding: const EdgeInsets.all(8), child: Text(l10n.hopPickOnMapHint)),
          ),
        ),
      ]),
    );
  }
}

/// Around the own radio and the repeaters within 100 km of it, else all.
CameraFit? startCameraFor(List<Contact> reps, OwnRadio? own) {
  var pts = [for (final c in reps) LatLng(c.lat!, c.lon!)];
  if (own != null && own.hasPosition) {
    final near = [
      for (final p in pts)
        if (distanceKm(own.lat!, own.lon!, p.latitude, p.longitude) <= 100) p,
    ];
    pts = [LatLng(own.lat!, own.lon!), ...near];
  }
  if (pts.isEmpty) return null;
  if (pts.length == 1) pts = [pts.first, pts.first];
  return CameraFit.coordinates(coordinates: pts, padding: const EdgeInsets.all(48), maxZoom: 13);
}
