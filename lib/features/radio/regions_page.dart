// The regions a radio of the phone's own can send into: the app's list, with
// what each is used for. Which one a channel uses is set on the channel's
// page, the radio's default on "My radio".
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../channels/channel_info_page.dart' show askRegionName;
import '../common/ui_helpers.dart';
import '../direct/settings_library.dart';
import '../direct/ui/library_page.dart';
import 'radio_providers.dart';

class RegionsPage extends ConsumerWidget {
  const RegionsPage({super.key, required this.deviceId});
  final String deviceId;

  Future<void> _change(BuildContext context, Future<void> Function(MeshBackend b) work, {String? done}) async {
    final container = ProviderScope.containerOf(context);
    await runAction(context, () async => work(await container.read(backendProvider(deviceId).future)), done: done);
    container.invalidate(regionsProvider(deviceId));
  }

  Future<void> _add(BuildContext context) async {
    final name = await askRegionName(context);
    if (name == null || name.isEmpty || !context.mounted) return;
    await _change(context, (b) => b.addRegion(name));
  }

  Future<void> _delete(BuildContext context, RegionInfo r) async {
    final l10n = AppLocalizations.of(context);
    // Said at once, not after a question.
    final why = r.usedBy.isNotEmpty
        ? l10n.errRegionInUse
        : r.isDefault
            ? l10n.errRegionDefault
            : r.fromServer
                ? l10n.errRegionFromServer
                : null;
    if (why != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(why)));
      return;
    }
    if (!await confirm(context, l10n.regionDeleteTitle(r.name), l10n.regionDeleteBody, l10n.delete) || !context.mounted) return;
    await _change(context, (b) => b.deleteRegion(r.id), done: l10n.regionDeleted(r.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final source = (ref.watch(librarySourcesProvider).value ?? const {})[LibraryKind.regions];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.libraryRegions)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.regionAdd,
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
      body: ref.watch(regionsProvider(deviceId)).when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ListTile(leading: const Icon(Icons.error_outline), title: Text(actionErrorText(l10n, e))),
            data: (list) => ListView(padding: listPadding(context, const EdgeInsets.only(bottom: 88)), children: [
              Padding(padding: const EdgeInsets.all(16), child: Text(l10n.regionsIntro, style: small)),
              if (source != null) LibrarySourceNote(deviceId: deviceId, kind: LibraryKind.regions, source: source),
              if (list.isEmpty)
                Padding(padding: const EdgeInsets.all(16), child: Text(l10n.regionListEmptyRadio, textAlign: TextAlign.center)),
              for (final r in list)
                ListTile(
                  leading: const Icon(Icons.public),
                  title: Text(r.name),
                  subtitle: switch ([
                    if (r.isDefault) l10n.regionIsDefault,
                    if (r.usedBy.isNotEmpty) l10n.regionUsedBy(r.usedBy.join(', ')),
                    if (r.fromServer) l10n.regionFromServer,
                  ]) {
                    [] => null,
                    final facts => Text(facts.join('\n')),
                  },
                  trailing: IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, r),
                  ),
                ),
            ]),
          ),
    );
  }
}
