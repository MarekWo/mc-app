// Trace path and zero-hop ping (baseline section 5), from a contact, the map
// or a typed list of hops.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../map/trace_map_page.dart';
import 'hop_picker.dart';
import 'op_runner.dart';
import 'radio_providers.dart';

/// Hop hashes for a trace from a contact path (`a1,b2`). The trace packet
/// takes 1, 2, 4 or 8 bytes per hop: 3-byte hashes are cut to their first
/// two bytes (still a prefix of the same key).
List<String> traceHopsOf(String pathLabel) {
  final hops = [
    for (final h in pathLabel.split(RegExp(r'[\s,>]+')))
      if (h.isNotEmpty) h.toLowerCase(),
  ];
  return [for (final h in hops) h.length == 6 ? h.substring(0, 4) : h];
}

/// Nodes that forward a trace (a companion only with client repeat on).
bool forwardsTrace(NodeType t) => t == NodeType.repeater || t == NodeType.room || t == NodeType.sensor;

/// Hops of a trace to contact [c]: its path on the radio (the repeaters in
/// between) and, for a node that forwards, the node itself; null when the
/// path is not known (flood) or there is nothing to trace.
List<String>? traceHopsTo(Contact c) {
  final path = c.pathLabel;
  if (!c.onDevice || path == null) return null;
  final hops = traceHopsOf(path);
  if (forwardsTrace(c.type)) {
    final width = hops.isNotEmpty ? hops.first.length : 2 * (c.hashSize == 3 ? 2 : (c.hashSize ?? 1));
    hops.add(c.publicKey.substring(0, width));
  }
  return hops.isEmpty ? null : hops;
}

/// Opens the trace page for contact [c] (see [traceHopsTo]).
void openTraceTo(BuildContext context, String serverId, Contact c) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TracePage(
        serverId: serverId,
        initialPath: traceHopsTo(c)!.join(','),
        target: c.name,
        endsBeforeTarget: !forwardsTrace(c.type),
      ),
    ));

/// Checks typed hops: hex, one size of 1, 2, 4 or 8 bytes, at most 64.
/// Returns the error key or null.
String? traceHopsError(List<String> hops) {
  if (hops.isEmpty) return 'empty';
  if (!hops.every((h) => RegExp(r'^[0-9a-f]+$').hasMatch(h))) return 'hex';
  final sizes = hops.map((h) => h.length).toSet();
  if (sizes.length != 1 || !const {2, 4, 8, 16}.contains(sizes.single)) return 'size';
  if (hops.length > 64) return 'long';
  return null;
}

/// The hops a trace goes out and back on: `a,b,c` -> `a,b,c,b,a`, so the
/// last repeater's forward reaches our radio again.
List<String> withReturnPath(List<String> hops) =>
    hops.length < 2 ? hops : [...hops, ...hops.reversed.skip(1)];

String snrText(double? snr) => snr == null ? '—' : '${snr.toStringAsFixed(2)} dB';

class TracePage extends ConsumerStatefulWidget {
  const TracePage({
    super.key,
    required this.serverId,
    this.initialPath = '',
    this.target,
    this.endsBeforeTarget = false,
  });
  final String serverId;

  /// Hops as `a1,b2`.
  final String initialPath;

  /// Name of the contact the path leads to.
  final String? target;

  /// The target does not forward (a companion): the trace ends at the last
  /// repeater before it.
  final bool endsBeforeTarget;

  @override
  ConsumerState<TracePage> createState() => _TracePageState();
}

class _TracePageState extends ConsumerState<TracePage> {
  late final _path = TextEditingController(text: traceHopsOf(widget.initialPath).join(','));
  bool _returnPath = true;

  @override
  void initState() {
    super.initState();
    // Hop names and the picker need the contacts: load them once if needed.
    Future(() async {
      if ((ref.read(contactsProvider(widget.serverId)).value ?? const []).isNotEmpty) return;
      try {
        await (await ref.read(backendProvider(widget.serverId).future)).refreshContacts();
      } catch (_) {
        // offline: what is stored
      }
    });
  }

  @override
  void dispose() {
    _path.dispose();
    super.dispose();
  }

  void _setHops(List<String> hops) {
    _path.text = hops.join(',');
    setState(() {});
  }

  /// Adds repeater [c] as the next hop, as wide as the hops already there.
  void _addHop(Contact c) {
    if (!mounted) return;
    final width = traceHopWidth(_hops, ref.read(radioDetailsProvider(widget.serverId)).value?.hashSize);
    _setHops([..._hops, c.publicKey.substring(0, width)]);
  }

  List<String> get _hops => traceHopsOf(_path.text);
  List<String> get _sent => _returnPath ? withReturnPath(_hops) : _hops;

