import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/swipe_tile.dart';
import '../common/ui_helpers.dart';
import '../radio/probe_pages.dart' show showPingSheet;
import '../webui/open_web_ui.dart';
import '../webui/web_links.dart';
import 'add_contact.dart';
import 'blocked_page.dart';
import 'cleanup_page.dart';
import 'contact_details_page.dart';
import 'contact_filter_sheet.dart';
import 'pending_page.dart';

/// Where a contact lives: on the radio, only in the server's cache, or both.
enum ContactPlace { all, radio, cache }

/// What the contacts list shows (search, type, favourites, place).
class ContactFilter {
  const ContactFilter({
    this.query = '',
    this.type,
    this.favouritesOnly = false,
    this.place = ContactPlace.all,
  });

  final String query;
  final NodeType? type;
  final bool favouritesOnly;
  final ContactPlace place;

  /// Anything but the search narrows the list.
  bool get active => type != null || favouritesOnly || place != ContactPlace.all;

  bool matches(Contact c) {
    if (c.pending) return false;
    if (type != null && c.type != type) return false;
    if (favouritesOnly && !c.favourite) return false;
    if (place == ContactPlace.radio && !c.onDevice) return false;
    if (place == ContactPlace.cache && c.onDevice) return false;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return c.name.toLowerCase().contains(q) || c.publicKey.startsWith(q);
  }

  /// Favourites first, then the most recently heard.
  List<Contact> apply(List<Contact> all) {
    final out = all.where(matches).toList()
      ..sort((a, b) {
        if (a.favourite != b.favourite) return a.favourite ? -1 : 1;
        return (b.heardAt ?? 0).compareTo(a.heardAt ?? 0);
      });
    return out;
  }

  ContactFilter copyWith({String? query, NodeType? type, bool clearType = false, bool? favouritesOnly, ContactPlace? place}) =>
      ContactFilter(
        query: query ?? this.query,
        type: clearType ? null : (type ?? this.type),
        favouritesOnly: favouritesOnly ?? this.favouritesOnly,
        place: place ?? this.place,
      );
}

