// Settings of the phone's radios that can come from a paired server: for each
// kind the user's own, or a copy kept up to date. And the way to the one-time
// copy of channels and contacts.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../core/backend/mesh_backend.dart' show ActionFailed;
import '../../../l10n/app_localizations.dart';
import '../../common/ui_helpers.dart';
import '../../servers/server_config.dart';
import '../settings_library.dart';
import 'copy_page.dart';
import 'take_contacts_page.dart';

String _kindText(AppLocalizations l10n, LibraryKind k) => switch (k) {
      LibraryKind.analyzers => l10n.analyzersTitle,
      LibraryKind.profiles => l10n.notifyProfilesTitle,
      LibraryKind.regions => l10n.libraryRegions,
      LibraryKind.brokers => l10n.observerBrokers,
    };

String _when(BuildContext context, int at) =>
    DateFormat.yMd(Localizations.localeOf(context).toLanguageTag()).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(at * 1000));

/// Servers that can be asked now.
List<ServerConfig> _usable(WidgetRef ref) =>
    [for (final s in ref.watch(configProvider).value?.servers ?? const <ServerConfig>[]) if (s.active) s];

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key, required this.deviceId});
  final String deviceId;

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() work, {String? done}) async {
    setState(() => _busy = true);
    await runAction(context, work, done: done);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pick(LibraryKind kind, LibrarySource? now, List<ServerConfig> servers) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showDialog<Object>(
      context: context,
      builder: (c) => SimpleDialog(title: Text(_kindText(l10n, kind)), children: [
        RadioGroup<Object>(
          groupValue: now?.serverId ?? _own,
          onChanged: (v) => Navigator.pop(c, v),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            RadioListTile<Object>(value: _own, title: Text(l10n.libraryOwn), subtitle: Text(l10n.libraryOwnHint)),
            for (final s in servers)
              RadioListTile<Object>(value: s.id, title: Text(l10n.libraryFrom(s.name)), subtitle: Text(l10n.libraryFromHint)),
          ]),
        ),
      ]),
    );
    if (picked == null || !mounted) return;
    if (picked == _own) {
      if (now != null) await _run(() async => (await ref.read(settingsLibraryProvider.future)).unlink(kind), done: l10n.saved);
      return;
    }
    final server = servers.where((s) => s.id == picked).firstOrNull;
    if (server == null || server.id == now?.serverId) return;
    late final LibraryData data;
    if (!await runAction(context, () async => data = await (await ref.read(settingsLibraryProvider.future)).load())) return;
    // Regions are only added; another server's analyzers and the one a phone
    // starts with are nobody's loss. Channels name the profiles they use.
    final replaces = switch (kind) {
      LibraryKind.analyzers => now == null && !data.hasFirstAnalyzersOnly,
      LibraryKind.profiles => data.profiles.isNotEmpty,
      LibraryKind.regions => false,
      LibraryKind.brokers => now == null && data.brokers.isNotEmpty,
    };
    if (!mounted) return;
    if (replaces &&
        !await confirm(
            context,
            l10n.libraryReplaceTitle,
            switch (kind) {
              LibraryKind.profiles => l10n.libraryReplaceProfiles(server.name),
              LibraryKind.brokers => l10n.libraryReplaceBrokers(server.name),
              _ => l10n.libraryReplaceAnalyzers(server.name),
            },
            l10n.libraryReplaceOk)) {
      return;
    }
    if (!mounted) return;
    await _run(() async => (await ref.read(librarySyncProvider.future)).link(kind, server), done: l10n.saved);
  }

  static const _own = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final sources = ref.watch(librarySourcesProvider).value ?? const <LibraryKind, LibrarySource>{};
    final servers = _usable(ref);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.libraryTitle),
        actions: [
          if (sources.isNotEmpty)
            IconButton(
              tooltip: l10n.libraryRefresh,
              icon: const Icon(Icons.refresh),
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                        final ok = await (await ref.read(librarySyncProvider.future)).refresh(force: true);
                        if (!ok) throw const ActionFailed('library_stale');
                      }, done: l10n.libraryRefreshed),
            ),
        ],
      ),
      body: ListView(children: [
        if (_busy) const LinearProgressIndicator(),
        Padding(padding: const EdgeInsets.all(16), child: Text(l10n.libraryIntro, style: small)),
        for (final kind in LibraryKind.values)
          ListTile(
            leading: Icon(switch (kind) {
              LibraryKind.analyzers => Icons.analytics_outlined,
              LibraryKind.profiles => Icons.filter_alt_outlined,
              LibraryKind.regions => Icons.public,
              LibraryKind.brokers => Icons.cloud_upload_outlined,
            }),
            title: Text(_kindText(l10n, kind)),
            subtitle: Text(switch (sources[kind]) {
              null => l10n.libraryOwn,
              final s => [
                  l10n.libraryFrom(s.serverName),
                  l10n.libraryAsOf(_when(context, s.at)),
                  if (!servers.any((x) => x.id == s.serverId)) l10n.libraryNotAsked,
                ].join('\n'),
            }),
            trailing: const Icon(Icons.edit_outlined),
            enabled: !_busy && (servers.isNotEmpty || sources[kind] != null),
            onTap: () => _pick(kind, sources[kind], servers),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.drive_file_move_outlined),
          title: Text(l10n.copyTitle),
          subtitle: Text(l10n.copySubtitle),
          trailing: const Icon(Icons.chevron_right),
          enabled: !_busy && servers.isNotEmpty,
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => CopyPage(deviceId: widget.deviceId, servers: servers))),
        ),
        ListTile(
          leading: const Icon(Icons.contacts_outlined),
          title: Text(l10n.takeTitle),
          subtitle: Text(l10n.takeSubtitle),
          trailing: const Icon(Icons.chevron_right),
          enabled: !_busy && servers.isNotEmpty,
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => TakeContactsPage(deviceId: widget.deviceId, servers: servers))),
        ),
        if (servers.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l10n.libraryNoServer, style: small)),
      ]),
    );
  }
}

/// On the list of a kind that comes from a server: from which, and the way back
/// to a list of the user's own.
class LibrarySourceNote extends ConsumerWidget {
  const LibrarySourceNote({super.key, required this.deviceId, required this.kind, required this.source});
  final String deviceId;
  final LibraryKind kind;
  final LibrarySource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ListTile(
          leading: const Icon(Icons.cloud_download_outlined),
          title: Text(l10n.libraryFrom(source.serverName)),
          subtitle: Text('${l10n.libraryAsOf(_when(context, source.at))}\n'
              '${switch (kind) {
                LibraryKind.regions => l10n.libraryRegionsNote,
                LibraryKind.brokers => l10n.libraryBrokersNote,
                _ => l10n.libraryReadOnly,
              }}'),
        ),
        OverflowBar(alignment: MainAxisAlignment.end, children: [
          TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => LibraryPage(deviceId: deviceId))),
            child: Text(l10n.librarySourceChange),
          ),
          TextButton(
            // Nothing is lost: the copy stays, as the user's own.
            onPressed: () => runAction(
                context, () async => (await ref.read(settingsLibraryProvider.future)).unlink(kind),
                done: l10n.libraryNowOwn),
            child: Text(l10n.libraryMakeOwn),
          ),
        ]),
      ]),
    );
  }
}
