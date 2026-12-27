// The repeater's neighbours (WebView migration part 2, testing week T11), in
// place of the web UI's Neighbours pane: the nodes it hears directly, with
// the SNR and when it last heard each, on a list and a map. An admin can
// remove one, empty the list, or have the repeater ask who is around.
// Opening the page is the request for the list; every other request is its
// own tap, and nothing is retried by itself (replies get lost on air).
import 'dart:async';
import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/routes/route_resolver.dart' show GeoPoint;
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/contact_details_page.dart';
import '../map/route_map.dart';
import 'op_runner.dart' show answerTime, isNoReply, opErrorText;
import 'probe_pages.dart' show InfoSectionRows, snrColor, snrText;
import 'radio_page.dart' show durationShort;
import 'radio_providers.dart';

/// The name of a neighbour, or its key prefix in brackets (as the web UI).
String neighbourLabel(RepeaterNeighbour n) => n.name ?? '[${n.prefix}]';

/// The one contact of ours whose key starts with the neighbour's prefix.
Contact? neighbourContact(List<Contact> contacts, RepeaterNeighbour n) {
  if (n.prefix.isEmpty) return null;
  Contact? found;
  for (final c in contacts) {
    if (!c.publicKey.startsWith(n.prefix)) continue;
    if (found != null) return null; // two match: not this one or that
    found = c;
  }
  return found;
}

/// What the repeater said to a command that was not [RepeaterOutcome.applied].
String repeaterOutcomeText(AppLocalizations l10n, RepeaterOutcome o) => switch (o.outcome) {
      'unsupported' => l10n.repeaterOutcomeUnsupported,
      'refused' => l10n.repeaterOutcomeRefused(o.message ?? '—'),
      _ => l10n.repeaterOutcomeUnclear(o.message ?? '—'),
    };

/// A failed request, with "may have been done" for a write that got no answer.
String _failText(AppLocalizations l10n, Object e) {
  final text = opErrorText(l10n, e);
  if (e is ActionFailed && e.maybeDone && !text.contains(l10n.maybeDone)) return '$text ${l10n.maybeDone}';
  return text;
}

/// The neighbours as CSV (comma, quoted where needed, a UTF-8 BOM so a
/// spreadsheet reads the names right), [at] the time of the answer: `heard_at`
/// is counted back from it.
String neighboursCsv(RepeaterNeighbours data, DateTime at) {
  String cell(Object? v) {
    final t = v == null ? '' : '$v';
    return RegExp(r'[",\r\n]').hasMatch(t) ? '"${t.replaceAll('"', '""')}"' : t;
  }

  final rows = [
    ['prefix', 'name', 'snr_db', 'heard_secs_ago', 'heard_at', 'lat', 'lon'],
    for (final n in data.neighbours)
      [
        n.prefix,
        // A name comes off the air: one a spreadsheet would take for a formula
        // is opened as text.
        n.name != null && RegExp(r'^[=+\-@\t\r]').hasMatch(n.name!) ? "'${n.name}" : n.name,
        n.snr,
        n.secsAgo,
        n.secsAgo == null ? null : at.subtract(Duration(seconds: n.secsAgo!)).toUtc().toIso8601String(),
        n.hasPosition ? n.lat : null,
        n.hasPosition ? n.lon : null,
      ],
  ];
  return '﻿${rows.map((r) => r.map(cell).join(',')).join('\r\n')}\r\n';
}

/// `neighbours_<repeater>_<yyyymmdd-hhmm>.csv`, the name kept to safe characters.
String neighboursCsvName(String repeater, DateTime at) {
  final safe = repeater.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
  String two(int v) => v.toString().padLeft(2, '0');
  final stamp = '${at.year}${two(at.month)}${two(at.day)}-${two(at.hour)}${two(at.minute)}';
  return 'neighbours_${safe.isEmpty ? 'repeater' : safe}_$stamp.csv';
}

enum _NoteKind { busy, done, failed }

