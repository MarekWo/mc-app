import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../radio/radio_providers.dart';
import 'path_editor.dart';

/// The path of a contact on the radio and its saved paths (DM retries
/// rotate through them; the primary one is restored afterwards).
class PathsPage extends ConsumerStatefulWidget {
  const PathsPage({super.key, required this.serverId, required this.publicKey});
  final String serverId;
  final String publicKey;

  @override
  ConsumerState<PathsPage> createState() => _PathsPageState();
}

class _PathsPageState extends ConsumerState<PathsPage> {
  List<SavedPath>? _saved;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<MeshBackend> get _b => ref.read(backendProvider(widget.serverId).future);

  Future<void> _load() async {
    try {
      final list = await (await _b).savedPaths(widget.publicKey);
      if (mounted) setState(() => _saved = list);
    } catch (e) {
      if (mounted) setState(() => _error = actionErrorText(AppLocalizations.of(context), e));
    }
  }

  Future<void> _act(Future<void> Function(MeshBackend b) f, {String? done}) async {
    final b = await _b;
    if (!mounted) return;
    await runAction(context, () => f(b), done: done);
    await _load();
  }

  /// Asks for a path (see [showPathEditor]). The hash size is the
  /// contact's, else the radio's (a flood contact has none).
  Future<PathEdit?> _askPath(Contact? c, {required bool saved, String initial = ''}) => showPathEditor(
        context,
        serverId: widget.serverId,
        publicKey: widget.publicKey,
        saved: saved,
        hashSize: c?.hashSize ?? ref.read(radioDetailsProvider(widget.serverId)).value?.hashSize ?? 1,
        initial: initial,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = ref.watch(contactProvider((widget.serverId, widget.publicKey))).value;
    final owner = ref.watch(roleProvider(widget.serverId)).value == DeviceRole.owner;
    final saved = !capabilitiesNow(ref, widget.serverId).lacks(Cap.savedPaths);
    final radio = isRadioNow(ref, widget.serverId);
    // Kept loaded: its path hash size is the editor's default for a flood contact.
    if (owner) ref.watch(radioDetailsProvider(widget.serverId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pathsOf(c?.name ?? ''))),
      body: ListView(children: [
        ListTile(
          title: Text(l10n.currentPath),
          subtitle: Text(c == null ? '' : pathText(l10n, c),
              style: const TextStyle(fontFamily: 'monospace')),
          trailing: !owner && c?.noAutoFlood == true ? Tooltip(message: l10n.keepPathHint, child: const Icon(Icons.lock_outline)) : null,
        ),
        if (owner && c != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(spacing: 8, children: [
              OutlinedButton(
                onPressed: () async {
                  final r = await _askPath(c, saved: false, initial: c.pathLabel ?? '');
                  if (r == null) return;
                  await _act((b) => b.setPath(widget.publicKey, r.$1, r.$2), done: l10n.pathSet);
                },
                child: Text(l10n.setPath),
              ),
              OutlinedButton(
                onPressed: c.path == null
                    ? null
                    : () => _act((b) => b.resetPath(widget.publicKey), done: l10n.pathReset),
                child: Text(l10n.resetPath),
              ),
              // Zero hops, no repeater in between: an empty device path (the
              // web UI's "Set Direct"); the saved paths stay (T21).
              OutlinedButton(
                onPressed: c.path != null && c.path!.isEmpty
                    ? null
                    : () async {
                        if (!await confirm(context, l10n.setDirectTitle, radio ? l10n.setDirectBodyRadio : l10n.setDirectBody, l10n.setDirect)) return;
                        await _act((b) => b.setPath(widget.publicKey, '', c.hashSize ?? 1), done: l10n.directSet);
                      },
                child: Text(l10n.setDirect),
              ),
              if (saved && c.path != null && c.path!.isNotEmpty)
                OutlinedButton(
                  onPressed: () => _act(
                      (b) => b.addSavedPath(widget.publicKey, c.path!, c.hashSize ?? 1, label: l10n.savedFromCurrent),
                      done: l10n.pathSaved),
                  child: Text(l10n.saveCurrentPath),
                ),
            ]),
          ),
        if (owner && c != null)
          SwitchListTile(
            key: const Key('keep-path'),
            title: Row(children: [Flexible(child: Text(l10n.keepPath)), InfoHint(radio ? l10n.keepPathInfoRadio : l10n.keepPathInfo)]),
            value: c.noAutoFlood,
            onChanged: (v) => _act((b) => b.setKeepPath(widget.publicKey, v)),
          ),
        if (saved) ...[
          const Divider(),
          ListTile(
            title: Text(l10n.savedPaths, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(l10n.savedPathsHint),
            trailing: owner
                ? IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: l10n.addSavedPath,
                    onPressed: () async {
                      final r = await _askPath(c, saved: true);
                      if (r == null) return;
                      await _act((b) => b.addSavedPath(widget.publicKey, r.$1, r.$2, label: r.$3, primary: r.$4),
                          done: l10n.pathSaved);
                    },
                  )
                : null,
          ),
          if (_error != null) ListTile(title: Text(_error!)),
          if (_saved == null && _error == null) const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
          if (_saved != null && _saved!.isEmpty) ListTile(title: Text(l10n.noSavedPaths)),
          for (final p in _saved ?? const <SavedPath>[])
            ListTile(
              leading: Icon(p.primary ? Icons.star : Icons.route, color: p.primary ? Colors.amber : null),
              title: Text(p.label.isEmpty ? (formatPath(p.path, p.hashSize) ?? p.path) : p.label),
              subtitle: Text('${formatPath(p.path, p.hashSize)} · ${l10n.hashSizeBytes(p.hashSize)}',
                  style: const TextStyle(fontFamily: 'monospace')),
              trailing: owner
                  ? PopupMenuButton<String>(
                      onSelected: (v) => switch (v) {
                        'apply' => _act((b) => b.applySavedPath(widget.publicKey, p.id), done: l10n.pathSet),
                        'primary' => _act((b) => b.setPrimaryPath(widget.publicKey, p.id)),
                        'delete' => _act((b) => b.deleteSavedPath(widget.publicKey, p.id)),
                        _ => null,
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'apply', child: Text(l10n.applyPath)),
                        if (!p.primary) PopupMenuItem(value: 'primary', child: Text(l10n.makePrimary)),
                        PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                      ],
                    )
                  : null,
            ),
        ],
      ]),
    );
  }
}
