// A message's routes on the map (stage 4.9): every copy the radio heard,
// from the sender through the repeaters to our radio. The web UI opens the
// same view from a route in its path popup (Path Analyzer map, deep link).
import 'dart:async';

import 'package:flutter/services.dart';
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
import '../conversations/chat_colors.dart';
import '../conversations/chat_format.dart';
import '../conversations/message_actions.dart' show chatTimeShort, noCopiesText;
import '../webui/open_web_ui.dart';
import '../webui/web_links.dart';
import 'own_place.dart';
import 'route_map.dart';

/// One heard copy with its route.
class RouteCopy {
  const RouteCopy({required this.index, required this.view, this.route});

  /// Index in the copies as the server lists them (the colour follows it).
  final int index;
  final EchoView view;

  /// Null: not drawn (straight from the sender, or damaged).
  final MeshRoute? route;
}

/// The copies of [message] with their routes. [own]: our radio's position.
/// [peer]: the other side of a direct message (placed): a sent one goes
/// from our radio to it, a received one from it to our radio.
/// [ownNow]: [own] is where we are now, not where we were then.
List<RouteCopy> routeCopies(
  ChatMessage message,
  List<EchoInfo> echoes,
  HopResolver resolver, {
  GeoPoint? own,
  Map<String, String> picks = const {},
  Contact? peer,
  bool ownNow = false,
}) {
  final views = echoViews(message, echoes);
  final peerAt = peer != null && peer.hasPosition ? GeoPoint(peer.lat!, peer.lon!) : null;
  final direct = !message.isChannel;
  final origin = message.own
      ? own
      : direct
          ? peerAt
          : resolver.senderByName(message.sender)?.let((c) => GeoPoint(c.lat!, c.lon!));
  final end = direct && message.own ? peerAt : own;
  return [
    for (final (i, v) in views.indexed)
      RouteCopy(
        index: i,
        view: v,
        route: v.damaged || v.hops == 0
            ? null
            : buildRoute(resolver, v.segments, origin: origin,
                end: end,
                picks: picks,
                endSnr: v.snr,
                doubtOrigin: ownNow && message.own,
                doubtEnd: ownNow && !message.own),
      ),
  ];
}

/// At most three hops, else the first and the last: `A1 → … → D4`.
String compactRoute(List<String> hops) => hops.length <= 3 ? hops.join(' → ') : '${hops.first} → … → ${hops.last}';

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

class RouteMapPage extends ConsumerStatefulWidget {
  const RouteMapPage({super.key, required this.serverId, required this.message, this.copy, this.details});
  final String serverId;
  final ChatMessage message;

  /// The copies already read (the details page): [copy] indexes these.
  final MessageDetails? details;

  /// The copy to show first (index in the server's list); null: the
  /// decoded one when it came through repeaters, else the shortest.
  final int? copy;

  @override
  ConsumerState<RouteMapPage> createState() => _RouteMapPageState();
}

class _RouteMapPageState extends ConsumerState<RouteMapPage> {
  final _map = MapController();
  late final TileProvider _tiles = osmTileProvider();
  late MessageDetails? _details = widget.details;
  Object? _error;
  bool _refreshed = false;
  int? _selected;
  late bool _others = ref.read(configProvider).value?.routeMapAllPaths ?? true;
  bool _allRepeaters = false;
  final Map<String, String> _picks = {};
  CameraFit? _start;
  bool _started = false;

  /// The user moved the map: a first position of the phone leaves it there.
  bool _touched = false, _onPhone = false;

  /// The point whose bubble is open.
  RouteTap? _tap;

  // The last computation and what it was made from.
  List<Contact>? _forContacts;
  HopResolver? _resolver;
  List<RouteCopy> _copies = const [];
  Object? _computedFor;

  @override
  void initState() {
    super.initState();
    unawaited(() async {
      final b = await ref.read(backendProvider(widget.serverId).future);
      try {
        await b.refreshContacts();
      } catch (_) {
        // offline: the stored contacts are used
      }
      if (mounted) setState(() => _refreshed = true);
    }());
    if (_details == null) _load();
  }

