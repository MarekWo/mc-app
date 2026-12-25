// Who is blocked on the server (GET /blocklist): sender names and contacts,
// each with an unblock for owners. Their messages come back with the next
// sync (the sync engine re-reads the conversations an unblock brings back).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';

class BlockedPage extends ConsumerStatefulWidget {
  const BlockedPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<BlockedPage> createState() => _BlockedPageState();
}

class _BlockedPageState extends ConsumerState<BlockedPage> {
  BlockedList? _list;
  Object? _error;
  bool _loading = true;

  /// Names or keys being unblocked (their button waits).
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final list = await b.blocklist();
      if (mounted) setState(() => _list = list);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _unblock(String id, String name, Future<void> Function(MeshBackend b) call) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirm(context, l10n.unblockTitle(name), l10n.unblockBody(name), l10n.unblock);
    if (!ok || !mounted) return;
    setState(() => _busy.add(id));
    final pending = ref.read(backendProvider(widget.serverId).future);
    final done = await runAction(context, () async => call(await pending), done: l10n.unblocked(name));
    if (!mounted) return;
    setState(() => _busy.remove(id));
    if (done) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final owner = ref.watch(roleProvider(widget.serverId)).value == DeviceRole.owner;
    final small = Theme.of(context).textTheme.bodySmall;
    final list = _list;
    final locale = Localizations.localeOf(context).toLanguageTag();
    Widget? button(String id, String name, Future<void> Function(MeshBackend b) call) => !owner
        ? null
        : _busy.contains(id)
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : TextButton(onPressed: () => _unblock(id, name, call), child: Text(l10n.unblock));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockedTitle)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(children: [
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          if (_error != null)
            MaterialBanner(
              content: Text(actionErrorText(l10n, _error!)),
              actions: [TextButton(onPressed: _load, child: Text(l10n.retry))],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(isRadioNow(ref, widget.serverId) ? l10n.blockedHintRadio : l10n.blockedHint, style: small),
          ),
          if (list != null && list.isEmpty)
            Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(l10n.blockedNone))),
          if (list != null && list.contacts.isNotEmpty) ...[
            _Header(l10n.blockedContacts),
            for (final c in list.contacts)
              ListTile(
                leading: const Icon(Icons.person_off_outlined),
                title: Text(c.name),
                subtitle: Text(c.publicKey.length > 12 ? '${c.publicKey.substring(0, 12)}…' : c.publicKey),
                trailing: button('k:${c.publicKey}', c.name,
                    (b) => b.setContactState(c.publicKey, blocked: false)),
              ),
          ],
          if (list != null && list.names.isNotEmpty) ...[
            _Header(l10n.blockedNames),
            for (final n in list.names)
              ListTile(
                leading: const Icon(Icons.block),
                title: Text(n.name),
                subtitle: n.since == null
                    ? null
                    : Text(l10n.blockedSince(DateFormat.yMd(locale)
                        .add_Hm()
                        .format(DateTime.fromMillisecondsSinceEpoch(n.since! * 1000)))),
                trailing: button('n:${n.name}', n.name, (b) => b.unblockName(n.name)),
              ),
          ],
        ]),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}
