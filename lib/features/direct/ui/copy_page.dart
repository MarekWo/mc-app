// The one-time copy from a paired server to this radio: choose the server, the
// channels and the contacts, copy, read what came of it.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../core/backend/mesh_backend.dart';
import '../../../l10n/app_localizations.dart';
import '../../channels/channel_actions.dart' show channelErrorText;
import '../../common/ui_helpers.dart';
import '../../servers/server_config.dart';
import '../copy_to_radio.dart';

class _Offer {
  const _Offer({required this.channels, required this.contacts, required this.onRadio, required this.owner});

  /// Those the radio does not have.
  final List<ConversationSummary> channels;
  final List<Contact> contacts;

  /// Keys of contacts on the radio.
  final Set<String> onRadio;

  /// Only an owner is given the keys of channels.
  final bool owner;
}

class CopyPage extends ConsumerStatefulWidget {
  const CopyPage({super.key, required this.deviceId, required this.servers});
  final String deviceId;
  final List<ServerConfig> servers;

  @override
  ConsumerState<CopyPage> createState() => _CopyPageState();
}

class _CopyPageState extends ConsumerState<CopyPage> {
  late ServerConfig _server = widget.servers.first;
  _Offer? _offer;
  Object? _error;
  int _load = 0;
  final _channels = <String>{}, _contacts = <String>{};
  final _find = TextEditingController();

  /// While copying: how many are done, of how many.
  (int, int)? _progress;
  bool _stop = false;
  List<CopyOutcome>? _outcomes;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void dispose() {
    _stop = true;
    _find.dispose();
    super.dispose();
  }

  Future<MeshBackend> get _radio => ref.read(backendProvider(widget.deviceId).future);
  Future<MeshBackend> get _from => ref.read(backendProvider(_server.id).future);

  Future<void> _read() async {
    final load = ++_load;
    setState(() {
      _offer = null;
      _error = null;
      _outcomes = null;
      _channels.clear();
      _contacts.clear();
    });
    try {
      final offer = await _offered(await _from, await _radio);
      if (mounted && load == _load) setState(() => _offer = offer);
    } catch (e) {
      if (mounted && load == _load) setState(() => _error = e);
    }
  }

  Future<_Offer> _offered(MeshBackend from, MeshBackend radio) async {
    await from.refresh();
    await from.refreshContacts();
    final role = await from.role();
    // Never reached yet, so nothing of it is known.
    if (role == DeviceRole.unknown) throw const ActionFailed('unreachable');
    final owner = role == DeviceRole.owner;
    final have = <String>{};
    for (final c in await radio.watchConversations().first) {
      // A channel taken off the radio stays in the list with its messages.
      if (c.kind == ConversationKind.channel && (await radio.channelInfo(c.id)).slot != null) have.add(c.id);
    }
    final onRadio = {
      for (final c in await radio.watchContacts().first)
        if (c.onDevice) c.publicKey,
    };
    return _Offer(
      owner: owner,
      channels: [
        if (owner)
          for (final c in await from.watchConversations().first)
            if (c.kind == ConversationKind.channel && !have.contains(c.id)) c,
      ],
      contacts: [
        for (final c in await from.watchContacts().first)
          if (!c.pending && !c.ignored && !c.blocked && c.publicKey != widget.deviceId) c,
      ]..sort((a, b) => contactLabel(a).toLowerCase().compareTo(contactLabel(b).toLowerCase())),
      onRadio: onRadio,
    );
  }