class RepeaterNeighboursPage extends ConsumerStatefulWidget {
  const RepeaterNeighboursPage({
    super.key,
    required this.serverId,
    required this.publicKey,
    required this.name,
    this.isAdmin,
  });
  final String serverId;
  final String publicKey;
  final String name;

  /// For a repeater the server does not list: whether this page's login was
  /// an admin's; null not known (the actions are offered, the server checks).
  final bool? isAdmin;

  @override
  ConsumerState<RepeaterNeighboursPage> createState() => _RepeaterNeighboursPageState();
}

class _RepeaterNeighboursPageState extends ConsumerState<RepeaterNeighboursPage> {
  // The list request.
  MeshOp<RepeaterNeighbours>? _op;
  bool _starting = false;
  bool _cancelling = false;
  RepeaterNeighbours? _last;
  DateTime? _lastAt;
  Object? _error;
  int _failures = 0;
  Timer? _tick;

  /// A removal or a discovery running (one at a time, never with the list).
  bool _acting = false;

  /// What the last removal or discovery came to.
  (String, _NoteKind)? _note;

  String get _id => widget.serverId;
  Future<MeshBackend> _backend() => ref.read(backendProvider(_id).future);
  bool get _busy => _starting || _op != null || _acting;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String get _name => widget.name.isEmpty ? AppLocalizations.of(context).typeRepeater : widget.name;

  /// Admin of a repeater the server lists: by its session; else as told.
  bool? _admin(List<RepeaterInfo>? list) {
    for (final r in list ?? const <RepeaterInfo>[]) {
      if (r.publicKey == widget.publicKey && r.sessionKnown) return r.role?.isAdmin ?? false;
    }
    return widget.isAdmin;
  }

  /// Removing and discovering. A radio of the phone's own does not offer it yet.
  bool _canAct(bool? admin) =>
      (admin ?? true) && !(ref.read(capabilitiesProvider(_id)).value ?? Capabilities.unknown).lacks(Cap.repeaterAdmin);

