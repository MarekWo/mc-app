// Packet analyzer services (API revision 10, feature analyzers.write): the
// links under channel messages. Owners add, change, switch off, star and
// delete them; viewers see the enabled ones. For a radio the list is the phone's.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../direct/settings_library.dart';
import '../direct/ui/library_page.dart';

final analyzerListProvider = FutureProvider.autoDispose.family<List<AnalyzerInfo>, String>((ref, serverId) async {
  // Also when a copy from a server is refreshed.
  if (ref.watch(deviceProvider(serverId)) != null) ref.watch(librarySourcesProvider);
  final backend = await ref.watch(backendProvider(serverId).future);
  return backend.analyzerList();
});

/// The app's words for a revision 10 validation error ([ActionFailed.reason]);
/// null when the reason is not known here (show the server's message).
String? settingsReasonText(AppLocalizations l10n, String? reason) => switch (reason) {
      'required' => l10n.fieldRequired,
      'invalid' || 'invalid_type' => l10n.fieldInvalid,
      'out_of_range' => l10n.fieldOutOfRange,
      'taken' => l10n.fieldNameTaken,
      'unknown' => l10n.observerPresetUnknown,
      'duplicate' => l10n.observerDuplicate,
      'invalid_scheme' => l10n.analyzerUrlScheme,
      'missing_placeholder' => l10n.analyzerUrlPlaceholder(analyzerPlaceholder),
      _ => null,
    };

/// A failed settings write for a snack bar: the field's problem in the app's
/// words, else the server's message, else the usual error text.
String settingsErrorText(AppLocalizations l10n, Object e) {
  if (e is ActionFailed) {
    final known = settingsReasonText(l10n, e.reason);
    if (known != null) return e.field == null ? known : '${e.field}: $known';
    if (e.code == 'invalid_request' && e.message != null) return e.message!;
  }
  return actionErrorText(l10n, e);
}

class AnalyzersPage extends ConsumerWidget {
  const AnalyzersPage({super.key, required this.serverId});
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(analyzerListProvider(serverId));
    final radio = isRadioNow(ref, serverId);
    final source = radio ? (ref.watch(librarySourcesProvider).value ?? const {})[LibraryKind.analyzers] : null;
    // A copy of a server's list is only read here.
    final owner = source == null && ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyzersTitle)),
      floatingActionButton: owner
          ? FloatingActionButton(
              tooltip: l10n.analyzerAdd,
              onPressed: () => _edit(context, null),
              child: const Icon(Icons.add),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(analyzerListProvider(serverId).future),
        child: list.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            ListTile(leading: const Icon(Icons.error_outline), title: Text(actionErrorText(l10n, e))),
          ]),
          data: (items) => ListView(padding: listPadding(context, const EdgeInsets.only(bottom: 88)), children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.analyzersIntro(analyzerPlaceholder), style: theme.textTheme.bodySmall),
            ),
            if (source != null) LibrarySourceNote(deviceId: serverId, kind: LibraryKind.analyzers, source: source),
            if (items.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text(l10n.analyzersEmpty, textAlign: TextAlign.center)),
            for (final a in items)
              ListTile(
                leading: IconButton(
                  tooltip: a.isDefault ? l10n.analyzerClearDefault : l10n.analyzerSetDefault,
                  icon: Icon(a.isDefault ? Icons.star : Icons.star_border,
                      color: a.isDefault ? Colors.amber.shade700 : null),
                  onPressed: owner ? () => _setDefault(context, ref, a.isDefault ? null : a.id) : null,
                ),
                title: Text(
                  a.name,
                  style: a.isDisabled
                      ? TextStyle(color: theme.disabledColor, decoration: TextDecoration.lineThrough)
                      : null,
                ),
                subtitle: Text(
                  [if (a.isDisabled) l10n.analyzerOff, a.urlTemplate].join('\n'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                isThreeLine: a.isDisabled,
                trailing: owner
                    ? Switch(
                        value: !a.isDisabled,
                        onChanged: (on) => _setEnabled(context, ref, a, on),
                      )
                    : null,
                onTap: owner ? () => _edit(context, a) : null,
              ),
            if (source == null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(owner ? l10n.analyzersTip : l10n.analyzersViewerHint, style: theme.textTheme.bodySmall),
              ),
          ]),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, AnalyzerInfo? a) async {
    final container = ProviderScope.containerOf(context);
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AnalyzerEditPage(serverId: serverId, analyzer: a)),
    );
    if (changed == true) container.invalidate(analyzerListProvider(serverId));
  }

  Future<void> _setDefault(BuildContext context, WidgetRef ref, int? id) async {
    final container = ProviderScope.containerOf(context);
    final backend = await container.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    await _run(context, () => backend.setDefaultAnalyzer(id));
    container.invalidate(analyzerListProvider(serverId));
  }

  Future<void> _setEnabled(BuildContext context, WidgetRef ref, AnalyzerInfo a, bool on) async {
    final container = ProviderScope.containerOf(context);
    final backend = await container.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    await _run(context, () => backend.updateAnalyzer(a.id, disabled: !on));
    container.invalidate(analyzerListProvider(serverId));
  }
}

