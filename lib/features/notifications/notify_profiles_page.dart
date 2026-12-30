// Notification profiles and per-channel notification mode (stage 4.8).
//
// With a server, the server decides which message alerts
// (app/domain/notify_rules.py: the unread badges, the web UI and the notify
// frames this app shows all come from there). For a radio the app decides
// (notify_rules.dart) and the profiles are the phone's. This file only edits
// the settings.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../direct/settings_library.dart';
import '../direct/ui/library_page.dart';

final notifyProfilesProvider = FutureProvider.autoDispose.family<List<NotifyProfile>, String>((ref, serverId) async {
  // Also when a copy from a server is refreshed.
  if (ref.watch(deviceProvider(serverId)) != null) ref.watch(librarySourcesProvider);
  final backend = await ref.watch(backendProvider(serverId).future);
  return backend.notifyProfiles();
});

/// "Mention, text "x" (any)" for a list row.
String notifyProfileSummary(AppLocalizations l10n, NotifyProfile p) {
  final parts = [
    for (final r in p.rules)
      switch (r.type) {
        NotifyRuleType.mention => l10n.notifyRuleMentionShort,
        NotifyRuleType.text => l10n.notifyRuleTextShort(r.value ?? ''),
        NotifyRuleType.sender => l10n.notifyRuleSenderShort(r.value ?? ''),
      },
  ];
  final join = p.matchAll ? l10n.notifyJoinAll : l10n.notifyJoinAny;
  return parts.join(join);
}

/// What a channel's notification mode reads as.
String channelNotifyText(AppLocalizations l10n, ChannelNotify n, List<NotifyProfile>? profiles) {
  switch (n.mode) {
    case ChannelNotifyMode.all:
      return l10n.notifyModeAll;
    case ChannelNotifyMode.muted:
      return l10n.notifyModeMuted;
    case ChannelNotifyMode.anyProfile:
      return l10n.notifyModeAnyProfile;
    case ChannelNotifyMode.profile:
      final p = profiles?.where((p) => p.id == n.profileId).firstOrNull;
      // A profile id that does not resolve alerts for everything (server).
      if (profiles != null && p == null) return l10n.notifyModeAll;
      return l10n.notifyModeProfile(p?.name ?? '…');
  }
}

IconData channelNotifyIcon(ChannelNotify n) => switch (n.mode) {
      ChannelNotifyMode.all => Icons.notifications_active_outlined,
      ChannelNotifyMode.muted => Icons.notifications_off_outlined,
      ChannelNotifyMode.profile || ChannelNotifyMode.anyProfile => Icons.filter_alt_outlined,
    };

/// The "Notifications" row of a channel page: owners change it, viewers read it.
class ChannelNotifyTile extends ConsumerWidget {
  const ChannelNotifyTile({super.key, required this.serverId, required this.conversationId});
  final String serverId;
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final conv = ref.watch(conversationProvider((serverId, conversationId)));
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final profiles = capabilitiesNow(ref, serverId).lacks(Cap.notifyProfiles)
        ? null
        : ref.watch(notifyProfilesProvider(serverId)).value;
    final n = conv?.notify ?? const ChannelNotify.all();
    return ListTile(
      leading: Icon(channelNotifyIcon(n)),
      title: Text(l10n.notifyChannelTitle),
      subtitle: Text(conv == null ? '' : channelNotifyText(l10n, n, profiles)),
      trailing: owner ? const Icon(Icons.edit_outlined) : null,
      onTap: owner && conv != null ? () => pickChannelNotify(context, ref, serverId, conversationId) : null,
    );
  }
}

/// Lets the owner choose every message / a profile / muted for a channel.
Future<void> pickChannelNotify(BuildContext context, WidgetRef ref, String serverId, String conversationId) async {
  final l10n = AppLocalizations.of(context);
  final container = ProviderScope.containerOf(context);
  final current = ref.read(conversationProvider((serverId, conversationId)))?.notify ?? const ChannelNotify.all();
  final picked = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    builder: (c) => _NotifySheet(serverId: serverId, current: current),
  );
  if (!context.mounted) return;
  if (picked == _manage) {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NotifyProfilesPage(serverId: serverId)));
    return;
  }
  if (picked is! ChannelNotify || picked == current) return;
  final backend = await container.read(backendProvider(serverId).future);
  if (!context.mounted) return;
  await runAction(context, () => backend.setChannelNotify(conversationId, picked), done: l10n.notifySaved);
}