  Future<void> _load() async {
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final d = await b.messageDetails(widget.message.id);
      if (mounted) setState(() => _details = d);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  /// The phone's place now says nothing of where an older message was heard.
  static const _ownPlaceHolds = Duration(minutes: 15);
  bool _isOwnNow(OwnPlace? own) =>
      (own?.fromPhone ?? false) &&
      DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(widget.message.ts * 1000)) > _ownPlaceHolds;

  void _compute(List<Contact> contacts, GeoPoint? own, bool ownNow) {
    final d = _details!;
    if (contacts.isEmpty && (_forContacts?.isNotEmpty ?? false)) contacts = _forContacts!;
    if (!identical(contacts, _forContacts)) {
      _forContacts = contacts;
      _resolver = HopResolver(contacts);
      _peer = _peerIn(contacts);
    }
    final key = (_resolver, own, Object.hashAll(_picks.entries.map((e) => '${e.key}=${e.value}')), d, ownNow);
    if (key == _computedFor) return;
    _computedFor = key;
    _copies = routeCopies(d.message, d.echoes, _resolver!, own: own, picks: _picks, peer: _peer, ownNow: ownNow);
  }

  /// The other side of a direct message, when it is a contact of ours.
  Contact? _peer;

  Contact? _peerIn(List<Contact> contacts) {
    final id = widget.message.conversationId;
    if (widget.message.isChannel || !id.startsWith('d:')) return null;
    final key = id.substring(2).toLowerCase();
    for (final c in contacts) {
      if (c.publicKey == key) return c;
    }
    return null;
  }

  bool get _direct => !widget.message.isChannel;

  Iterable<GeoPoint> _pointsOf(Iterable<RouteCopy> copies) sync* {
    for (final c in copies) {
      for (final p in c.route?.points ?? const <RoutePoint>[]) {
        yield p.at;
      }
    }
  }

  /// What the map fits: every path while all are drawn (none runs off the
  /// map), else the shown one, which then fills it.
  Iterable<RouteCopy> _fitted(Iterable<RouteCopy> routed) =>
      _others ? routed : routed.where((c) => c.index == _selected);

  void _refit() {
    final fit = fitPoints(_pointsOf(_fitted(_copies.where((c) => c.route != null))), right: 28);
    if (fit != null) _map.fitCamera(fit);
  }

  void _select(int index) {
    setState(() {
      _selected = index;
      _tap = null;
    });
    _refit();
  }

