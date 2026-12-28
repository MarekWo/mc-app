import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/login_drafts.dart';
import '../common/ui_helpers.dart';
import '../contacts/add_contact.dart' show disposeLater;
import '../conversations/messages_page.dart';
import 'room_settings_page.dart';

/// Room servers on the radio: their session, login and logout. Posts are a
/// conversation (MessagesPage).
class RoomsPage extends ConsumerStatefulWidget {
  const RoomsPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<RoomsPage> createState() => _RoomsPageState();
}

/// Those in [all] with [query] in the name or at the start of the key. Logged in
/// first, then favourites, each by name: a radio can know many rooms.
List<RoomInfo> roomsToShow(List<RoomInfo> all, {String query = '', Set<String> favourites = const {}}) {
  final q = query.trim().toLowerCase();
  int rank(RoomInfo r) => r.loggedIn ? 0 : (favourites.contains(r.publicKey) ? 1 : 2);
  return [
    for (final r in all)
      if (q.isEmpty || r.name.toLowerCase().contains(q) || r.publicKey.toLowerCase().startsWith(q)) r,
  ]..sort((a, b) {
      final d = rank(a) - rank(b);
      return d != 0 ? d : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
}

class _RoomsPageState extends ConsumerState<RoomsPage> {
  final _search = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final serverId = widget.serverId;
    final l10n = AppLocalizations.of(context);
    final rooms = ref.watch(roomsProvider(serverId));
    final owner = ref.watch(roleProvider(serverId)).value == DeviceRole.owner;
    final convs = ref.watch(conversationsProvider(serverId)).value ?? const <ConversationSummary>[];
    final radio = isRadioNow(ref, serverId);
    final unread = {for (final c in convs) c.id: c.unreadCount};
    final contacts = ref.watch(contactsProvider(serverId)).value ?? const <Contact>[];
    final favourites = {for (final c in contacts) if (c.favourite) c.publicKey};
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _search,
                autofocus: true,
                decoration: InputDecoration(hintText: l10n.searchRooms, border: InputBorder.none),
                onChanged: (_) => setState(() {}),
              )
            : Text(l10n.tabRooms),
        actions: [
          IconButton(
            tooltip: l10n.searchRooms,
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              _search.clear();
            }),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(roomsProvider(serverId)),
        child: rooms.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            ListTile(
              title: Text(actionErrorText(l10n, e)),
              trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.invalidate(roomsProvider(serverId))),
            ),
          ]),
          data: (all) {
            final list = roomsToShow(all, query: _search.text, favourites: favourites);
            if (list.isEmpty) {
              return ListView(children: [
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(all.isEmpty ? l10n.noRooms : l10n.searchNoResults, textAlign: TextAlign.center),
                ),
              ]);
            }
            return ListView(children: [
              for (final r in list)
                ListTile(
                  leading: Icon(Icons.forum, color: r.loggedIn && !r.stale ? Theme.of(context).colorScheme.primary : null),
                  title: Text(r.name),
                  subtitle: Text(roomStateText(l10n, r, radio: radio)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    if ((unread[r.conversationId] ?? 0) > 0) Badge(label: Text('${unread[r.conversationId]}')),
                    if (owner)
                      IconButton(
                        tooltip: l10n.roomSettings,
                        icon: Icon(r.muted ? Icons.notifications_off_outlined : Icons.tune),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => RoomSettingsPage(serverId: serverId, publicKey: r.publicKey),
                        )),
                      ),
                    if (owner)
                      r.loggedIn && !r.stale
                          ? TextButton(onPressed: () => roomLogout(context, ref, serverId, r), child: Text(l10n.logout))
                          : TextButton(onPressed: () => roomLogin(context, ref, serverId, r), child: Text(l10n.login)),
                  ]),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => MessagesPage(serverId: serverId, conversationId: r.conversationId),
                  )),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