const _manage = 'manage';

class _NotifySheet extends ConsumerWidget {
  const _NotifySheet({required this.serverId, required this.current});
  final String serverId;
  final ChannelNotify current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profiles =
        capabilitiesNow(ref, serverId).lacks(Cap.notifyProfiles) ? null : ref.watch(notifyProfilesProvider(serverId));
    // A server says so itself; one that cannot be asked now does not offer it.
    final any = capabilitiesNow(ref, serverId).has(Cap.anyNotifyProfile) ||
        (ref.watch(capabilitiesProvider(serverId)).value?.has(Cap.anyNotifyProfile) ?? false);
    Widget option(ChannelNotify n, String title, String? subtitle) => RadioListTile<ChannelNotify>(
          value: n,
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis),
        );
    return SafeArea(
      child: SingleChildScrollView(
        child: RadioGroup<ChannelNotify>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(context, v),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(l10n.notifyChannelTitle, style: Theme.of(context).textTheme.titleMedium),
            ),
            option(const ChannelNotify.all(), l10n.notifyModeAll, l10n.notifyModeAllHint),
            ...?profiles?.when(
              loading: () => [const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator())],
              error: (e, _) => [ListTile(leading: const Icon(Icons.error_outline), title: Text(actionErrorText(l10n, e)))],
              data: (list) => [
                // With one profile it would say the same as that one.
                if (current.mode == ChannelNotifyMode.anyProfile ||
                    list.length > 1 && any)
                  option(const ChannelNotify.anyProfile(), l10n.notifyModeAnyProfile,
                      list.isEmpty ? l10n.notifyModeAnyProfileNone : l10n.notifyModeAnyProfileHint),
                for (final p in list) option(ChannelNotify.profile(p.id), p.name, notifyProfileSummary(l10n, p)),
              ],
            ),
            option(const ChannelNotify.muted(), l10n.notifyModeMuted, l10n.notifyModeMutedHint),
            if (profiles != null) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.tune),
                title: Text(l10n.notifyProfilesManage),
                onTap: () => Navigator.pop(context, _manage),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// The server's notification profiles: owners add, change and delete them;
