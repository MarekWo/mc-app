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
import '../contacts/contact_filter_sheet.dart';
import '../contacts/contacts_page.dart' show ContactFilter;
import '../radio/probe_pages.dart';
import '../radio/repeaters_page.dart';
import 'clusters.dart';
import 'phone_location.dart';
import 'route_map.dart' show mapInteraction, mapLabelAlpha;

const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// The User-Agent the OSM policy asks for: app name, version, contact URL.
String tileUserAgent() =>
    'mc-app/$appVersion (+https://github.com/MarekWo/mc-app)';

/// Where the map opens: on [focus] (street level) if given, else around the
/// contacts within [nearKm] of the own radio (one node on another continent
/// would zoom out to the whole world), else around all of them.
CameraFit? startCamera(
  List<Contact> list,
  OwnRadio? own, {
  String? focus,
  double nearKm = 300,
}) {
  if (focus != null) {
    for (final c in list) {
      if (c.publicKey == focus) {
        final p = LatLng(c.lat!, c.lon!);
        return CameraFit.coordinates(
          coordinates: [p, p],
          minZoom: 15,
          maxZoom: 15,
        );
      }
    }
  }
  final home = own != null && own.hasPosition
      ? LatLng(own.lat!, own.lon!)
      : null;
  var pts = [for (final c in list) LatLng(c.lat!, c.lon!)];
  if (home != null) {
    final near = [
      for (final p in pts)
        if (distanceKm(
              home.latitude,
              home.longitude,
              p.latitude,
              p.longitude,
            ) <=
            nearKm)
          p,
    ];
    pts = [home, if (near.isNotEmpty) ...near];
  }
  if (pts.isEmpty) return null;
  if (pts.length == 1) pts = [pts.first, pts.first];
  return CameraFit.coordinates(
    coordinates: pts,
    padding: const EdgeInsets.all(48),
    minZoom: 3,
    maxZoom: 13,
  );
}