  String? _errorText(AppLocalizations l10n) => switch (traceHopsError(_hops)) {
        'empty' => null,
        'hex' => l10n.traceErrHex,
        'size' => l10n.traceErrSize,
        'long' => l10n.traceErrLong,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final contacts = ref.watch(contactsProvider(widget.serverId)).value ?? const <Contact>[];
    final owner = ref.watch(roleProvider(widget.serverId)).value == DeviceRole.owner;
    // Kept loaded: its path hash size sets the width of picked hops.
    ref.watch(radioDetailsProvider(widget.serverId));
    final valid = traceHopsError(_hops) == null;
    final cut = widget.initialPath.split(',').any((h) => h.trim().length == 6);
    return Scaffold(
      appBar: AppBar(title: Text(widget.target == null ? l10n.traceTitle : l10n.traceTitleTo(widget.target!))),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        Text(l10n.traceHint, style: theme.textTheme.bodySmall),
        if (widget.endsBeforeTarget) ...[
          const SizedBox(height: 8),
          Text(l10n.traceEndsBefore(widget.target ?? ''), style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _path,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.traceHops,
            hintText: 'a1,b2,c3',
            errorText: _errorText(l10n),
            helperText: cut ? l10n.traceCut3Byte : null,
            helperMaxLines: 3,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        HopPicks(
          serverId: widget.serverId,
          hops: _hops,
          contacts: contacts,
          onAdd: _addHop,
          onRemove: (i) => _setHops([..._hops]..removeAt(i)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.traceReturnPath),
          subtitle: Text(valid ? _sent.join(' → ') : l10n.traceReturnPathHint),
          value: _returnPath,
          onChanged: (v) => setState(() => _returnPath = v),
        ),
        const SizedBox(height: 8),
        OpRunner<TraceResult>(
          actionLabel: l10n.traceStart,
          icon: Icons.route,
          enabled: owner && valid,
          disabledHint: owner ? null : l10n.ownerOnly,
          start: () async {
            final b = await ref.read(backendProvider(widget.serverId).future);
            return b.trace(_sent.join(','));
          },
          resultBuilder: (context, r) => TraceResultView(
            result: r,
            contacts: contacts,
            onMap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => TraceMapPage(serverId: widget.serverId, result: r),
            )),
          ),
        ),
      ]),
    );
  }
}

class TraceResultView extends StatelessWidget {
  const TraceResultView({super.key, required this.result, required this.contacts, this.onMap});
  final TraceResult result;
  final List<Contact> contacts;

  /// Shows the result on the map.
  final VoidCallback? onMap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (result.hops.isEmpty) return Text(l10n.traceEmpty);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.traceSnrExplained, style: theme.textTheme.bodySmall),
      for (final (i, h) in result.hops.indexed)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(radius: 14, child: Text('${i + 1}', style: const TextStyle(fontSize: 12))),
          title: Text(h.hash == null ? l10n.traceBackHere : _nodeName(l10n, h.hash!)),
          subtitle: h.hash == null ? null : Text(h.hash!, style: const TextStyle(fontFamily: 'monospace')),
          trailing: Text(snrText(h.snr), style: TextStyle(color: snrColor(theme, h.snr))),
        ),
      if (onMap != null)
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.map_outlined),
            label: Text(l10n.routeMapShow),
            onPressed: onMap,
          ),
        ),
    ]);
  }

  String _nodeName(AppLocalizations l10n, String hash) => hopName(l10n, contacts, hash);
}

/// Green from 5 dB up, orange from -5, red below.
Color? snrColor(ThemeData theme, double? snr) {
  if (snr == null) return null;
  if (snr >= 5) return Colors.green.shade700;
  if (snr >= -5) return Colors.orange.shade800;
  return theme.colorScheme.error;
}

/// Pings a direct neighbour at once (the tap that opens it is the request).
Future<void> showPingSheet(BuildContext context, WidgetRef ref, String serverId, Contact c) =>
    showModalBottomSheet<void>(
      context: context,
      builder: (s) {
        final l10n = AppLocalizations.of(s);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.pingTitle(c.name), style: Theme.of(s).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(l10n.pingHint, style: Theme.of(s).textTheme.bodySmall),
              const SizedBox(height: 12),
              OpRunner<PingResult>(
                actionLabel: l10n.pingStart,
                icon: Icons.network_ping,
                autoStart: true,
                start: () async => (await ref.read(backendProvider(serverId).future)).ping(c.publicKey),
                resultBuilder: (context, r) {
                  final theme = Theme.of(context);
                  return InfoSectionRows(rows: [
                    (l10n.pingSnrThere, snrText(r.snrThere), snrColor(theme, r.snrThere)),
                    (l10n.pingSnrBack, snrText(r.snrBack), snrColor(theme, r.snrBack)),
                    (l10n.pingRtt, r.rttMs == null ? '—' : '${r.rttMs} ms', null),
                    if (r.hash != null) (l10n.pingHash, r.hash!, null),
                  ]);
                },
              ),
            ]),
          ),
        );
      },
    );

class InfoSectionRows extends StatelessWidget {
  const InfoSectionRows({super.key, required this.rows});
  final List<(String, String, Color?)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      for (final (k, v, color) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          // A long value wraps under itself; the label keeps its width.
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(k, style: TextStyle(color: theme.hintColor)),
            const SizedBox(width: 16),
            Expanded(child: Text(v, textAlign: TextAlign.end, style: TextStyle(color: color))),
          ]),
        ),
    ]);
  }
}
