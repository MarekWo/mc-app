// A trace result on the map (stage 4.9): out from our radio through the
// hops and back, with the SNR at which each node heard the packet. The hops
// are placed by the same rules as a message's route (route_resolver.dart).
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
import 'own_place.dart';
import 'route_map.dart';

/// The route of a trace: our radio, the hops, our radio.
({MeshRoute route, List<double?> snrs, double? endSnr}) traceRoute(
  TraceResult result,
  HopResolver resolver, {
  GeoPoint? own,
  Map<String, String> picks = const {},
}) {
  final t = traceTokens([for (final h in result.hops) (hash: h.hash, snr: h.snr)]);
  return (
    route: buildRoute(resolver, t.tokens, origin: own, end: own, picks: picks, snrs: t.snrs, endSnr: t.endSnr),
    snrs: t.snrs,
    endSnr: t.endSnr,
  );
}

class TraceMapPage extends ConsumerStatefulWidget {
  const TraceMapPage({super.key, required this.serverId, required this.result});
  final String serverId;
  final TraceResult result;

  @override
  ConsumerState<TraceMapPage> createState() => _TraceMapPageState();
}

class _TraceMapPageState extends ConsumerState<TraceMapPage> {
  final _map = MapController();
  late final TileProvider _tiles = osmTileProvider();
  final Map<String, String> _picks = {};
  CameraFit? _start;
  bool _started = false;

  /// The hop whose bubble is open.
  RouteTap? _tap;
  List<Contact>? _forContacts;
  HopResolver? _resolver;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _pick(String token, String? key) => setState(() {
        _tap = null; // its point may move
        if (key == null) {
          _picks.remove(token);
        } else {
          _picks[token] = key;
        }
      });

  Future<void> _candidateSheet(int hop, HopMatch h, Contact c) async {
    final l10n = AppLocalizations.of(context);
    final use = await showModalBottomSheet<bool>(
      context: context,
      builder: (s) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(nodeIcon(c.type)),
            title: Text(c.name),
            subtitle: Text(l10n.routeMapCandidateOf(hop + 1, h.token)),
          ),
          ListTile(
            leading: const Icon(Icons.check),
            title: Text(l10n.routeMapUsePick(hop + 1)),
            onTap: () => Navigator.pop(s, true),
          ),
        ]),
      ),
    );
    if (use == true && mounted) _pick(h.token, c.publicKey);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final contactsState = ref.watch(contactsProvider(widget.serverId));
    final ownState = ref.watch(ownPlaceProvider(widget.serverId));
    final ready = (contactsState.hasValue || contactsState.hasError) && !ownState.isLoading;
    if (!ready) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.traceMapTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    var contacts = contactsState.value ?? const <Contact>[];
    if (contacts.isEmpty && (_forContacts?.isNotEmpty ?? false)) contacts = _forContacts!;
    if (!identical(contacts, _forContacts)) {
      _forContacts = contacts;
      _resolver = HopResolver(contacts);
    }
    final ownRadio = ownState.value;
    final own = ownRadio?.at;
    final t = traceRoute(widget.result, _resolver!, own: own, picks: _picks);
    if (!_started) {
      _started = true;
      _start = fitPoints([
        for (final p in t.route.points) p.at,
        for (final h in t.route.hops)
          if (h.ambiguous) for (final c in h.candidates) GeoPoint(c.lat!, c.lon!),
      ], right: 28);
    }
    final small = theme.textTheme.bodySmall;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.traceMapTitle)),
      body: Column(children: [
        Expanded(
          flex: 5,
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              interactionOptions: mapInteraction,
              initialCenter: const LatLng(52.0, 19.0),
              initialZoom: 6,
              initialCameraFit: _start,
              minZoom: 2,
              onTap: (_, _) {
                if (_tap != null) setState(() => _tap = null);
              },
            ),
            children: [
              osmTileLayer(_tiles),
              ...routeLayers(
                context,
                routes: [t.route],
                primary: 0,
                visible: const {},
                colors: routeAltColor,
                nameOf: (c) => c.name,
                own: own,
                ownName: ownRadio?.name,
                ownIsPhone: ownRadio?.fromPhone ?? false,
                snrLabels: true,
                onCandidate: _candidateSheet,
                onPoint: (t) => setState(() => _tap = t == _tap ? null : t),
                bubble: _tap == null
                    ? null
                    : routeBubble(context, _tap!,
                        onDetails: _tap!.contact == null
                            ? null
                            : () => Navigator.of(context).push(MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ContactDetailsPage(serverId: widget.serverId, publicKey: _tap!.contact!.publicKey),
                                ))),
              ),
              osmAttribution(),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + MediaQuery.paddingOf(context).bottom),
            children: [
              Text(l10n.traceMapHint, style: small),
              if (own == null) Text(l10n.routeMapOwnNoPosition, style: small),
              const SizedBox(height: 8),
              HopLegend(
                route: t.route,
                picks: _picks,
                onPick: _pick,
                snrs: t.snrs,
                onReset: () => setState(() {
                  _tap = null;
                  _picks.clear();
                }),
              ),
              if (t.endSnr != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('${l10n.traceBackHere}: ${t.endSnr!.toStringAsFixed(2)} dB'),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
