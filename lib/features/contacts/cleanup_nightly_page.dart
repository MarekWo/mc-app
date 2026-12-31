// The server's nightly contact cleanup (T30): on or off, the hour, and its
// own filters, stored only with Save. Owners, feature
// `contacts.cleanup.nightly`.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import 'cleanup_filters.dart';

class CleanupNightlyPage extends ConsumerStatefulWidget {
  const CleanupNightlyPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<CleanupNightlyPage> createState() => _CleanupNightlyPageState();
}

class _CleanupNightlyPageState extends ConsumerState<CleanupNightlyPage> {
  CleanupNightly? _stored;
  Object? _error;
  bool _busy = false;
  bool _on = false;
  int _hour = 1;
  CleanupInput _input = const CleanupInput(CleanupScope.device, CleanupFilters());

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _show(CleanupNightly s) {
    _stored = s;
    _on = s.enabled;
    _hour = s.hour;
    _input = CleanupInput(s.scope, s.filters);
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final s = await b.cleanupNightly();
      if (mounted) setState(() => _show(s));
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_on &&
        !await confirm(
            context,
            l10n.cleanupNightlyConfirmTitle,
            [
              l10n.cleanupNightlyConfirmBody(_hourText(_hour)),
              switch (_input.scope) {
                CleanupScope.device => l10n.cleanupConfirmDevice,
                CleanupScope.cache => l10n.cleanupConfirmCache,
                CleanupScope.all => l10n.cleanupConfirmAll,
              },
            ].join('\n\n'),
            l10n.save)) {
      return;
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    await runAction(context, () async {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final s = await b.setCleanupNightly(enabled: _on, hour: _hour, scope: _input.scope, filters: _input.filters);
      if (mounted) setState(() => _show(s));
    }, done: l10n.messageSettingsSaved);
    if (mounted) setState(() => _busy = false);
  }

  static String _hourText(int h) => '${h.toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final s = _stored;
    final error = _error;
    // The server's rule: not on without the age.
    final needsDays = _on && !_input.bad && _input.filters.notHeardDays == null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cleanupNightly)),
      body: SafeArea(
        child: s == null
            ? error == null
                ? const Center(child: CircularProgressIndicator())
                : ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(actionErrorText(l10n, error)),
                    trailing: TextButton(onPressed: _load, child: Text(l10n.retry)),
                  )
            : Column(children: [
                Expanded(
                  child: ListView(children: [
                    if (s.paused)
                      ListTile(
                        key: const Key('nightly-paused'),
                        leading: Icon(Icons.pause_circle_outline, color: scheme.error),
                        title: Text(l10n.cleanupNightlyPaused),
                      ),
                    SwitchListTile(
                      key: const Key('nightly-on'),
                      title: Row(children: [
                        Flexible(child: Text(l10n.cleanupNightlyOn)),
                        InfoHint(l10n.cleanupNightlyInfo),
                      ]),
                      value: _on,
                      onChanged: _busy ? null : (v) => setState(() => _on = v),
                    ),
                    ListTile(
                      title: Text(l10n.cleanupNightlyHour),
                      subtitle: s.timezone == null ? null : Text(s.timezone!),
                      trailing: DropdownButton<int>(
                        key: const Key('nightly-hour'),
                        value: _hour,
                        onChanged: _busy ? null : (v) => setState(() => _hour = v ?? _hour),
                        items: [
                          for (var h = 0; h < 24; h++) DropdownMenuItem(value: h, child: Text(_hourText(h))),
                        ],
                      ),
                    ),
                    CleanupFilterFields(initial: _input, nightly: true, onChanged: (v) => setState(() => _input = v)),
                  ]),
                ),
                if (needsDays)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(l10n.cleanupNightlyNeedsDays, style: TextStyle(color: scheme.error)),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('nightly-save'),
                      onPressed: _busy || _input.bad || needsDays ? null : _save,
                      child: Text(l10n.save),
                    ),
                  ),
                ),
              ]),
      ),
    );
  }
}