  Future<void> _load() async {
    if (!mounted || _busy) return;
    setState(() {
      _starting = true;
      _error = null;
    });
    MeshOp<RepeaterNeighbours> op;
    try {
      op = await (await _backend()).repeaterNeighbours(widget.publicKey);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _error = e;
        _failures++;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _starting = false;
      _op = op;
      _cancelling = false;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    try {
      final r = await op.result;
      if (!mounted) return;
      setState(() {
        _last = r;
        _lastAt = DateTime.now();
        _failures = 0;
      });
    } catch (e) {
      if (!mounted) return;
      final cancelled = e is ActionFailed && (e.code == 'cancelled' || e.code == 'OperationCancelled');
      setState(() {
        _error = e;
        if (!cancelled) _failures++;
      });
    } finally {
      _tick?.cancel();
      if (mounted) setState(() => _op = null);
    }
  }

  /// Runs a removal or a discovery; true when the repeater said it did it.
  Future<bool> _act(String busyText, Future<MeshOp<RepeaterOutcome>> Function(MeshBackend b) start,
      String doneText) async {
    final l10n = AppLocalizations.of(context);
    if (_busy) return false;
    setState(() {
      _acting = true;
      _note = (busyText, _NoteKind.busy);
    });
    try {
      final b = await _backend();
      final o = await (await start(b)).result;
      if (!mounted) return false;
      setState(() => _note = o.applied ? (doneText, _NoteKind.done) : (repeaterOutcomeText(l10n, o), _NoteKind.failed));
      return o.applied;
    } catch (e) {
      if (mounted) setState(() => _note = (_failText(l10n, e), _NoteKind.failed));
      return false;
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _remove(RepeaterNeighbour n) async {
    final l10n = AppLocalizations.of(context);
    final label = neighbourLabel(n);
    if (!await confirm(context, l10n.neighbourRemoveTitle(label), l10n.neighbourRemoveBody, l10n.remove)) return;
    if (!mounted) return;
    final ok = await _act(l10n.neighboursRemoving, (b) => b.removeRepeaterNeighbour(widget.publicKey, n.prefix),
        l10n.neighbourRemoved(label));
    if (ok) await _load();
  }

  Future<void> _removeAll() async {
    final l10n = AppLocalizations.of(context);
    if (!await confirm(context, l10n.neighboursRemoveAllTitle(_name), l10n.neighboursRemoveAllBody,
        l10n.neighboursRemoveAll)) {
      return;
    }
    if (!mounted) return;
    final ok = await _act(
        l10n.neighboursRemoving, (b) => b.removeAllRepeaterNeighbours(widget.publicKey), l10n.neighboursRemovedAll);
    if (ok) await _load();
  }

  // Answers trickle in over the next minute: the list is not read again here.
  Future<void> _discover() async {
    final l10n = AppLocalizations.of(context);
    await _act(
        l10n.neighboursDiscovering, (b) => b.discoverRepeaterNeighbours(widget.publicKey), l10n.neighboursDiscoverSent);
  }

  Future<void> _details(RepeaterNeighbour n, {required bool canRemove}) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final contacts = ref.read(contactsProvider(_id)).value ?? const <Contact>[];
    final contact = neighbourContact(contacts, n);
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (s) => SafeArea(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            ListTile(
              leading: const Icon(Icons.cell_tower),
              title: Text(neighbourLabel(n), style: theme.textTheme.titleMedium),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InfoSectionRows(rows: [
              (l10n.neighbourKeyPrefix, n.prefix, null),
              ('SNR', snrText(n.snr), snrColor(theme, n.snr)),
              (l10n.neighbourHeard, n.secsAgo == null ? '—' : l10n.neighbourAgo(durationShort(n.secsAgo!)), null),
              if (n.hasPosition)
                (l10n.neighbourPosition, '${n.lat!.toStringAsFixed(4)}, ${n.lon!.toStringAsFixed(4)}', null),
              ]),
            ),
            if (contact != null)
              ListTile(
                key: const Key('neighbour-contact'),
                leading: const Icon(Icons.person_outline),
                title: Text(l10n.neighbourOpenContact),
                onTap: () => Navigator.pop(s, 'contact'),
              ),
            if (n.hasPosition)
              ListTile(
                leading: const Icon(Icons.map_outlined),
                title: Text(l10n.routeMapShow),
                onTap: () => Navigator.pop(s, 'map'),
              ),
            if (canRemove) ...[
              ListTile(
                key: const Key('neighbour-remove'),
                leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                title: Text(l10n.neighbourRemove, style: TextStyle(color: theme.colorScheme.error)),
                subtitle: Text(l10n.neighbourRemoveBody),
                enabled: !_busy,
                onTap: () => Navigator.pop(s, 'remove'),
              ),
            ],
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'remove':
        await _remove(n);
      case 'map':
        await _openMap(focus: n);
      case 'contact' when contact != null:
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => ContactDetailsPage(serverId: _id, publicKey: contact.publicKey),
        ));
    }
  }

  /// The list as it was read, as a CSV file handed to the share sheet
  /// (save it, send it in another app).
  Future<void> _export() async {
    final data = _last, at = _lastAt;
    if (data == null || at == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = neighboursCsvName(widget.name.isEmpty ? widget.publicKey.substring(0, 8) : widget.name, at);
    try {
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(utf8.encode(neighboursCsv(data, at)), mimeType: 'text/csv', name: name)],
        fileNameOverrides: [name],
        subject: l10n.neighboursExportSubject(_name),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    }
  }