  Future<void> _copy(_Offer o) async {
    final channels = [for (final c in o.channels) if (_channels.contains(c.id)) c];
    final contacts = [for (final c in o.contacts) if (_contacts.contains(c.publicKey)) c];
    final total = channels.length + contacts.length;
    setState(() {
      _stop = false;
      _progress = (0, total);
    });
    try {
      final out = await copyToRadio(
        from: await _from,
        to: await _radio,
        channels: channels,
        contacts: contacts,
        onRadio: o.onRadio,
        cancelled: () => _stop,
        onProgress: (n) {
          if (mounted) setState(() => _progress = (n, total));
        },
      );
      if (mounted) setState(() => _outcomes = out);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final o = _offer, out = _outcomes, progress = _progress;
    final status = ref.watch(statusProvider(widget.deviceId)).value;
    final live = status?.link == LinkState.live && !(status?.syncing ?? false);
    final chosen = _channels.length + _contacts.length;
    return PopScope(
      // Back stops the copy first, so that what came of it is seen.
      canPop: progress == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _stop = true);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.copyTitle)),
        bottomNavigationBar: out != null || (o == null && progress == null)
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: progress != null
                      ? Column(mainAxisSize: MainAxisSize.min, children: [
                          LinearProgressIndicator(value: progress.$2 == 0 ? null : progress.$1 / progress.$2),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(child: Text(l10n.copyProgress(progress.$1, progress.$2))),
                            TextButton(onPressed: _stop ? null : () => setState(() => _stop = true), child: Text(l10n.copyStop)),
                          ]),
                        ])
                      : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          if (!live) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l10n.errRadioOffline)),
                          FilledButton(
                              onPressed: live && chosen > 0 ? () => _copy(o!) : null, child: Text(l10n.copyStart(chosen))),
                        ]),
                ),
              ),
        body: out != null
            ? _result(l10n, out)
            : AbsorbPointer(absorbing: progress != null, child: _choice(l10n, o)),
      ),
    );
  }

  Widget _choice(AppLocalizations l10n, _Offer? o) {
    final theme = Theme.of(context);
    final wanted = _find.text.trim().toLowerCase();
    final contacts = [
      for (final c in o?.contacts ?? const <Contact>[])
        if (wanted.isEmpty || contactLabel(c).toLowerCase().contains(wanted) || c.publicKey.startsWith(wanted)) c,
    ];
    Widget header(String text) =>
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text(text, style: theme.textTheme.titleMedium));
    Widget note(String text) =>
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: Text(text, style: theme.textTheme.bodySmall));
    void toggle(Set<String> set, String id, bool on) => setState(() => on ? set.add(id) : set.remove(id));
    return CustomScrollView(slivers: [
      SliverList.list(children: [
        if (widget.servers.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: DropdownButtonFormField<String>(
              initialValue: _server.id,
              decoration: InputDecoration(labelText: l10n.copyServer),
              items: [for (final s in widget.servers) DropdownMenuItem(value: s.id, child: Text(s.name))],
              onChanged: (id) {
                _server = widget.servers.firstWhere((s) => s.id == id);
                _read();
              },
            ),
          ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: Text(l10n.copyIntro(_server.name), style: theme.textTheme.bodySmall)),
        if (_error != null)
          ListTile(
            leading: const Icon(Icons.error_outline),
            title: Text(actionErrorText(l10n, _error!)),
            trailing: IconButton(tooltip: l10n.retry, icon: const Icon(Icons.refresh), onPressed: _read),
          ),
        if (o == null && _error == null) const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
        if (o != null) ...[
          header(l10n.copyChannels),
          if (!o.owner) note(l10n.copyOwnerOnly) else if (o.channels.isEmpty) note(l10n.copyNoChannels),
          for (final c in o.channels)
            CheckboxListTile(
              value: _channels.contains(c.id),
              title: Text(c.name),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (v) => toggle(_channels, c.id, v ?? false),
            ),
          header(l10n.copyContacts),
          note(l10n.copyContactsHint),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _find,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchContacts),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ]),
      SliverList.builder(
        itemCount: contacts.length,
        itemBuilder: (_, i) {
          final c = contacts[i];
          return CheckboxListTile(
            value: _contacts.contains(c.publicKey),
            title: Text(contactLabel(c)),
            subtitle: o!.onRadio.contains(c.publicKey) ? Text(l10n.copyPathsOnly) : null,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) => toggle(_contacts, c.publicKey, v ?? false),
          );
        },
      ),
    ]);
  }

  static String _why(AppLocalizations l10n, CopyOutcome x) {
    if (x.error == CopyOutcome.notTried) return l10n.copyNotTried;
    final text = channelErrorText(l10n, ActionFailed(x.error!, maybeDone: x.maybeDone));
    return x.partly ? l10n.copyPartly(text) : text;
  }

  Widget _result(AppLocalizations l10n, List<CopyOutcome> out) {
    final done = out.where((x) => x.error == null).length;
    return ListView(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Text(l10n.copyDone(done, out.length), style: Theme.of(context).textTheme.titleMedium),
      ),
      for (final x in out)
        if (x.error != null)
          ListTile(
            leading: Icon(x.error == CopyOutcome.notTried ? Icons.remove_circle_outline : Icons.error_outline),
            title: Text(x.name),
            subtitle: Text(_why(l10n, x)),
          ),
      Padding(padding: const EdgeInsets.all(16), child: OutlinedButton(onPressed: _read, child: Text(l10n.copyAgain))),
    ]);
  }
}
