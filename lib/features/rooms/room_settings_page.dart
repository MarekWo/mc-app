// A room server's switches on the server (stage 4.8, owner): mute, auto
// login, what viewers may do, the saved password (PATCH /rooms/{key}). For a radio
// of the phone's own the phone keeps them, and there are no viewers.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/add_contact.dart' show disposeLater;
import '../contacts/contact_details_page.dart' show askDeleteContact;
import 'rooms_page.dart' show roomStateText;

final roomProvider = FutureProvider.autoDispose.family<RoomInfo, (String, String)>((ref, key) async {
  final backend = await ref.watch(backendProvider(key.$1).future);
  return backend.room(key.$2);
});

class RoomSettingsPage extends ConsumerStatefulWidget {
  const RoomSettingsPage({super.key, required this.serverId, required this.publicKey});
  final String serverId;
  final String publicKey;

  @override
  ConsumerState<RoomSettingsPage> createState() => _RoomSettingsPageState();
}

class _RoomSettingsPageState extends ConsumerState<RoomSettingsPage> {
  bool _busy = false;

  (String, String) get _key => (widget.serverId, widget.publicKey);

  Future<void> _update({bool? autoLogin, bool? muted, RoomViewers? viewers, String? password, String? done}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await runAction(
        context,
        () async => (await ref.read(backendProvider(widget.serverId).future))
            .updateRoom(widget.publicKey, autoLogin: autoLogin, muted: muted, viewers: viewers, password: password),
        done: done,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    ref.invalidate(roomProvider(_key));
    ref.invalidate(roomsProvider(widget.serverId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final room = ref.watch(roomProvider(_key));
    final radio = isRadioNow(ref, widget.serverId);
    return Scaffold(
      appBar: AppBar(title: Text(room.value?.name ?? l10n.roomSettings)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(roomProvider(_key).future),
        child: room.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            ListTile(leading: const Icon(Icons.error_outline), title: Text(actionErrorText(l10n, e))),
          ]),
          data: (r) => ListView(children: [
            ListTile(
              leading: const Icon(Icons.forum),
              title: Text(r.name),
              subtitle: Text(roomStateText(l10n, r, radio: radio)),
            ),
            if (_busy) const LinearProgressIndicator(),
            const Divider(),
            SwitchListTile(
              secondary: Icon(r.muted ? Icons.notifications_off_outlined : Icons.notifications_active_outlined),
              title: Text(l10n.roomMute),
              subtitle: Text(radio ? l10n.roomMuteHintRadio : l10n.roomMuteHint),
              value: r.muted,
              onChanged: _busy ? null : (v) => _update(muted: v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.autorenew),
              title: Text(l10n.roomAutoLogin),
              subtitle: Text(!r.hasPassword
                  ? l10n.roomAutoLoginNeedsPassword
                  : (radio ? l10n.roomAutoLoginHintRadio : l10n.roomAutoLoginHint)),
              value: r.autoLogin && r.hasPassword,
              // It logs in again only with a saved password.
              onChanged: _busy || !r.hasPassword ? null : (v) => _update(autoLogin: v),
            ),
            ListTile(
              leading: const Icon(Icons.key_outlined),
              title: Text(l10n.roomSavedPassword),
              subtitle: Text(!r.hasPassword
                  ? l10n.roomPasswordNone
                  : (radio ? l10n.roomPasswordSavedRadio : l10n.roomPasswordSaved)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (r.hasPassword)
                  TextButton(onPressed: _busy ? null : () => _forget(r), child: Text(l10n.roomPasswordForget)),
                TextButton(
                  onPressed: _busy ? null : () => _setPassword(r),
                  child: Text(r.hasPassword ? l10n.roomPasswordChange : l10n.roomPasswordSet),
                ),
              ]),
            ),
            if (!radio) ...[
              const Divider(),
              Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(l10n.roomViewers, style: Theme.of(context).textTheme.titleSmall),
              ),
              RadioGroup<RoomViewers>(
                groupValue: r.viewers,
                onChanged: (v) {
                  if (!_busy && v != null && v != r.viewers) _update(viewers: v);
                },
                child: Column(children: [
                  RadioListTile(value: RoomViewers.hidden, title: Text(l10n.roomViewersHidden), enabled: !_busy),
                  RadioListTile(value: RoomViewers.read, title: Text(l10n.roomViewersRead), enabled: !_busy),
                  RadioListTile(
                    value: RoomViewers.post,
                    title: Text(l10n.roomViewersPost),
                    subtitle: Text(l10n.roomViewersPostHint),
                    enabled: !_busy,
                  ),
                ]),
              ),
            ],
            const Divider(),
            ListTile(
              key: const Key('room-delete'),
              leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
              title: Text(l10n.deleteContact, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              enabled: !_busy,
              onTap: () => _delete(r),
            ),
          ]),
        ),
      ),
    );
  }

  /// The same as from its card in the contacts. Off the radio it is no room here.
  Future<void> _delete(RoomInfo r) async {
    final container = ProviderScope.containerOf(context);
    final radio = ref.read(deviceProvider(widget.serverId)) != null;
    final b = await ref.read(backendProvider(widget.serverId).future);
    if (!mounted) return;
    final gone = await askDeleteContact(context, b, widget.publicKey, r.name, onDevice: true, radio: radio);
    if (gone == null) return;
    container.invalidate(roomsProvider(widget.serverId));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _forget(RoomInfo r) async {
    final l10n = AppLocalizations.of(context);
    final forget = ref.read(deviceProvider(widget.serverId)) != null ? l10n.roomPasswordForgetBodyRadio : l10n.roomPasswordForgetBody;
    final body = r.autoLogin ? '$forget ${l10n.roomPasswordForgetAuto}' : forget;
    if (!await confirm(context, l10n.roomPasswordForgetTitle(r.name), body, l10n.roomPasswordForget)) return;
    await _update(password: '', done: l10n.roomPasswordForgotten);
  }

  /// With a server the password goes there only, never into the phone's storage.
  Future<void> _setPassword(RoomInfo r) async {
    final l10n = AppLocalizations.of(context);
    final radio = ref.read(deviceProvider(widget.serverId)) != null;
    final pass = TextEditingController();
    var hide = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(l10n.roomSavedPassword),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: pass,
              obscureText: hide,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              maxLength: 64,
              decoration: InputDecoration(
                labelText: l10n.roomPassword,
                helperText: radio ? l10n.roomPasswordSaveHintRadio : l10n.roomPasswordSaveHint,
                helperMaxLines: 3,
                suffixIcon: IconButton(
                  icon: Icon(hide ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => set(() => hide = !hide),
                ),
              ),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.save)),
          ],
        ),
      ),
    );
    final value = pass.text;
    disposeLater(pass);
    if (ok != true || value.isEmpty || !mounted) return;
    await _update(password: value, done: l10n.roomPasswordStored);
  }
}
