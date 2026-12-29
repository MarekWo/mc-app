// All contacts of a paired server kept on the phone at once, for names, maps
// and routes: choose the server and the types. Nothing goes onto the radio.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../core/backend/mesh_backend.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/ui_helpers.dart';
import '../../servers/server_config.dart';

class TakeContactsPage extends ConsumerStatefulWidget {
  const TakeContactsPage({super.key, required this.deviceId, required this.servers});
  final String deviceId;
  final List<ServerConfig> servers;

  @override
  ConsumerState<TakeContactsPage> createState() => _TakeContactsPageState();
}

class _TakeContactsPageState extends ConsumerState<TakeContactsPage> {
  late ServerConfig _server = widget.servers.first;
  Map<NodeType, List<Contact>>? _offer;
  Object? _error;
  int _load = 0;
  final _without = <NodeType>{};
  bool _busy = false;
  String? _done;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    final load = ++_load;
    setState(() {
      _offer = null;
      _error = null;
      _done = null;
    });
    try {
      final from = await ref.read(backendProvider(_server.id).future);
      await from.refresh();
      await from.refreshContacts();
      // Never reached yet, so nothing of it is known.
      if (await from.role() == DeviceRole.unknown) throw const ActionFailed('unreachable');
      final offer = <NodeType, List<Contact>>{};
      for (final c in await from.watchContacts().first) {
        if (c.pending || c.blocked || c.publicKey == widget.deviceId) continue;
        (offer[c.type] ??= []).add(c);
      }
      if (mounted && load == _load) setState(() => _offer = offer);
    } catch (e) {
      if (mounted && load == _load) setState(() => _error = e);
    }
  }

  Future<void> _take(List<Contact> contacts) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _done = null;
    });
    await runAction(context, () async {
      final r = await (await ref.read(backendProvider(widget.deviceId).future)).takeContacts(contacts);
      _done = l10n.takeDone(r.added, r.updated, contacts.length - r.added - r.updated);
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final o = _offer;
    final chosen = [
      for (final e in (o ?? const <NodeType, List<Contact>>{}).entries)
        if (!_without.contains(e.key)) ...e.value,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.takeTitle)),
      bottomNavigationBar: o == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton(
                    onPressed: _busy || chosen.isEmpty ? null : () => _take(chosen), child: Text(l10n.takeStart(chosen.length))),
              ),
            ),
      body: ListView(children: [
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        if (widget.servers.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: DropdownButtonFormField<String>(
              initialValue: _server.id,
              decoration: InputDecoration(labelText: l10n.copyServer),
              items: [for (final s in widget.servers) DropdownMenuItem(value: s.id, child: Text(s.name))],
              onChanged: _busy
                  ? null
                  : (id) {
                      _server = widget.servers.firstWhere((s) => s.id == id);
                      _read();
                    },
            ),
          ),
        Padding(padding: const EdgeInsets.all(16), child: Text(l10n.takeIntro(_server.name), style: Theme.of(context).textTheme.bodySmall)),
        if (_error != null)
          ListTile(
            leading: const Icon(Icons.error_outline),
            title: Text(actionErrorText(l10n, _error!)),
            trailing: IconButton(tooltip: l10n.retry, icon: const Icon(Icons.refresh), onPressed: _read),
          ),
        if (o == null && _error == null) const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
        if (o != null && o.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l10n.noContacts)),
        if (o != null)
          for (final type in NodeType.values)
            if (o[type] case final list?)
              CheckboxListTile(
                value: !_without.contains(type),
                secondary: Icon(nodeIcon(type)),
                title: Text(nodeTypeLabel(l10n, type)),
                subtitle: Text('${list.length}'),
                onChanged: _busy ? null : (v) => setState(() => v == true ? _without.remove(type) : _without.add(type)),
              ),
        if (_done != null)
          ListTile(leading: const Icon(Icons.check_circle_outline), title: Text(_done!)),
      ]),
    );
  }
}