class ContactsPage extends ConsumerStatefulWidget {
  const ContactsPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends ConsumerState<ContactsPage> {
  ContactFilter _filter = const ContactFilter();
  bool _searching = false;
  bool _loading = false;
  String? _error;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      await b.refreshContacts();
      ref.invalidate(pendingProvider(widget.serverId));
    } catch (e) {
      if (mounted) setState(() => _error = actionErrorText(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contacts = ref.watch(contactsProvider(widget.serverId));
    final owner = ref.watch(roleProvider(widget.serverId)).value == DeviceRole.owner;
    final hybrid = ref.watch(webUiSupportProvider(widget.serverId)).value?.hybrid ?? false;
    // T30: the app's own screen; else the web page (older server). T31: the
    // menu shows either only to an owner.
    final nativeCleanup =
        ref.watch(capabilitiesProvider(widget.serverId)).value?.has(Cap.contactsCleanup) ?? false;
    final caps = capabilitiesNow(ref, widget.serverId);
    final edit = owner && !caps.lacks(Cap.contactActions);
    final canPending = owner && !caps.lacks(Cap.pendingContacts);
    final pending = canPending ? ref.watch(pendingProvider(widget.serverId)).value : null;
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _search,
                autofocus: true,
                decoration: InputDecoration(hintText: l10n.searchContacts, border: InputBorder.none),
                onChanged: (v) => setState(() => _filter = _filter.copyWith(query: v)),
              )
            : Text(l10n.tabContacts),
        actions: [
          IconButton(
            tooltip: l10n.searchContacts,
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) {
                _search.clear();
                _filter = _filter.copyWith(query: '');
              }
            }),
          ),
          ContactFilterButton(radio: isRadioNow(ref, widget.serverId), filter: _filter, onChanged: (f) => setState(() => _filter = f)),
          if (canPending)
            IconButton(
              tooltip: l10n.pendingTitle,
              icon: Badge(
                isLabelVisible: (pending?.length ?? 0) > 0,
                label: Text('${pending?.length ?? 0}'),
                child: const Icon(Icons.person_add_alt),
              ),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => PendingPage(serverId: widget.serverId),
              )),
            ),
          PopupMenuButton<String>(
            onSelected: (v) => switch (v) {
              'scan' => scanAndAddContact(context, ref, widget.serverId),
              'paste' => pasteAndAddContact(context, ref, widget.serverId),
              'key' => openManualAdd(context, widget.serverId),
              'mine' => shareOwnContact(context, ref, widget.serverId),
              'blocked' => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => BlockedPage(serverId: widget.serverId),
                )),
              'cleanup' when nativeCleanup => openContactCleanup(context, widget.serverId),
              'cleanup' => openWebLink(context, ref, widget.serverId, WebLink.contactCleanup,
                  title: AppLocalizations.of(context).webContactCleanup),
              _ => null,
            },
            itemBuilder: (_) => [
              if (edit) ...[
                _item('scan', Icons.qr_code_scanner, l10n.addByQr),
                _item('paste', Icons.link, l10n.addByLink),
                _item('key', Icons.keyboard, l10n.addByKey),
              ],
              _item('mine', Icons.qr_code, l10n.myContact),
              if (!caps.lacks(Cap.blocking)) _item('blocked', Icons.block, l10n.blockedTitle),
              if (owner && (hybrid || nativeCleanup))
                _item('cleanup', Icons.cleaning_services_outlined, l10n.webContactCleanup),
            ],
          ),
        ],
      ),
      body: Column(children: [
        if (_loading) const LinearProgressIndicator(minHeight: 2),
        if (_error != null)
          MaterialBanner(
            content: Text(_error!),
            actions: [TextButton(onPressed: _refresh, child: Text(l10n.retry))],
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: contacts.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ListView(children: [ListTile(title: Text('$e'))]),
              data: (all) {
                final list = _filter.apply(all);
                if (list.isEmpty) {
                  return ListView(children: [
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(all.isEmpty && _loading ? l10n.loading : l10n.noContacts,
                          textAlign: TextAlign.center),
                    ),
                  ]);
                }
                return ListView.builder(
                  itemCount: list.length + 1,
                  // A row keeps its state (open buttons) when the list re-sorts.
                  findChildIndexCallback: (key) {
                    final i = list.indexWhere((c) => ValueKey(c.publicKey) == key);
                    return i < 0 ? null : i + 1;
                  },
                  itemBuilder: (_, i) => i == 0
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                          child: Text(l10n.contactsCount(list.length, all.where((c) => c.onDevice).length),
                              style: Theme.of(context).textTheme.bodySmall),
                        )
                      : _tile(context, list[i - 1], owner),
                );
              },
            ),
          ),
        ),
      ]),
    );
  }

  /// A row; its swipe flows run on this page's context and ref (a row is
  /// rebuilt or dropped as the list re-sorts, e.g. while the ping runs).
  Widget _tile(BuildContext context, Contact c, bool owner) => ContactTile(
        key: ValueKey(c.publicKey),
        serverId: widget.serverId,
        c: c,
        radio: isRadioNow(ref, widget.serverId),
        onToggleStorage: owner && !lacksNow(ref, widget.serverId, Cap.contactActions)
            ? () => toggleContactStorage(context, ref, widget.serverId, c)
            : null,
        swipeButtons: contactSwipeButtons(context, ref, widget.serverId, c, owner: owner),
      );

  static PopupMenuItem<String> _item(String v, IconData icon, String text) => PopupMenuItem(
        value: v,
        child: ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(text)),
      );
}