/// Contacts that can be drawn: a valid position (web UI rule) and the filter.
List<Contact> mappable(List<Contact> all, ContactFilter filter) => [
  for (final c in all)
    if (c.hasPosition && filter.matches(c)) c,
];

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
  ContactFilter _filter = const ContactFilter();
  double _zoom = 6;
  CameraFit? _start;
  bool _started = false;

  /// The first contact read finished (or failed): an empty list is final.
  bool _refreshed = false;
  LatLng? _phone;
  bool _locating = false;
  late final TileProvider _tiles = NetworkTileProvider(
    headers: {'User-Agent': tileUserAgent()},
  );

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
      if (mounted) setState(() => _refreshed = true);
    }());
  }

  @override
  void dispose() {
    _map.dispose();
    _search.dispose();
    super.dispose();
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
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.locationUnavailable)),
        );
    }
  }

  void _searchGo(List<Contact> list) {
    if (list.isEmpty) return;
    final c = list.first;
    _map.move(LatLng(c.lat!, c.lon!), 14);
  }

  void _showContact(Contact c) {
    final l10n = AppLocalizations.of(context);
    final owner = ref.read(roleProvider(widget.serverId)).value == DeviceRole.owner;
    final probes = !lacksNow(ref, widget.serverId, Cap.probes);
    final admin = c.type == NodeType.repeater && !lacksNow(ref, widget.serverId, Cap.repeaters);
    final tools = owner && c.onDevice && (probes || admin);
    void open(BuildContext s, Widget page) {
      Navigator.pop(s);
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (s) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(nodeIcon(c.type)),
            title: Text(c.name),
            subtitle: Text(
              '${nodeTypeLabel(l10n, c.type)} · ${agoText(l10n, c.heardAt)}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(s, ContactDetailsPage(serverId: widget.serverId, publicKey: c.publicKey)),
          ),
          if (tools)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                if (probes)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.network_ping),
                    label: Text(l10n.pingStart),
                    onPressed: () {
                      Navigator.pop(s);
                      showPingSheet(context, ref, widget.serverId, c);
                    },
                  ),
                if (probes && traceHopsTo(c) != null)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.route),
                    label: Text(l10n.traceTitle),
                    onPressed: () {
                      Navigator.pop(s);
                      openTraceTo(context, widget.serverId, c);
                    },
                  ),
                if (admin)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.cell_tower),
                    label: Text(l10n.repeaterManage),
                    onPressed: () => open(
                        s, RepeaterPage(serverId: widget.serverId, publicKey: c.publicKey, name: c.name)),
                  ),
              ]),
            ),
        ]),
      ),
    );
  }

  Marker _marker(Contact c, ColorScheme scheme, {bool focused = false}) {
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
      height: 64,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: () => _showContact(c),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: focused
                    ? scheme.primaryContainer
                    : scheme.surface.withValues(alpha: mapLabelAlpha),
                borderRadius: BorderRadius.circular(4),
                border: focused
                    ? Border.all(color: scheme.primary, width: 2)
                    : null,
              ),
              child: Text(
                c.favourite ? '★ ${c.name}' : c.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: scheme.onSurface),
              ),
            ),
            Icon(nodeIcon(c.type), color: color, size: focused ? 34 : 26),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final all =
        ref.watch(contactsProvider(widget.serverId)).value ?? const <Contact>[];
    final own = ref.watch(ownRadioProvider(widget.serverId)).value;
    final list = mappable(all, _filter.copyWith(query: _search.text));
    // The camera is placed once, before the map is built: moving it from code
    // right after the start left the tiles unloaded until the first touch.
    // The empty list of a cache never loaded is not the answer: wait for the
    // first read unless contacts are stored already. An error is final too.
    final contactsState = ref.watch(contactsProvider(widget.serverId));
    final contactsReady =
        contactsState.hasError || (contactsState.hasValue && (all.isNotEmpty || _refreshed));
    final ownReady = !ref.watch(ownRadioProvider(widget.serverId)).isLoading;
    if (!_started && contactsReady && ownReady) {
      _started = true;
      _start = startCamera(
        mappable(all, const ContactFilter()),
        own,
        focus: widget.focus,
      );
      if (_start != null && widget.focus != null) _zoom = 15;
    }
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
        actions: [
          ContactFilterButton(
            radio: isRadioNow(ref, widget.serverId),
            filter: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: !_started
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: _map,
                        options: MapOptions(
                          interactionOptions: mapInteraction,
                          initialCenter: const LatLng(52.0, 19.0),
                          initialZoom: 6,
                          initialCameraFit: _start,
                          minZoom: 2,
                          onPositionChanged: (camera, gesture) {
                            if (camera.zoom.floor() != _zoom.floor()) {
                              setState(() => _zoom = camera.zoom);
                            }
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: osmTileUrl,
                            userAgentPackageName: 'it.wojtaszek.mcapp',
                            tileProvider: _tiles,
                          ),
                          MarkerLayer(
                            markers: [
                              // The contact the map was opened for is never in a cluster.
                              for (final cl in clusterPoints<Contact>(
                                [
                                  for (final c in list)
                                    if (c.publicKey != widget.focus) c,
                                ],
                                (c) => LatLng(c.lat!, c.lon!),
                                zoom: _zoom,
                              ))
                                if (cl.items.length == 1 || _zoom >= 15)
                                  for (final c in cl.items) _marker(c, scheme)
                                else
                                  Marker(
                                    point: cl.center,
                                    width: 40,
                                    height: 40,
                                    child: GestureDetector(
                                      onTap: () => _map.move(
                                        cl.center,
                                        math.min(_zoom + 2, 18),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: scheme.primary.withValues(
                                            alpha: 0.85,
                                          ),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: scheme.onPrimary,
                                            width: 2,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${cl.items.length}',
                                          style: TextStyle(
                                            color: scheme.onPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                          MarkerLayer(
                            markers: [
                              for (final c in list)
                                if (c.publicKey == widget.focus)
                                  _marker(c, scheme, focused: true),
                              if (own != null && own.hasPosition)
                                Marker(
                                  point: LatLng(own.lat!, own.lon!),
                                  width: 32,
                                  height: 32,
                                  child: Tooltip(
                                    message: own.name ?? l10n.ownRadio,
                                    child: const Icon(
                                      Icons.home,
                                      color: Colors.red,
                                      size: 30,
                                    ),
                                  ),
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
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          // Always visible (the OSM policy: never behind a toggle).
                          SimpleAttributionLayer.singleLink(
                            alignment: Alignment.bottomLeft,
                            text: '© OpenStreetMap contributors',
                            onTap: () => launchUrl(
                              Uri.parse(
                                'https://www.openstreetmap.org/copyright',
                              ),
                              mode: LaunchMode.externalApplication,
                            ),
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
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.my_location),
                        ),
                      ),
                      if (list.isEmpty)
                        Positioned(
                          top: 8,
                          left: 8,
                          right: 8,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(l10n.mapEmpty),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