  Future<void> _openMap({RepeaterNeighbour? focus}) async {
    final data = _last;
    if (data == null) return;
    final me = ref.read(contactProvider((_id, widget.publicKey))).value;
    final picked = await Navigator.of(context).push<RepeaterNeighbour>(MaterialPageRoute(
      builder: (_) => NeighboursMapPage(
        name: _name,
        center: me != null && me.hasPosition ? GeoPoint(me.lat!, me.lon!) : null,
        neighbours: data.neighbours,
        focus: focus,
      ),
    ));
    if (picked != null && mounted) {
      await _details(picked, canRemove: _canAct(_admin(ref.read(repeatersProvider(_id)).value)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Watched so the map has the repeater's position and the details our contacts.
    final me = ref.watch(contactProvider((_id, widget.publicKey))).value;
    ref.watch(contactsProvider(_id));
    final admin = _admin(ref.watch(repeatersProvider(_id)).value);
    ref.watch(capabilitiesProvider(_id));
    final canAct = _canAct(admin);
    final data = _last;
    final op = _op;
    final loading = _starting || op != null;
    final mappable =
        data != null && (data.neighbours.any((n) => n.hasPosition) || (me != null && me.hasPosition));
    final children = <Widget>[];

    if (loading) {
      final secs = op == null ? 0 : DateTime.now().difference(op.startedAt).inSeconds;
      children.add(ListTile(
        key: const Key('neighbours-loading'),
        leading: const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        title: Text(l10n.opWaiting(secs)),
        subtitle: Text(l10n.neighboursLoadingHint),
        trailing: op != null && op.cancellable
            ? TextButton(
                onPressed: _cancelling
                    ? null
                    : () {
                        setState(() => _cancelling = true);
                        op.cancel();
                      },
                child: Text(l10n.cancel),
              )
            : null,
      ));
    }
    final err = _error;
    if (err != null && !loading) {
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            '${opErrorText(l10n, err)}${_failures > 1 ? ' ${l10n.opFailedTimes(_failures)}' : ''}',
            style: TextStyle(color: theme.colorScheme.error),
          ),
          // The node may have dropped the session (a guest goes first).
          if (isNoReply(err) && _failures > 1) ...[
            const SizedBox(height: 4),
            Text(l10n.neighboursNoReplyRelogin, key: const Key('neighbours-relogin-hint')),
          ],
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.refresh),
            label: Text(l10n.opTryAgain),
            onPressed: _busy ? null : _load,
          ),
        ]),
      ));
    }
    final note = _note;
    if (note != null) {
      final (text, kind) = note;
      children.add(Card(
        key: const Key('neighbours-note'),
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        color: kind == _NoteKind.failed ? theme.colorScheme.errorContainer : null,
        child: ListTile(
          leading: kind == _NoteKind.busy
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(kind == _NoteKind.done ? Icons.check_circle_outline : Icons.error_outline),
          title: Text(text),
          trailing: kind == _NoteKind.busy
              ? null
              : IconButton(
                  tooltip: l10n.close,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _note = null),
                ),
        ),
      ));
    }
    if (data != null) {
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          [
            l10n.neighboursCount(data.total),
            if (data.fetched < data.total) l10n.neighboursPartial(data.fetched),
            if (_lastAt != null)
              (err != null || loading)
                  ? l10n.opShowingOlder(answerTime(context, _lastAt!))
                  : l10n.opReceivedAt(answerTime(context, _lastAt!)),
          ].join(' · '),
          key: const Key('neighbours-count'),
          style: theme.textTheme.bodySmall,
        ),
      ));
      if (data.neighbours.isEmpty) {
        children.add(Padding(
          padding: const EdgeInsets.all(16),
          child: Text('${l10n.neighboursNone}\n${l10n.neighboursNoneHint}', style: theme.textTheme.bodyMedium),
        ));
      }
      for (final n in data.neighbours) {
        children.add(ListTile(
          key: Key('neighbour-${n.prefix}'),
          leading: const Icon(Icons.cell_tower),
          title: Row(children: [
            Flexible(
              child: Text(
                neighbourLabel(n),
                overflow: TextOverflow.ellipsis,
                style: n.name == null ? const TextStyle(fontFamily: 'monospace') : null,
              ),
            ),
            if (n.hasPosition) ...[
              const SizedBox(width: 4),
              Icon(Icons.place_outlined, size: 16, color: theme.hintColor),
            ],
          ]),
          subtitle: Text(n.secsAgo == null ? '—' : l10n.neighbourHeardAgo(durationShort(n.secsAgo!))),
          trailing: Text(snrText(n.snr), style: TextStyle(color: snrColor(theme, n.snr), fontWeight: FontWeight.w500)),
          onTap: () => _details(n, canRemove: canAct),
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: toolTitle(context, l10n.neighboursTitle, _name),
        actions: [
          if (mappable)
            IconButton(
              key: const Key('neighbours-map'),
              tooltip: l10n.routeMapShow,
              icon: const Icon(Icons.map_outlined),
              onPressed: () => _openMap(),
            ),
          IconButton(
            key: const Key('neighbours-refresh'),
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: _busy ? null : _load,
          ),
          PopupMenuButton<String>(
            key: const Key('neighbours-menu'),
            onSelected: (v) => switch (v) {
              'export' => _export(),
              'discover' => _discover(),
              _ => _removeAll(),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'export',
                enabled: data != null,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.ios_share),
                  title: Text(l10n.neighboursExport),
                ),
              ),
              if (canAct) ...[
                PopupMenuItem(
                  value: 'discover',
                  enabled: !_busy,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.wifi_tethering),
                    title: Text(l10n.neighboursDiscover),
                  ),
                ),
                PopupMenuItem(
                  value: 'remove_all',
                  enabled: !_busy,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.delete_sweep_outlined, color: theme.colorScheme.error),
                    title: Text(l10n.neighboursRemoveAll, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (!_busy) unawaited(_load());
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
          children: children,
        ),
      ),
    );
  }
}