/// viewers see them.
class NotifyProfilesPage extends ConsumerWidget {
  const NotifyProfilesPage({super.key, required this.serverId});
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profiles = ref.watch(notifyProfilesProvider(serverId));
    final radio = isRadioNow(ref, serverId);
    final source = radio ? (ref.watch(librarySourcesProvider).value ?? const {})[LibraryKind.profiles] : null;
    // A copy of a server's profiles is only read here.
    final owner = source == null && ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final convs = ref.watch(conversationsProvider(serverId)).value ?? const <ConversationSummary>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notifyProfilesTitle)),
      floatingActionButton: owner && (profiles.value?.length ?? notifyProfilesMax) < notifyProfilesMax
          ? FloatingActionButton(
              tooltip: l10n.notifyProfileAdd,
              onPressed: () => _edit(context, ref, null),
              child: const Icon(Icons.add),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(notifyProfilesProvider(serverId).future),
        child: profiles.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            ListTile(leading: const Icon(Icons.error_outline), title: Text(actionErrorText(l10n, e))),
          ]),
          data: (list) => ListView(padding: listPadding(context, const EdgeInsets.only(bottom: 88)), children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(radio ? l10n.notifyProfilesIntroRadio : l10n.notifyProfilesIntro, style: Theme.of(context).textTheme.bodySmall),
            ),
            if (source != null) LibrarySourceNote(deviceId: serverId, kind: LibraryKind.profiles, source: source),
            if (list.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text(l10n.notifyProfilesEmpty, textAlign: TextAlign.center)),
            for (final p in list)
              ListTile(
                leading: const Icon(Icons.filter_alt_outlined),
                title: Text(p.name),
                subtitle: Text([
                  notifyProfileSummary(l10n, p),
                  if (p.hasUnknownRules) radio ? l10n.notifyProfileUnknownRulesRadio : l10n.notifyProfileUnknownRules,
                  if (_usedBy(convs, p.id) case final n when n > 0) l10n.notifyProfileUsedBy(n),
                ].join('\n')),
                isThreeLine: _usedBy(convs, p.id) > 0,
                trailing: owner
                    ? IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(context, ref, p, _usedBy(convs, p.id), radio: radio),
                      )
                    : null,
                // Rules of a kind this app does not know would be lost on save.
                onTap: owner && !p.hasUnknownRules ? () => _edit(context, ref, p) : null,
              ),
            if (!owner && source == null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.notifyProfilesViewerHint, style: Theme.of(context).textTheme.bodySmall),
              ),
          ]),
        ),
      ),
    );
  }

  static int _usedBy(List<ConversationSummary> convs, String id) =>
      convs.where((c) => !c.muted && c.notifyProfile == id).length;

  Future<void> _edit(BuildContext context, WidgetRef ref, NotifyProfile? p) async {
    final container = ProviderScope.containerOf(context);
    final saved = await Navigator.of(context).push<NotifyProfile>(
      MaterialPageRoute(builder: (_) => NotifyProfileEditPage(serverId: serverId, profile: p)),
    );
    if (saved != null) container.invalidate(notifyProfilesProvider(serverId));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, NotifyProfile p, int used, {required bool radio}) async {
    final l10n = AppLocalizations.of(context);
    // Channels of the phone's other radios may use it too.
    final body = radio ? l10n.notifyProfileDeleteBodyRadio : used > 0 ? l10n.notifyProfileDeleteUsed(used) : l10n.notifyProfileDeleteBody;
    if (!await confirm(context, l10n.notifyProfileDeleteTitle(p.name), body, l10n.delete)) return;
    if (!context.mounted) return;
    final container = ProviderScope.containerOf(context);
    final backend = await container.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    final ok = await runAction(context, () => backend.deleteNotifyProfile(p.id), done: l10n.notifyProfileDeleted(p.name));
    if (ok) container.invalidate(notifyProfilesProvider(serverId));
  }
}

/// One rule being edited.
class _RuleDraft {
  _RuleDraft(this.type, String value) : value = TextEditingController(text: value);
  NotifyRuleType type;
  final TextEditingController value;
}

/// Adds or changes a profile (owner). Answers the saved profile.
class NotifyProfileEditPage extends ConsumerStatefulWidget {
  const NotifyProfileEditPage({super.key, required this.serverId, this.profile});
  final String serverId;
  final NotifyProfile? profile;

  @override
  ConsumerState<NotifyProfileEditPage> createState() => _NotifyProfileEditPageState();
}