/// Asks first.
Future<void> roomLogout(BuildContext context, WidgetRef ref, String serverId, RoomInfo r) async {
  final l10n = AppLocalizations.of(context);
  final container = ProviderScope.containerOf(context);
  final body = ref.read(deviceProvider(serverId)) != null ? l10n.logoutBodyRadio : l10n.logoutBody;
  if (!await confirm(context, l10n.logoutTitle(r.name), body, l10n.logout)) return;
  final b = await ref.read(backendProvider(serverId).future);
  if (!context.mounted) return;
  await runAction(context, () => b.logoutRoom(r.publicKey), done: l10n.loggedOut);
  container.invalidate(roomsProvider(serverId));
}

/// [radio]: over a radio of the phone's own, no server.
String roomStateText(AppLocalizations l10n, RoomInfo r, {bool radio = false}) {
  if (!r.loggedIn) return l10n.roomNotLoggedIn;
  final role = switch (r.role) {
    'admin' => l10n.roleAdmin,
    'read_write' => l10n.roleReadWrite,
    'read_only' => l10n.roleReadOnly,
    'guest' => l10n.roleGuest,
    _ => '',
  };
  final base = l10n.roomLoggedIn(role);
  if (r.stale) return '$base · ${radio ? l10n.roomStaleRadio : l10n.roomStale}';
  return r.lastHeard == null ? base : '$base · ${l10n.roomHeard(agoText(l10n, r.lastHeard))}';
}

/// The login dialog. With a server the password goes there only (never stored on
/// the phone), and "save" asks it to keep it for re-logins. With a radio of the
/// phone's own "save" keeps it in the phone's secure storage. After a try that
/// failed it comes filled in ([LoginDrafts]).
Future<void> roomLogin(BuildContext context, WidgetRef ref, String serverId, RoomInfo r) async {
  final l10n = AppLocalizations.of(context);
  final radio = ref.read(deviceProvider(serverId)) != null;
  final drafts = ref.read(loginDraftsProvider);
  final last = drafts.of(serverId, r.publicKey);
  final pass = TextEditingController(text: last?.password);
  var save = last?.save ?? false;
  var useSaved = r.hasPassword && (last?.useSaved ?? true);
  var hide = true;
  final go = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        title: Text(l10n.loginTitle(r.name)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (r.hasPassword)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(radio ? l10n.useSavedPasswordRadio : l10n.useSavedPassword),
                value: useSaved,
                onChanged: (v) => set(() => useSaved = v ?? false),
              ),
            if (!useSaved) ...[
              TextField(
                controller: pass,
                obscureText: hide,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: l10n.roomPassword,
                  helperText: radio ? l10n.roomPasswordHintRadio : l10n.roomPasswordHint,
                  helperMaxLines: 3,
                  suffixIcon: IconButton(
                    icon: Icon(hide ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => set(() => hide = !hide),
                  ),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(radio ? l10n.savePasswordOnPhone : l10n.savePasswordOnServer),
                value: save,
                onChanged: (v) => set(() => save = v ?? false),
              ),
            ],
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.login)),
        ],
      ),
    ),
  );
  final draft = LoginDraft(password: pass.text, save: save, useSaved: useSaved);
  disposeLater(pass);
  if (go != true || !context.mounted) return;
  drafts.keep(serverId, r.publicKey, draft);
  // The login can take a minute: the page may be gone by then.
  final container = ProviderScope.containerOf(context);
  final b = await ref.read(backendProvider(serverId).future);
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(content: Text(l10n.loggingIn), duration: const Duration(seconds: 30)));
  try {
    final asWished = await b.loginRoom(r.publicKey, useSaved ? null : draft.password, save: save && !useSaved);
    drafts.worked(serverId, r.publicKey, draft);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(asWished ? l10n.loggedIn : l10n.loginNotSaved)));
  } catch (e) {
    messenger.hideCurrentSnackBar();
    final text = e is ActionFailed && (e.code == 'RadioTimeout' || e.code == 'radio_timeout') ? l10n.loginTimeout : actionErrorText(l10n, e);
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }
  container.invalidate(roomsProvider(serverId));
}
