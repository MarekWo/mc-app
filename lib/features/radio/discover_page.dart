// Discover nearby nodes (stage 4.9): the radio asks on air (zero hop,
// mesh.discover) and lists who answered, with the SNR both ways; the nodes
// with a known position on the map. Owner only (the server's rule: every
// operation transmits).
import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/routes/route_resolver.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/contact_details_page.dart';
import '../map/route_map.dart';
import 'op_runner.dart';
import 'probe_pages.dart' show snrColor, snrText;

/// A node that answered, with its contact (name, position) when known.
typedef FoundNode = ({DiscoveredNode node, Contact? contact});

/// [nodes] with their contacts, strongest answer first.
List<FoundNode> foundNodes(List<DiscoveredNode> nodes, List<Contact> contacts) {
  final out = [for (final n in nodes) (node: n, contact: contactOfDiscovered(contacts, n))];
  out.sort((a, b) => (b.node.snr ?? -999).compareTo(a.node.snr ?? -999));
  return out;
}

class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> {
  NodeType? _type;

  @override
  void initState() {
    super.initState();
    // Names and positions come from the contacts.
    unawaited(() async {
      try {
        await (await ref.read(backendProvider(widget.serverId).future)).refreshContacts();
      } catch (_) {}
    }());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final contacts = ref.watch(contactsProvider(widget.serverId)).value ?? const <Contact>[];
    // No other type answers (firmware 1.19: companions and rooms ignore it).
    final types = <(NodeType?, String)>[
      (null, l10n.discoverTypeAll),
      (NodeType.repeater, l10n.typeRepeater),
      (NodeType.sensor, l10n.typeSensor),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        Text(l10n.discoverHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final (t, label) in types)
            ChoiceChip(label: Text(label), selected: _type == t, onSelected: (_) => setState(() => _type = t)),
        ]),
        const SizedBox(height: 8),
        OpRunner<List<DiscoveredNode>>(
          actionLabel: l10n.discoverStart,
          icon: Icons.radar,
          start: () async {
            final b = await ref.read(backendProvider(widget.serverId).future);
            return b.discoverNodes(type: _type);
          },
          resultBuilder: (context, nodes) => _results(context, l10n, foundNodes(nodes, contacts)),
        ),
      ]),
    );
  }

  Widget _results(BuildContext context, AppLocalizations l10n, List<FoundNode> found) {
    final theme = Theme.of(context);
    if (found.isEmpty) return Text(l10n.discoverNone);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.discoverFound(found.length), style: theme.textTheme.titleSmall),
      for (final f in found)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(nodeIcon(f.contact?.type ?? f.node.type)),
          title: Text(f.contact?.name ?? l10n.discoverNotContact),
          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: '${nodeTypeLabel(l10n, f.node.type)} · '),
              TextSpan(
                text: l10n.discoverSnr(snrText(f.node.snrThere), snrText(f.node.snr)),
                style: TextStyle(color: snrColor(theme, f.node.snr)),
              ),
              if (f.node.rssi != null) TextSpan(text: ' · ${l10n.discoverRssi(f.node.rssi!)}'),
            ])),
            Text(
              f.node.fullKey ? f.node.key.substring(0, 16) : '${f.node.key} · ${l10n.discoverKeyPrefix}',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ]),
          trailing: f.contact == null ? null : const Icon(Icons.chevron_right),
          onTap: f.contact == null
              ? null
              : () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => ContactDetailsPage(serverId: widget.serverId, publicKey: f.contact!.publicKey),
                  )),
        ),
      OutlinedButton.icon(
        icon: const Icon(Icons.map_outlined),
        label: Text(l10n.routeMapShow),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => DiscoverMapPage(serverId: widget.serverId, found: found),
        )),
      ),
    ]);
  }
}

/// The nodes that answered, on the map: a line from our radio to each one
/// with a known position (they heard us directly).
class DiscoverMapPage extends ConsumerStatefulWidget {
  const DiscoverMapPage({super.key, required this.serverId, required this.found});
  final String serverId;
  final List<FoundNode> found;

  @override
  ConsumerState<DiscoverMapPage> createState() => _DiscoverMapPageState();
}

class _DiscoverMapPageState extends ConsumerState<DiscoverMapPage> {
  final _map = MapController();
  late final TileProvider _tiles = osmTileProvider();
  CameraFit? _start;
  bool _started = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ownState = ref.watch(ownRadioProvider(widget.serverId));
    if (ownState.isLoading) {
      return Scaffold(appBar: AppBar(title: Text(l10n.discoverTitle)), body: const Center(child: CircularProgressIndicator()));
    }
    final ownRadio = ownState.value;
    final own = ownRadio != null && ownRadio.hasPosition ? GeoPoint(ownRadio.lat!, ownRadio.lon!) : null;
    final placed = [
      for (final f in widget.found)
        if (f.contact != null && f.contact!.hasPosition) f,
    ];
    if (!_started) {
      _started = true;
      _start = fitPoints([?own, for (final f in placed) GeoPoint(f.contact!.lat!, f.contact!.lon!)]);
    }
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      body: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            interactionOptions: mapInteraction,
            initialCenter: const LatLng(52.0, 19.0),
            initialZoom: 6,
            initialCameraFit: _start,
            minZoom: 2,
          ),
          children: [
            osmTileLayer(_tiles),
            if (own != null)
              PolylineLayer(polylines: [
                for (final f in placed)
                  Polyline(
                    points: [latLngOf(own), LatLng(f.contact!.lat!, f.contact!.lon!)],
                    color: (snrColor(theme, f.node.snr) ?? routeColor).withValues(alpha: 0.8),
                    strokeWidth: 3,
                  ),
              ]),
            MarkerLayer(markers: [
              for (final f in placed)
                labelledMarker(
                  GeoPoint(f.contact!.lat!, f.contact!.lon!),
                  Icon(nodeIcon(f.contact!.type), color: Colors.deepPurple, size: 24),
                  mapLabel(context, '${f.contact!.name} · ${snrText(f.node.snr)}'),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => ContactDetailsPage(serverId: widget.serverId, publicKey: f.contact!.publicKey),
                  )),
                ),
              if (own != null) ownRadioMarker(own, ownRadio?.name ?? l10n.ownRadio),
            ]),
            osmAttribution(),
          ],
        ),
        Positioned(
          top: 8,
          left: 8,
          right: 8,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(placed.isEmpty ? l10n.discoverMapNone : l10n.discoverOnMap(placed.length, widget.found.length)),
            ),
          ),
        ),
      ]),
    );
  }
}