/// The buttons a swipe left reveals on a contact (at most 3, by type): chat
/// (companions, rooms), map, repeater admin, ping. The same rules as the
/// contact's page.
List<SwipeAction> contactSwipeButtons(
    BuildContext context, WidgetRef ref, String serverId, Contact c, {required bool owner}) {
  final l10n = AppLocalizations.of(context);
  return [
    if (canDmContact(c))
      SwipeAction(
          key: const ValueKey('swipe-dm'),
          icon: Icons.chat,
          label: l10n.openChat,
          onPressed: () => openContactChat(context, serverId, c)),
    if (c.hasPosition)
      SwipeAction(
          key: const ValueKey('swipe-map'),
          icon: Icons.map,
          label: l10n.showOnMap,
          onPressed: () => openContactOnMap(context, serverId, c)),
    if (canAdminRepeater(c, owner: owner) && !lacksNow(ref, serverId, Cap.repeaters))
      SwipeAction(
          key: const ValueKey('swipe-admin'),
          icon: Icons.cell_tower,
          label: l10n.repeaterManage,
          onPressed: () => openRepeaterAdmin(context, serverId, c)),
    if (canPingContact(c, owner: owner) && !lacksNow(ref, serverId, Cap.probes))
      SwipeAction(
          key: const ValueKey('swipe-ping'),
          icon: Icons.network_ping,
          label: l10n.pingStart,
          onPressed: () => showPingSheet(context, ref, serverId, c)),
  ].take(3).toList();
}

/// Swipe right on a contact: on the radio <-> only in the server's cache.
/// An ignored or blocked contact is unhidden first (see [pushContactToRadio]).
Future<void> toggleContactStorage(BuildContext context, WidgetRef ref, String serverId, Contact c) async {
  final l10n = AppLocalizations.of(context);
  final radio = ref.read(deviceProvider(serverId)) != null;
  if (c.onDevice) {
    await runAction(context, () async {
      final b = await ref.read(backendProvider(serverId).future);
      await b.moveToCache(c.publicKey);
    }, done: radio ? l10n.movedToPhone : l10n.movedToCache);
    return;
  }
  final MeshBackend b;
  try {
    b = await ref.read(backendProvider(serverId).future);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    }
    return;
  }
  if (context.mounted) await pushContactToRadio(context, b, c, radio: radio);
}

class ContactTile extends StatelessWidget {
  const ContactTile(
      {super.key,
      required this.serverId,
      required this.c,
      this.radio = false,
      this.onToggleStorage,
      this.swipeButtons = const []});
  final String serverId;
  final Contact c;

  /// Of a radio of the phone's own, not of a server.
  final bool radio;

  /// Swipe right (the owner's): see [toggleContactStorage].
  final VoidCallback? onToggleStorage;

  /// Revealed by a swipe left: see [contactSwipeButtons].
  final List<SwipeAction> swipeButtons;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // Swipe right: on the radio <-> only in the server's cache (owner);
    // swipe left: the contact's main actions.
    return SwipeTile(
      start: onToggleStorage == null
          ? null
          : SwipeAction(
              icon: !c.onDevice ? Icons.memory : (radio ? Icons.smartphone : Icons.cloud_download_outlined),
              label: c.onDevice ? l10n.moveToCache : l10n.pushToRadio,
              color: c.onDevice ? scheme.tertiary : scheme.primary,
              onPressed: onToggleStorage!,
            ),
      endButtons: swipeButtons,
      child: _tile(context, l10n, scheme),
    );
  }

  Widget _tile(BuildContext context, AppLocalizations l10n, ColorScheme scheme) {
    return ListTile(
      leading: Stack(clipBehavior: Clip.none, children: [
        CircleAvatar(
          backgroundColor: c.onDevice ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          child: Icon(nodeIcon(c.type), color: c.onDevice ? scheme.onPrimaryContainer : scheme.outline),
        ),
        if (c.favourite)
          const Positioned(right: -4, top: -4, child: Icon(Icons.star, size: 16, color: Colors.amber)),
      ]),
      title: Text(c.name.isEmpty ? c.publicKey.substring(0, 12) : c.name,
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: c.blocked ? TextStyle(color: scheme.outline, decoration: TextDecoration.lineThrough) : null),
      subtitle: Text('${agoText(l10n, c.heardAt)} · ${pathText(l10n, c)}',
          maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: c.onDevice ? null : Tooltip(message: radio ? l10n.filterPhone : l10n.filterCache, child: Icon(radio ? Icons.smartphone : Icons.cloud_outlined, color: scheme.outline)),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ContactDetailsPage(serverId: serverId, publicKey: c.publicKey),
      )),
    );
  }
}
