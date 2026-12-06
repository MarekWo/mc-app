// Map of contacts (flutter_map, OpenStreetMap tiles).
//
// OSM tile usage policy (operations.osmfoundation.org/policies/tiles, read
// 2026-12-06): a distinct, stable User-Agent naming the app; visible
// attribution; tiles cached (flutter_map's built-in cache honours the HTTP
// cache headers); no prefetch or offline areas. Viewing only what is on
// screen, as here, is within it. The tile URL is one constant so a release
// can switch to another provider.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_providers.dart';
import '../../core/app_info.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/contact_details_page.dart';
import 'clusters.dart';
import 'phone_location.dart';

const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// The User-Agent the OSM policy asks for: app name, version, contact URL.
String tileUserAgent() => 'mc-app/$appVersion (+https://github.com/MarekWo/mc-app)';

/// Contacts that can be drawn: a valid position (web UI rule) and the filter.
List<Contact> mappable(List<Contact> all, {NodeType? type, bool favouritesOnly = false, bool radioOnly = false, String query = ''}) {
  final q = query.trim().toLowerCase();
  return [
    for (final c in all)
      if (c.hasPosition &&
          !c.pending &&
          (type == null || c.type == type) &&
          (!favouritesOnly || c.favourite) &&
          (!radioOnly || c.onDevice) &&
          (q.isEmpty || c.name.toLowerCase().contains(q)))
        c,
  ];
}

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key, required this.serverId, this.focus});
  final String serverId;

  /// Public key of a contact to centre on.
  final String? focus;

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final _map = MapController();
  final _search = TextEditingController();
  NodeType? _type;
  bool _fav = false;
  bool _radioOnly = false;
  bool _fitted = false;
  bool _ready = false;
  double _zoom = 6;
  LatLng? _phone;
  bool _locating = false;
  late final TileProvider _tiles = NetworkTileProvider(headers: {'User-Agent': tileUserAgent()});

  @override
  void initState() {
    super.initState();
    unawaited(() async {
      final b = await ref.read(backendProvider(widget.serverId).future);
      try {
        await b.refreshContacts();
      } catch (_) {
        // offline: the stored contacts are shown
      }
    }());
  }

  @override
  void dispose() {
    _map.dispose();
    _search.dispose();
    super.dispose();
  }

  void _fit(List<Contact> list, OwnRadio? own) {
    if (_fitted || !_ready) return;
    final focus = widget.focus;
    if (focus != null) {
      for (final c in list) {
        if (c.publicKey == focus) {
          _map.move(LatLng(c.lat!, c.lon!), 14);
          _fitted = true;
          return;
        }
      }
    }
    final pts = [
      for (final c in list) LatLng(c.lat!, c.lon!),
      if (own != null && own.hasPosition) LatLng(own.lat!, own.lon!),
    ];
    if (pts.isEmpty) return;
    _fitted = true;
    if (pts.length == 1) {
      _map.move(pts.first, 12);
    } else {
      _map.fitCamera(CameraFit.coordinates(coordinates: pts, padding: const EdgeInsets.all(48), maxZoom: 14));
    }
  }

  Future<void> _locate() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    final r = await PhoneLocation.current();
    if (!mounted) return;
    setState(() => _locating = false);
    switch (r) {
      case LocationFix(:final lat, :final lon):
        setState(() => _phone = LatLng(lat, lon));
        _map.move(LatLng(lat, lon), 13);
      case LocationDenied():
        messenger.showSnackBar(SnackBar(content: Text(l10n.locationDenied)));
      case LocationUnavailable():
        messenger.showSnackBar(SnackBar(content: Text(l10n.locationUnavailable)));
    }
  }

  void _searchGo(List<Contact> list) {
    if (list.isEmpty) return;
    final c = list.first;
    _map.move(LatLng(c.lat!, c.lon!), 14);
  }

  void _showContact(Contact c) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (s) => SafeArea(
        child: ListTile(
          leading: Icon(nodeIcon(c.type)),
          title: Text(c.name),
          subtitle: Text('${nodeTypeLabel(l10n, c.type)} · ${agoText(l10n, c.heardAt)}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.pop(s);
            Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ContactDetailsPage(serverId: widget.serverId, publicKey: c.publicKey),
            ));
          },
        ),
      ),
    );
  }

  Marker _marker(Contact c, ColorScheme scheme) {
    final color = switch (c.type) {
      NodeType.repeater => Colors.deepPurple,
      NodeType.room => Colors.teal,
      NodeType.sensor => Colors.orange,
      _ => scheme.primary,
    };
    return Marker(
      key: ValueKey(c.publicKey),
      point: LatLng(c.lat!, c.lon!),
      width: 120,
      height: 56,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: () => _showContact(c),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              c.favourite ? '★ ${c.name}' : c.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: scheme.onSurface),
            ),
          ),
          Icon(nodeIcon(c.type), color: color, size: 26),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final all = ref.watch(contactsProvider(widget.serverId)).value ?? const <Contact>[];
    final own = ref.watch(ownRadioProvider(widget.serverId)).value;
    final list = mappable(all, type: _type, favouritesOnly: _fav, radioOnly: _radioOnly, query: _search.text);
    if (!_fitted) WidgetsBinding.instance.addPostFrameCallback((_) => _fit(list, own));
    Widget chip(String label, bool on, VoidCallback tap, {IconData? icon}) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: FilterChip(
            label: Text(label),
            avatar: icon == null ? null : Icon(icon, size: 18),
            selected: on,
            showCheckmark: false,
            onSelected: (_) => setState(tap),
          ),
        );
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _search,
          decoration: InputDecoration(
            hintText: l10n.searchMap,
            border: InputBorder.none,
            prefixIcon: const Icon(Icons.search),
          ),
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _searchGo(list),
        ),
      ),
      body: Column(children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              chip(l10n.filterFavourites, _fav, () => _fav = !_fav, icon: Icons.star),
              for (final t in const [NodeType.chat, NodeType.repeater, NodeType.room, NodeType.sensor])
                chip(nodeTypeLabel(l10n, t), _type == t, () => _type = _type == t ? null : t, icon: nodeIcon(t)),
              chip(l10n.filterOnRadio, _radioOnly, () => _radioOnly = !_radioOnly),
            ],
          ),
        ),
        Expanded(
          child: Stack(children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: const LatLng(52.0, 19.0),
                initialZoom: 6,
                onPositionChanged: (camera, gesture) {
                  // The user moved the map: never re-centre it on them.
                  if (gesture) _fitted = true;
                  if (camera.zoom.floor() != _zoom.floor()) setState(() => _zoom = camera.zoom);
                },
                onMapReady: () {
                  _ready = true;
                  _fit(list, own);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: osmTileUrl,
                  userAgentPackageName: 'it.wojtaszek.mcapp',
                  tileProvider: _tiles,
                ),
                MarkerLayer(markers: [
                  for (final cl in clusterPoints<Contact>(list, (c) => LatLng(c.lat!, c.lon!), zoom: _zoom))
                    if (cl.items.length == 1 || _zoom >= 17)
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
                              color: scheme.primary.withValues(alpha: 0.85),
                              shape: BoxShape.circle,
                              border: Border.all(color: scheme.onPrimary, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Text('${cl.items.length}', style: TextStyle(color: scheme.onPrimary)),
                          ),
                        ),
                      ),
                ]),
                MarkerLayer(markers: [
                  if (own != null && own.hasPosition)
                    Marker(
                      point: LatLng(own.lat!, own.lon!),
                      width: 32,
                      height: 32,
                      child: Tooltip(message: own.name ?? l10n.ownRadio, child: const Icon(Icons.home, color: Colors.red, size: 30)),
                    ),
                  if (_phone != null)
                    Marker(
                      point: _phone!,
                      width: 22,
                      height: 22,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                ]),
                // Always visible (the OSM policy: never behind a toggle).
                SimpleAttributionLayer.singleLink(
                  alignment: Alignment.bottomLeft,
                  text: '© OpenStreetMap contributors',
                  onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'),
                      mode: LaunchMode.externalApplication),
                ),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.small(
                heroTag: 'gps_${widget.serverId}_${widget.focus}',
                tooltip: l10n.myLocation,
                onPressed: _locating ? null : _locate,
                child: _locating
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
              ),
            ),
            if (list.isEmpty)
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(l10n.mapEmpty))),
              ),
          ]),
        ),
      ]),
    );
  }
}