Future<bool> _run(BuildContext context, Future<void> Function() action, {String? done}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(settingsErrorText(l10n, e))));
    return false;
  }
}

/// Adds or changes an analyzer (owner). Pops true when something changed.
class AnalyzerEditPage extends ConsumerStatefulWidget {
  const AnalyzerEditPage({super.key, required this.serverId, this.analyzer});
  final String serverId;
  final AnalyzerInfo? analyzer;

  @override
  ConsumerState<AnalyzerEditPage> createState() => _AnalyzerEditPageState();
}

class _AnalyzerEditPageState extends ConsumerState<AnalyzerEditPage> {
  late final _name = TextEditingController(text: widget.analyzer?.name ?? '');
  late final _url = TextEditingController(text: widget.analyzer?.urlTemplate ?? '');
  late bool _enabled = !(widget.analyzer?.isDisabled ?? false);
  bool _busy = false;
  bool _tried = false;

  /// Field errors the server gave for the last save.
  final _serverErrors = <String, String>{};

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    super.dispose();
  }

  String? _nameError(AppLocalizations l10n) =>
      _serverErrors['name'] ?? (_tried && _name.text.trim().isEmpty ? l10n.fieldRequired : null);

  String? _urlError(AppLocalizations l10n) {
    final s = _serverErrors['url_template'];
    if (s != null) return s;
    if (!_tried) return null;
    return settingsReasonText(l10n, analyzerUrlProblem(_url.text));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _tried = true;
      _serverErrors.clear();
    });
    if (_nameError(l10n) != null || _urlError(l10n) != null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final a = widget.analyzer;
      if (a == null) {
        await b.createAnalyzer(name: _name.text, urlTemplate: _url.text, disabled: !_enabled);
      } else {
        await b.updateAnalyzer(a.id, name: _name.text, urlTemplate: _url.text, disabled: !_enabled);
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.saved)));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      final field = e is ActionFailed ? e.field : null;
      final text = e is ActionFailed ? settingsReasonText(l10n, e.reason) : null;
      if (field != null && text != null && (field == 'name' || field == 'url_template')) {
        setState(() => _serverErrors[field] = text);
      } else {
        messenger.showSnackBar(SnackBar(content: Text(settingsErrorText(l10n, e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final a = widget.analyzer!;
    final body = ref.read(deviceProvider(widget.serverId)) != null ? l10n.analyzerDeleteBodyRadio : l10n.analyzerDeleteBody;
    if (!await confirm(context, l10n.analyzerDeleteTitle(a.name), body, l10n.delete)) return;
    if (!mounted) return;
    final b = await ref.read(backendProvider(widget.serverId).future);
    if (!mounted) return;
    final ok = await _run(context, () => b.deleteAnalyzer(a.id), done: l10n.analyzerDeleted(a.name));
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = widget.analyzer != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? l10n.analyzerEdit : l10n.analyzerAdd),
        actions: [
          if (editing)
            IconButton(tooltip: l10n.delete, icon: const Icon(Icons.delete_outline), onPressed: _busy ? null : _delete),
        ],
      ),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        TextField(
          controller: _name,
          maxLength: 60,
          decoration: InputDecoration(labelText: l10n.analyzerName, hintText: l10n.analyzerNameHint, errorText: _nameError(l10n)),
          onChanged: (_) => setState(() => _serverErrors.remove('name')),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _url,
          keyboardType: TextInputType.url,
          autocorrect: false,
          minLines: 1,
          maxLines: 3,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          decoration: InputDecoration(
            labelText: l10n.analyzerUrl,
            hintText: 'https://analyzer.example.com/#/packets/$analyzerPlaceholder',
            helperText: l10n.analyzerUrlHint(analyzerPlaceholder),
            helperMaxLines: 2,
            errorText: _urlError(l10n),
            errorMaxLines: 2,
          ),
          onChanged: (_) => setState(() => _serverErrors.remove('url_template')),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.analyzerEnabled),
          subtitle: Text(l10n.analyzerEnabledHint),
          value: _enabled,
          onChanged: (v) => setState(() => _enabled = v),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_outlined),
          label: Text(l10n.save),
          onPressed: _busy ? null : _save,
        ),
      ]),
    );
  }
}