  void _pick(String token, String? publicKey) {
    setState(() {
      _tap = null; // its point may move
      if (publicKey == null) {
        _picks.remove(token);
      } else {
        _picks[token] = publicKey;
      }
    });
  }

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
    final contactsState = ref.watch(contactsProvider(widget.serverId));
    final contacts = contactsState.value ?? const <Contact>[];
    final ownState = ref.watch(ownPlaceProvider(widget.serverId));
    final ownRadio = ownState.value;
    final own = ownRadio?.at;
    // Hops are not declared unknown before the contacts were read once.
    final contactsReady = contactsState.hasError || (contactsState.hasValue && (contacts.isNotEmpty || _refreshed));
    final ready = _details != null && contactsReady && !ownState.isLoading;
    Widget body;
    if (_error != null && _details == null) {
      body = Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.detailsFailed(actionErrorText(l10n, _error!)))),
      );
    } else if (!ready) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(l10n.routeMapLoading),
        ]),
      );
    } else {
      _compute(contacts, own, _isOwnNow(ownRadio));
      final routed = [for (final c in _copies) if (c.route != null) c];
      if (!_started) {
        _started = true;
        final hopsList = [for (final c in _copies) c.view.damaged ? null : c.view.hops];
        final decoded = _copies.indexWhere((c) => c.view.delivered);
        final wanted = widget.copy;
        _selected = wanted != null && wanted < _copies.length && _copies[wanted].route != null
            ? wanted
            : defaultCopy(hopsList, decoded: decoded < 0 ? null : decoded);
        // The shown copy fills the map (the others may run past its edges).
        _start = fitPoints(_pointsOf(_fitted(routed)), right: 28);
        _onPhone = ownRadio?.fromPhone ?? false;
      } else if (!_onPhone && (ownRadio?.fromPhone ?? false)) {
        _onPhone = true;
        if (!_touched && routed.isNotEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _refit() : null);
      }
      body = routed.isEmpty
          ? Column(children: [
              ListTile(leading: const Icon(Icons.info_outline), title: Text(noCopiesText(l10n, _details!.noCopies) ?? l10n.routeMapNoRouted)),
              Expanded(child: _copyList(context, l10n, routed)),
            ])
          : _mapAndList(context, l10n, contacts, own, ownRadio, routed);
    }
    final hash = widget.message.packetHash;
    final hybrid = ref.watch(webUiSupportProvider(widget.serverId)).value?.hybrid ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.routeMapTitle), actions: [
        if (hybrid && hash != null)
          IconButton(
            tooltip: l10n.webPathAnalyzer,
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => openWebLink(context, ref, widget.serverId,
                WebLink.analyzerMessage(hash, path: _selectedPathHex()),
                title: l10n.webPathAnalyzer),
          ),
      ]),
      body: body,
    );
  }

  /// The shown copy's route (hex) for the Path Analyzer; null: its default.
  String? _selectedPathHex() {
    final i = _selected;
    if (i == null || i >= _copies.length) return null;
    final v = _copies[i].view;
    return v.damaged || v.segments.isEmpty ? null : v.segments.join().toLowerCase();
  }

  Widget _mapAndList(BuildContext context, AppLocalizations l10n, List<Contact> contacts, GeoPoint? own,
      OwnPlace? ownRadio, List<RouteCopy> routed) {
    final routes = [for (final c in routed) c.route!];
    final primary = routed.indexWhere((c) => c.index == _selected);
    final m = _details!.message;
    final peer = _peer;
    final peerName = peer?.name ?? m.sender;
    // A direct message: the contact at the far end (a sent one) or as the
    // sender (a received one).
    final originName = m.own ? null : (_direct ? peerName : m.sender);
    final originContact = m.own ? null : (_direct ? peer : _resolver?.senderByName(m.sender));
    return Column(children: [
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
            onPositionChanged: (_, gesture) => gesture ? _touched = true : null,
            onTap: (_, _) {
              if (_tap != null) setState(() => _tap = null);
            },
          ),
          children: [
            osmTileLayer(_tiles),
            ...routeLayers(
              context,
              routes: routes,
              primary: primary < 0 ? null : primary,
              visible: _others ? {for (var i = 0; i < routes.length; i++) i} : const {},
              colors: (i) => routeAltColor(routed[i].index),
              nameOf: (c) => c.name,
              own: own,
              ownName: ownRadio?.name,
              ownIsPhone: ownRadio?.fromPhone ?? false,
              originName: originName,
              originContact: originContact,
              endName: _direct && m.own ? peerName : null,
              endContact: _direct && m.own ? peer : null,
              onPoint: (t) => setState(() => _tap = t == _tap ? null : t),
              bubble: _tap == null ? null : routeBubble(context, _tap!, onDetails: _detailsOf(_tap!)),
              base: _allRepeaters
                  ? [for (final c in contacts) if (c.type == NodeType.repeater && c.hasPosition) c]
                  : const [],
              onCandidate: _candidateSheet,
            ),
            osmAttribution(),
          ],
        ),
      ),
      Expanded(flex: 4, child: _copyList(context, l10n, routed)),
    ]);
  }

  /// The contact page of the tapped node; null: not a contact of ours.
  VoidCallback? _detailsOf(RouteTap t) {
    final c = t.contact;
    if (c == null) return null;
    return () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => ContactDetailsPage(serverId: widget.serverId, publicKey: c.publicKey),
        ));
  }

  Widget _copyList(BuildContext context, AppLocalizations l10n, List<RouteCopy> routed) {
    final theme = Theme.of(context);
    final colors = ChatColors.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: colors.meta);
    final m = _details!.message;
    final notDrawn = _copies.length - routed.length;
    final ownPlace = ref.watch(ownPlaceProvider(widget.serverId)).value;
    final ownPos = ownPlace?.hasPosition ?? false;
    final ownNow = _isOwnNow(ownPlace);
    return ListView(padding: EdgeInsets.only(bottom: 8 + MediaQuery.paddingOf(context).bottom), children: [
      // Which message this is; how to read the map is behind the (i)
      // (Marek, 2026-12-15).
      Padding(
        key: const Key('route-message'),
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: '${[if (m.own) l10n.you else if (m.sender?.isNotEmpty ?? false) m.sender!, chatTimeShort(context, m.ts)].join(' · ')}\n',
                  style: small?.copyWith(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: m.text.replaceAll(RegExp(r'\s+'), ' ').trim()),
              ]),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (routed.isNotEmpty)
            InfoHint(
              [
                _direct && m.own
                    ? l10n.routeMapHintDm
                    : m.own
                        ? l10n.routeMapHintOwn
                        : l10n.routeMapHint,
                if (!ownPos) l10n.routeMapOwnNoPosition,
                if ((ownPlace?.fromPhone ?? false) && !ownNow) l10n.routeMapOwnPhone,
                if (_direct && (_peer == null || !_peer!.hasPosition)) l10n.routeMapPeerNoPosition,
              ].join('\n\n'),
              key: const Key('route-map-hint'),
            ),
        ]),
      ),
      if (routed.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          // Compact, so both fit in one row on a phone.
          child: Wrap(spacing: 6, children: [
            if (routed.length > 1)
              FilterChip(
                label: Text(l10n.routeMapOtherCopies),
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                selected: _others,
                onSelected: (v) {
                  setState(() => _others = v);
                  _refit();
                  unawaited(ref.read(configProvider.notifier).setRouteMapAllPaths(v));
                },
              ),
            FilterChip(
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              labelPadding: const EdgeInsets.symmetric(horizontal: 2),
              label: Text(l10n.routeMapAllRepeaters),
              selected: _allRepeaters,
              onSelected: (v) => setState(() => _allRepeaters = v),
            ),
          ]),
        ),
      if (_copies.length > 1)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(l10n.routeMapPaths(_copies.length), style: theme.textTheme.titleSmall),
        ),
      for (final c in routed) ...[
        _copyTile(context, l10n, c, small),
        if (c.index == _selected) _legend(context, l10n, c, small),
      ],
      if (notDrawn > 0) ListTile(dense: true, title: Text(l10n.routeMapNotDrawn(notDrawn), style: small)),
      if (_details!.hasMore) ListTile(dense: true, title: Text(l10n.detailsMore, style: small)),
      // A help, so under the paths (Marek, 2026-12-28). Only with a line to
      // speak of: often no hop has a known position.
      if (ownNow && routed.any((c) => c.route!.drawable))
        Padding(
          key: const Key('route-own-now'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.my_location, size: 16, color: Colors.blue),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.routeMapOwnNow, style: small)),
          ]),
        ),
    ]);
  }

  Widget _copyTile(BuildContext context, AppLocalizations l10n, RouteCopy c, TextStyle? small) {
    final colors = ChatColors.of(context);
    final v = c.view;
    final selected = c.index == _selected;
    final ts = _details!.echoes[c.index].ts;
    final detail = [
      // A sent DM's route is what the radio reported, not a copy heard.
      if (!(_direct && _details!.message.own)) 'SNR: ${v.snr == null ? '?' : '${v.snr!.toStringAsFixed(1)} dB'}',
      l10n.hops(v.hops),
      l10n.hashBytesShort(v.hashSize),
      if (ts != null) chatTimeShort(context, ts),
    ].join(' | ');
    return ListTile(
      dense: true,
      selected: selected,
      leading: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: selected ? routeColor : routeAltColor(c.index),
          shape: BoxShape.circle,
        ),
      ),
      // One line: the hops are in the legend when it is open.
      title: Text(compactRoute(v.segments),
          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'monospace')),
      subtitle: Text.rich(TextSpan(children: [
        TextSpan(text: detail),
        if (v.delivered) TextSpan(text: ' · ${l10n.routeDelivered}', style: TextStyle(color: colors.echo)),
      ]), style: small),
      trailing: IconButton(
        icon: const Icon(Icons.copy, size: 18),
        tooltip: l10n.routeMapCopyRoute,
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: v.segments.join(',')));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.routeCopied)));
          }
        },
      ),
      onTap: () => _select(c.index),
    );
  }

  Widget _legend(BuildContext context, AppLocalizations l10n, RouteCopy c, TextStyle? small) => Padding(
        padding: const EdgeInsets.fromLTRB(56, 0, 16, 8),
        child: HopLegend(route: c.route!, picks: _picks, onPick: _pick, onReset: () => setState(() {
          _tap = null;
          for (final h in c.route!.hops) {
            _picks.remove(h.token);
          }
        })),
      );
}