/// The neighbours on the map: the repeater in the middle, a line to each one
/// with a known position, coloured by the SNR it hears it at. A tap on one
/// returns it to the list page (its details, removal).
class NeighboursMapPage extends StatefulWidget {
  const NeighboursMapPage({super.key, required this.name, required this.center, required this.neighbours, this.focus});
  final String name;

  /// The repeater's own position; null: none known (no lines then).
  final GeoPoint? center;
  final List<RepeaterNeighbour> neighbours;

  /// Shown close up first.
  final RepeaterNeighbour? focus;

  @override
  State<NeighboursMapPage> createState() => _NeighboursMapPageState();
}

class _NeighboursMapPageState extends State<NeighboursMapPage> {
  final _map = MapController();
  late final TileProvider _tiles = osmTileProvider();
  late final CameraFit? _start;

  List<RepeaterNeighbour> get _placed => [for (final n in widget.neighbours) if (n.hasPosition) n];

  @override
  void initState() {
    super.initState();
    final f = widget.focus;
    _start = f != null && f.hasPosition
        ? fitPoints([GeoPoint(f.lat!, f.lon!), ?widget.center])
        : fitPoints([?widget.center, for (final n in _placed) GeoPoint(n.lat!, n.lon!)]);
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final center = widget.center;
    final placed = _placed;
    return Scaffold(
      appBar: AppBar(title: toolTitle(context, l10n.neighboursTitle, widget.name)),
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
            if (center != null)
              PolylineLayer(polylines: [
                for (final n in placed)
                  Polyline(
                    points: [latLngOf(center), LatLng(n.lat!, n.lon!)],
                    color: (snrColor(theme, n.snr) ?? routeColor).withValues(alpha: 0.8),
                    strokeWidth: 3,
                    pattern: StrokePattern.dashed(segments: const [10, 6]),
                  ),
              ]),
            MarkerLayer(markers: [
              for (final n in placed)
                labelledMarker(
                  GeoPoint(n.lat!, n.lon!),
                  const Icon(Icons.cell_tower, color: Colors.deepPurple, size: 24),
                  mapLabel(context, '${neighbourLabel(n)} · ${snrText(n.snr)}',
                      border: identical(n, widget.focus) ? routeColor : null),
                  key: Key('neighbour-marker-${n.prefix}'),
                  onTap: () => Navigator.pop(context, n),
                ),
              if (center != null)
                labelledMarker(
                  center,
                  const Icon(Icons.cell_tower, color: routeColor, size: 30),
                  mapLabel(context, widget.name, border: routeColor),
                  dotSize: 30,
                ),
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
              child: Text(
                [
                  l10n.neighboursOnMap(placed.length, widget.neighbours.length),
                  if (center == null) l10n.neighboursMapNoCenter,
                ].join('\n'),
                key: const Key('neighbours-map-note'),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
