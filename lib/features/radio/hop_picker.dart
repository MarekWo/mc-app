// Picking trace hops among the repeaters the app knows (on the radio and in
// the server's cache): by a piece of the name or the key, or on a map.
import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../../app_providers.dart';
import '../common/ui_helpers.dart';
import '../map/clusters.dart';
import '../map/map_page.dart' show osmTileUrl, tileUserAgent;
import '../map/own_place.dart';
import '../map/route_map.dart' show mapInteraction, ownRadioMarker;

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
Future<Contact?> searchRepeater(BuildContext context, List<Contact> all, {bool radio = false}) => showModalBottomSheet<Contact>(
      context: context,
      isScrollControlled: true,
      builder: (s) => _RepeaterSearch(all: all, radio: radio),
    );

class _RepeaterSearch extends StatefulWidget {
  const _RepeaterSearch({required this.all, required this.radio});

  /// Contacts of a radio of the phone's own, not of a server.
  final bool radio;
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
                  helperText: widget.radio ? l10n.hopSearchHintRadio : l10n.hopSearchHint,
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
                            '${c.publicKey.substring(0, 8)} · ${c.onDevice ? l10n.storedOnRadio : (widget.radio ? l10n.storedOnPhone : l10n.storedInCache)} · ${agoText(l10n, c.heardAt)}',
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

/// Repeaters with a position on a map, opened around the own radio; a tap
/// on one returns it. Grouped like the contact map; names only up close.
class RepeaterMapPicker extends ConsumerStatefulWidget {
  const RepeaterMapPicker({super.key, required this.serverId, required this.all});
  final String serverId;
  final List<Contact> all;

  @override
  ConsumerState<RepeaterMapPicker> createState() => _RepeaterMapPickerState();
}

class _RepeaterMapPickerState extends ConsumerState<RepeaterMapPicker> {
  final _map = MapController();
  late final TileProvider _tiles = NetworkTileProvider(headers: {'User-Agent': tileUserAgent()});
  late final List<Contact> _reps = [for (final c in filterRepeaters(widget.all, '')) if (c.hasPosition) c];
  double _zoom = 11;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final ownAsync = ref.watch(ownPlaceProvider(widget.serverId));
    // The start view needs the own position: wait for it (cached, quick).
    if (ownAsync.isLoading && !ownAsync.hasValue) {
      return Scaffold(appBar: AppBar(title: Text(l10n.hopPickOnMap)), body: const Center(child: CircularProgressIndicator()));
    }
    final own = ownAsync.value;
    final home = own != null && own.hasPosition ? LatLng(own.lat!, own.lon!) : null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.hopPickOnMap)),
      body: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            interactionOptions: mapInteraction,
            initialCenter: home ?? const LatLng(52.0, 19.0),
            initialZoom: home == null ? 6 : 11,
            initialCameraFit: home == null ? startCameraFor(_reps, null) : null,
            minZoom: 2,
            onPositionChanged: (camera, _) {
              if (camera.zoom.floor() != _zoom.floor()) setState(() => _zoom = camera.zoom);
            },
          ),
          children: [
            TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: 'it.wojtaszek.mcapp', tileProvider: _tiles),
            MarkerLayer(markers: [
              if (own?.at case final at?) ownRadioMarker(at, own?.name ?? l10n.ownRadio, phone: own!.fromPhone),
              for (final cl in clusterPoints<Contact>(_reps, (c) => LatLng(c.lat!, c.lon!), zoom: _zoom))
                if (cl.items.length == 1 || _zoom >= 15)
                  for (final c in cl.items) _marker(c, scheme)
                else
                  Marker(
                    point: cl.center,
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _map.move(cl.center, math.min(_zoom + 2, 18)),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text('${cl.items.length}', style: const TextStyle(color: Colors.white)),
                      ),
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

  Marker _marker(Contact c, ColorScheme scheme) {
    final label = _zoom >= 12;
    return Marker(
      point: LatLng(c.lat!, c.lon!),
      width: label ? 120 : 32,
      height: label ? 48 : 32,
      child: GestureDetector(
        onTap: () => Navigator.pop(context, c),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.cell_tower, color: c.onDevice ? Colors.deepPurple : Colors.grey.shade700, size: 26),
          if (label)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              color: scheme.surface.withValues(alpha: 0.8),
              child: Text(c.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
            ),
        ]),
      ),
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

/// Contacts whose key starts with [hash], repeaters first.
List<Contact> contactsForHash(List<Contact> all, String hash) {
  final h = hash.toLowerCase();
  final out = [for (final c in all) if (c.publicKey.startsWith(h)) c];
  out.sort((a, b) {
    final ra = a.type == NodeType.repeater ? 0 : 1, rb = b.type == NodeType.repeater ? 0 : 1;
    if (ra != rb) return ra - rb;
    return (a.onDevice ? 0 : 1) - (b.onDevice ? 0 : 1);
  });
  return out;
}

/// The node a hop hash names: one name, "X or n more", or unknown.
String hopName(AppLocalizations l10n, List<Contact> contacts, String hash) {
  final m = contactsForHash(contacts, hash);
  if (m.isEmpty) return l10n.traceUnknownNode;
  if (m.length == 1) return m.first.name;
  return l10n.traceNodeOrMore(m.first.name, m.length - 1);
}

/// The hops of a path as chips (hash and name, removable) and the two ways
/// to add one: a search by name or key, and a map. Used by the trace page
/// and the contact path editor; the caller cuts the picked key to its width.
class HopPicks extends ConsumerWidget {
  const HopPicks({
    super.key,
    required this.serverId,
    required this.hops,
    required this.contacts,
    required this.onAdd,
    required this.onRemove,
    this.pickable,
    this.canAdd = true,
  });
  final String serverId;
  final List<String> hops;

  /// Known contacts, for the hop names.
  final List<Contact> contacts;

  /// What the pickers offer; [contacts] when null.
  final List<Contact>? pickable;
  final ValueChanged<Contact> onAdd;
  final ValueChanged<int> onRemove;

  /// False greys out the add buttons (path full or not readable).
  final bool canAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radio = isRadioNow(ref, serverId);
    final l10n = AppLocalizations.of(context);
    final offer = pickable ?? contacts;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final (i, h) in hops.indexed)
          InputChip(
            label: Text('$h · ${hopName(l10n, contacts, h)}'),
            onDeleted: () => onRemove(i),
          ),
      ]),
      const SizedBox(height: 4),
      Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.search),
          label: Text(l10n.hopAddSearch),
          onPressed: !canAdd
              ? null
              : () async {
                  final c = await searchRepeater(context, offer, radio: radio);
                  if (c != null) onAdd(c);
                },
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: Text(l10n.hopAddMap),
          onPressed: !canAdd
              ? null
              : () async {
                  final c = await Navigator.of(context).push<Contact>(MaterialPageRoute(
                    builder: (_) => RepeaterMapPicker(serverId: serverId, all: offer),
                  ));
                  if (c != null) onAdd(c);
                },
        ),
      ]),
    ]);
  }
}