class _NotifyProfileEditPageState extends ConsumerState<NotifyProfileEditPage> {
  late final _name = TextEditingController(text: widget.profile?.name ?? '');
  late bool _all = widget.profile?.matchAll ?? false;
  late final List<_RuleDraft> _rules = [
    for (final r in widget.profile?.rules ?? const [NotifyRule(NotifyRuleType.mention)])
      _RuleDraft(r.type, r.value ?? ''),
  ];
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    for (final r in _rules) {
      r.value.dispose();
    }
    super.dispose();
  }

  /// What is wrong, or null (the server's checks, said before sending).
  String? _problem(AppLocalizations l10n) {
    final name = _name.text.trim();
    if (name.isEmpty) return l10n.notifyProfileNameMissing;
    if (name.length > notifyProfileNameMax) return l10n.notifyProfileNameTooLong(notifyProfileNameMax);
    if (_rules.isEmpty) return l10n.notifyProfileNoRules;
    for (final r in _rules) {
      if (r.type == NotifyRuleType.mention) continue;
      final v = r.value.text.trim();
      if (v.isEmpty) return l10n.notifyRuleValueMissing;
      if (v.length > notifyRuleValueMax) return l10n.notifyRuleValueTooLong(notifyRuleValueMax);
    }
    return null;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final problem = _problem(l10n);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final draft = NotifyProfile(
      id: widget.profile?.id ?? '',
      name: _name.text.trim(),
      matchAll: _all,
      rules: [
        for (final r in _rules) NotifyRule(r.type, r.type == NotifyRuleType.mention ? null : r.value.text.trim()),
      ],
    );
    try {
      final backend = await ref.read(backendProvider(widget.serverId).future);
      final saved = await backend.saveNotifyProfile(draft, id: widget.profile?.id);
      if (mounted) Navigator.pop(context, saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = switch (e) {
          ActionFailed(code: 'profile_exists') => l10n.notifyProfileExists,
          ActionFailed(code: 'too_many_profiles') => ref.read(deviceProvider(widget.serverId)) != null
              ? l10n.notifyProfilesTooManyRadio(notifyProfilesMax)
              : l10n.notifyProfilesTooMany(notifyProfilesMax),
          ActionFailed(code: 'invalid_request', :final message?) => l10n.errInvalidRequest(message),
          _ => actionErrorText(l10n, e),
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile == null ? l10n.notifyProfileAdd : l10n.notifyProfileEdit),
        actions: [
          TextButton(onPressed: _saving ? null : _save, child: Text(l10n.save)),
        ],
      ),
      body: ListView(padding: listPadding(context, const EdgeInsets.all(16)), children: [
        TextField(
          controller: _name,
          maxLength: notifyProfileNameMax,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.notifyProfileName, hintText: l10n.notifyProfileNameHint),
        ),
        const SizedBox(height: 8),
        Text(l10n.notifyProfileMatch, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(l10n.notifyMatchAny)),
            ButtonSegment(value: true, label: Text(l10n.notifyMatchAll)),
          ],
          selected: {_all},
          onSelectionChanged: (s) => setState(() => _all = s.first),
        ),
        const SizedBox(height: 16),
        Text(l10n.notifyProfileRules, style: Theme.of(context).textTheme.titleSmall),
        for (var i = 0; i < _rules.length; i++) _ruleRow(l10n, i),
        if (_rules.length < notifyRulesMax)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _rules.add(_RuleDraft(NotifyRuleType.text, ''))),
              icon: const Icon(Icons.add),
              label: Text(l10n.notifyRuleAdd),
            ),
          ),
        const SizedBox(height: 8),
        Text(l10n.notifyProfileHelp, style: Theme.of(context).textTheme.bodySmall),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (_saving) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
      ]),
    );
  }

  Widget _ruleRow(AppLocalizations l10n, int i) {
    final r = _rules[i];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DropdownButton<NotifyRuleType>(
          value: r.type,
          onChanged: (t) => setState(() => r.type = t ?? r.type),
          items: [
            DropdownMenuItem(value: NotifyRuleType.mention, child: Text(l10n.notifyRuleMention)),
            DropdownMenuItem(value: NotifyRuleType.text, child: Text(l10n.notifyRuleText)),
            DropdownMenuItem(value: NotifyRuleType.sender, child: Text(l10n.notifyRuleSender)),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: r.type == NotifyRuleType.mention
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(l10n.notifyRuleMentionHint, style: Theme.of(context).textTheme.bodySmall),
                )
              : TextField(
                  controller: r.value,
                  maxLength: notifyRuleValueMax,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: r.type == NotifyRuleType.text ? l10n.notifyRuleTextHint : l10n.notifyRuleSenderHint,
                    counterText: '',
                  ),
                ),
        ),
        IconButton(
          tooltip: l10n.notifyRuleRemove,
          icon: const Icon(Icons.close),
          onPressed: _rules.length > 1
              ? () => setState(() {
                    final gone = _rules.removeAt(i);
                    WidgetsBinding.instance.addPostFrameCallback((_) => gone.value.dispose());
                  })
              : null,
        ),
      ]),
    );
  }
}
