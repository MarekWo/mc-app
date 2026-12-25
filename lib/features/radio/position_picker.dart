// Picks a position: a tap on the map (the same OSM tiles as the contact
// map), the phone's position, or typed numbers.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../map/map_page.dart' show osmTileUrl, tileUserAgent;
import '../map/route_map.dart' show mapInteraction;
import '../map/phone_location.dart';

class PickedPosition {
  const PickedPosition(this.lat, this.lon);
  final double lat;
  final double lon;

  /// What a radio without a position has.
  static const none = PickedPosition(0, 0);
}

class PositionPickerPage extends StatefulWidget {
  const PositionPickerPage(
      {super.key, required this.serverId, required this.title, this.lat, this.lon, this.saveLabel, this.canRemove = false});
  final String serverId;
  final String title;

  /// The button's text; null: "Save".
  final String? saveLabel;
  final double? lat;
  final double? lon;

  /// Offers to take a position away ([PickedPosition.none]).
  final bool canRemove;

  @override
  State<PositionPickerPage> createState() => _PositionPickerPageState();
}

class _PositionPickerPageState extends State<PositionPickerPage> {
  final _map = MapController();
  late final _latCtl = TextEditingController(text: _start?.latitude.toStringAsFixed(6) ?? '');
  late final _lonCtl = TextEditingController(text: _start?.longitude.toStringAsFixed(6) ?? '');
  late final LatLng? _start = validPosition(widget.lat, widget.lon) ? LatLng(widget.lat!, widget.lon!) : null;
  late LatLng? _picked = _start;
  bool _locating = false;
  late final TileProvider _tiles = NetworkTileProvider(headers: {'User-Agent': tileUserAgent()});

  @override
  void dispose() {
    _map.dispose();
    _latCtl.dispose();
    _lonCtl.dispose();
    super.dispose();
  }

  void _set(LatLng p, {bool move = false}) {
    setState(() => _picked = p);
    _latCtl.text = p.latitude.toStringAsFixed(6);
    _lonCtl.text = p.longitude.toStringAsFixed(6);
    if (move) _map.move(p, 14);
  }

  /// The typed numbers, when they are a valid position.
  LatLng? _typedPosition() {
    final lat = double.tryParse(_latCtl.text.trim().replaceAll(',', '.'));
    final lon = double.tryParse(_lonCtl.text.trim().replaceAll(',', '.'));
    return validPosition(lat, lon) ? LatLng(lat!, lon!) : null;
  }

  /// What the fields say is saved (typed without Enter too); the map point
  /// only fills the fields.
  void _save() {
    final p = _typedPosition();
    if (p == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).positionInvalid)));
      return;
    }
    Navigator.pop(context, PickedPosition(p.latitude, p.longitude));
  }

  void _typed() {
    final typed = _typedPosition();
    if (typed != null) {
      setState(() => _picked = typed);
      _map.move(_picked!, _map.camera.zoom < 10 ? 13 : _map.camera.zoom);
    } else {
      setState(() => _picked = null);
    }
  }

  Future<void> _phone() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    final r = await PhoneLocation.current();
    if (!mounted) return;
    setState(() => _locating = false);
    switch (r) {
      case LocationFix(:final lat, :final lon):
        _set(LatLng(lat, lon), move: true);
      case LocationDenied():
        messenger.showSnackBar(SnackBar(content: Text(l10n.locationDenied)));
      case LocationUnavailable():
        messenger.showSnackBar(SnackBar(content: Text(l10n.locationUnavailable)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = _picked;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: [
        if (widget.canRemove && _start != null)
          TextButton(onPressed: () => Navigator.pop(context, PickedPosition.none), child: Text(l10n.remove)),
        TextButton(
          onPressed: p == null && _typedPosition() == null ? null : _save,
          child: Text(widget.saveLabel ?? l10n.save),
        ),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(l10n.positionPickHint, style: Theme.of(context).textTheme.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _latCtl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: InputDecoration(labelText: l10n.latitude, isDense: true),
                onSubmitted: (_) => _typed(),
                onEditingComplete: _typed,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _lonCtl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: InputDecoration(labelText: l10n.longitude, isDense: true),
                onSubmitted: (_) => _typed(),
                onEditingComplete: _typed,
                onChanged: (_) => setState(() {}),
              ),
            ),
            IconButton(
              tooltip: l10n.myPosition,
              icon: _locating
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
              onPressed: _locating ? null : _phone,
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              interactionOptions: mapInteraction,
              initialCenter: _start ?? const LatLng(52.0, 19.0),
              initialZoom: _start == null ? 6 : 13,
              minZoom: 2,
              onTap: (_, ll) => _set(ll),
            ),
            children: [
              TileLayer(urlTemplate: osmTileUrl, userAgentPackageName: 'it.wojtaszek.mcapp', tileProvider: _tiles),
              if (p != null)
                MarkerLayer(markers: [
                  Marker(
                    point: p,
                    width: 40,
                    height: 40,
                    alignment: Alignment.topCenter,
                    child: Icon(Icons.location_on, size: 40, color: scheme.error),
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
        ),
      ]),
    );
  }
}
