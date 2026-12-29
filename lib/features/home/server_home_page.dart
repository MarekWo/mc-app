import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart' show Cap;
import '../../l10n/app_localizations.dart';
import '../contacts/contacts_page.dart';
import '../conversations/conversations_page.dart';
import '../direct/ui/new_nodes.dart';
import '../map/map_page.dart';
import '../radio/radio_tab.dart';
import '../rooms/rooms_page.dart';

/// One server or radio: chats, contacts, map and rooms as tabs. A tab is built when
/// it is first shown and kept afterwards.
class ServerHomePage extends ConsumerStatefulWidget {
  const ServerHomePage({super.key, required this.serverId, this.initialTab = 0});

  final String serverId;
  final int initialTab;

  static const chats = 0, contacts = 1, map = 2, rooms = 3, radio = 4;

  @override
  ConsumerState<ServerHomePage> createState() => _ServerHomePageState();
}

class _ServerHomePageState extends ConsumerState<ServerHomePage> {
  late int _tab = widget.initialTab;
  late final _built = <int>{widget.initialTab};

  Widget _page(int i) => switch (i) {
        ServerHomePage.chats => ConversationsPage(serverId: widget.serverId),
        ServerHomePage.contacts => ContactsPage(serverId: widget.serverId),
        ServerHomePage.map => MapPage(serverId: widget.serverId),
        ServerHomePage.rooms => RoomsPage(serverId: widget.serverId),
        _ => RadioTab(serverId: widget.serverId),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lacksRooms = capabilitiesNow(ref, widget.serverId).lacks(Cap.rooms);
    // The tabs shown; the bar counts these, the stack all of them.
    final tabs = [for (var i = 0; i < 5; i++) if (i != ServerHomePage.rooms || !lacksRooms) i];
    final shown = tabs.contains(_tab) ? _tab : ServerHomePage.chats;
    return NewNodesAsker(
      deviceId: widget.serverId,
      child: Scaffold(
        body: IndexedStack(
          index: shown,
          children: [
            for (var i = 0; i < 5; i++)
              if (!_built.contains(i) && i != shown)
                const SizedBox.shrink()
              else if (i == ServerHomePage.map)
                // Behind another tab it rests: nobody looks, so no position is read.
                TickerMode(enabled: i == shown, child: _page(i))
              else
                _page(i),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tabs.indexOf(shown),
          onDestinationSelected: (i) => setState(() {
            _tab = tabs[i];
            _built.add(_tab);
          }),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.chat_outlined), selectedIcon: const Icon(Icons.chat), label: l10n.tabChats),
            NavigationDestination(icon: const Icon(Icons.people_outline), selectedIcon: const Icon(Icons.people), label: l10n.tabContacts),
            NavigationDestination(icon: const Icon(Icons.map_outlined), selectedIcon: const Icon(Icons.map), label: l10n.tabMap),
            if (!lacksRooms)
              NavigationDestination(icon: const Icon(Icons.forum_outlined), selectedIcon: const Icon(Icons.forum), label: l10n.tabRooms),
            NavigationDestination(icon: const Icon(Icons.router_outlined), selectedIcon: const Icon(Icons.router), label: l10n.tabRadio),
          ],
        ),
      ),
    );
  }
}
