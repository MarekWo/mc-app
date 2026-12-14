// The editor of a contact's path (set on the radio, or saved for DM
// retries): hops typed as hex or picked among the known repeaters by name or
// on the map (the trace page's pickers), at a hash size of 1, 2 or 3 bytes.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../radio/hop_picker.dart';

/// Most hops a path holds at [hashSize] bytes per hop (64 bytes of path).
int maxPathHops(int hashSize) => const {1: 63, 2: 32, 3: 21}[hashSize] ?? 0;

/// The hops of a typed path at [hashSize], or null when it is not one.
/// Hops split by commas, spaces or arrows must each be [hashSize] bytes
/// (`a1,b2` is not one 2-byte hop); hex without separators (`ee6ccf`) is cut
/// into hops. Empty is the direct path (no hops).
List<String>? pathEditorHops(String text, int hashSize) {
  final w = 2 * hashSize;
  final tokens = [
    for (final t in text.toLowerCase().split(RegExp(r'[\s,:>-]+')))
      if (t.isNotEmpty) t,
  ];
  if (!tokens.every((t) => RegExp(r'^[0-9a-f]+$').hasMatch(t))) return null;
  final List<String> hops;
  if (tokens.length == 1) {
    final hex = tokens.single;
    if (hex.length % w != 0) return null;
    hops = [for (var i = 0; i < hex.length; i += w) hex.substring(i, i + w)];
  } else {
    if (tokens.any((t) => t.length != w)) return null;
    hops = tokens;
  }
  if (hops.length > maxPathHops(hashSize)) return null;
  return hops;
}

/// [hops] at [to] bytes each, or null when a hop cannot be widened. A
/// narrower hop is a prefix of the same key; a wider one needs the full key:
/// [keys] (the key a hop was picked from, null when typed) or the only known
/// contact whose key starts with the hop.
List<String>? resizePathHops(List<String> hops, int to, {List<String?>? keys, List<Contact> contacts = const []}) {
  final w = 2 * to;
  final out = <String>[];
  for (final (i, h) in hops.indexed) {
    if (h.length >= w) {
      out.add(h.substring(0, w));
      continue;
    }
    var key = keys != null && i < keys.length ? keys[i] : null;
    if (key == null) {
      final m = [for (final c in contacts) if (c.publicKey.startsWith(h)) c.publicKey];
      if (m.length == 1) key = m.single;
    }
    if (key == null || key.length < w) return null;
    out.add(key.substring(0, w));
  }
  return out;
}

/// What the editor returns: the path as hex, its hash size, and for a saved
/// path its label and whether it is the primary one.
typedef PathEdit = (String hex, int hashSize, String label, bool primary);

/// Opens the path editor for the contact [publicKey]. [saved] edits a saved
/// path (label, primary; not empty), else the path on the radio (empty =
/// direct).
Future<PathEdit?> showPathEditor(
  BuildContext context, {
  required String serverId,
  required String publicKey,
  required bool saved,
  int hashSize = 1,
  String initial = '',
}) =>
    showDialog<PathEdit>(
      context: context,
      builder: (_) => PathEditorDialog(
        serverId: serverId,
        publicKey: publicKey,
        saved: saved,
        hashSize: hashSize,
        initial: initial,
      ),
    );

class PathEditorDialog extends ConsumerStatefulWidget {
  const PathEditorDialog({
    super.key,
    required this.serverId,
    required this.publicKey,
    required this.saved,
    this.hashSize = 1,
    this.initial = '',
  });
  final String serverId;

  /// The contact the path leads to (never offered as a hop of its own).
  final String publicKey;
  final bool saved;
  final int hashSize;

  /// Hops as `a1,b2`.
  final String initial;

  @override
  ConsumerState<PathEditorDialog> createState() => _PathEditorDialogState();
}

class _PathEditorDialogState extends ConsumerState<PathEditorDialog> {
  late final _path = TextEditingController(text: widget.initial);
  final _label = TextEditingController();
  late int _size = const {1, 2, 3}.contains(widget.hashSize) ? widget.hashSize : 1;
  bool _primary = false;

  /// The full key of each hop picked, null for a typed one; null as a whole
  /// once the text is edited by hand.
  List<String?>? _keys;

  @override
  void initState() {
    super.initState();
    // Hop names and the pickers need the contacts: load them once if needed.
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
    _label.dispose();
    super.dispose();
  }

  List<String>? get _hops => pathEditorHops(_path.text, _size);

  void _setHops(List<String> hops, List<String?>? keys) {
    _path.text = hops.join(',');
    setState(() => _keys = keys);
  }

  List<String?> _keysFor(List<String> hops) => _keys != null && _keys!.length == hops.length ? _keys! : List.filled(hops.length, null);

  void _add(Contact c) {
    final hops = _hops;
    if (!mounted || hops == null || hops.length >= maxPathHops(_size)) return;
    _setHops([...hops, c.publicKey.substring(0, 2 * _size)], [..._keysFor(hops), c.publicKey]);
  }

  void _remove(int i) {
    final hops = _hops;
    if (hops == null) return;
    _setHops([...hops]..removeAt(i), [..._keysFor(hops)]..removeAt(i));
  }

  /// A new hash size re-cuts the hops when it can (see [resizePathHops]),
  /// else leaves the text for the user to fix.
  void _resize(int to, List<Contact> contacts) {
    final hops = _hops;
    if (hops != null && hops.isNotEmpty) {
      final keys = _keysFor(hops);
      final out = resizePathHops(hops, to, keys: keys, contacts: contacts);
      if (out != null && out.length <= maxPathHops(to)) {
        _path.text = out.join(',');
      } else {
        // Separated, so it is not read again as hops of the new size.
        _path.text = hops.join(',');
      }
      _keys = keys;
    }
    setState(() => _size = to);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contacts = ref.watch(contactsProvider(widget.serverId)).value ?? const <Contact>[];
    final hops = _hops;
    final hex = hops?.join();
    final full = hops != null && hops.length >= maxPathHops(_size);
    return AlertDialog(
      title: Text(widget.saved ? l10n.addSavedPath : l10n.setPath),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            controller: _path,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.pathHops2,
              helperText: full ? l10n.pathMaxHops(maxPathHops(_size)) : l10n.pathInputHint,
              helperMaxLines: 3,
              errorText: hops != null ? null : l10n.errBadPath,
            ),
            style: const TextStyle(fontFamily: 'monospace'),
            onChanged: (_) => setState(() => _keys = null),
          ),
          const SizedBox(height: 12),
          Center(
            child: SegmentedButton<int>(
              segments: [
                for (final s in const [1, 2, 3]) ButtonSegment(value: s, label: Text(l10n.hashSizeBytes(s))),
              ],
              selected: {_size},
              onSelectionChanged: (v) => _resize(v.first, contacts),
            ),
          ),
          const SizedBox(height: 12),
          HopPicks(
            serverId: widget.serverId,
            hops: hops ?? const [],
            contacts: contacts,
            pickable: [for (final c in contacts) if (c.publicKey != widget.publicKey) c],
            canAdd: hops != null && !full,
            onAdd: _add,
            onRemove: _remove,
          ),
          if (widget.saved) ...[
            TextField(controller: _label, decoration: InputDecoration(labelText: l10n.pathLabel)),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.primaryPath),
              value: _primary,
              onChanged: (v) => setState(() => _primary = v ?? false),
            ),
          ],
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: hex == null || (widget.saved && hex.isEmpty)
              ? null
              : () => Navigator.pop<PathEdit>(context, (hex, _size, _label.text.trim(), _primary)),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
