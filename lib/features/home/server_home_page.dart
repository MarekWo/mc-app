import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../contacts/contacts_page.dart';
import '../conversations/conversations_page.dart';
import '../map/map_page.dart';
import '../radio/radio_tab.dart';
import '../rooms/rooms_page.dart';

/// One server: chats, contacts, map and rooms as tabs. A tab is built when
/// it is first shown and kept afterwards.
class ServerHomePage extends StatefulWidget {
  const ServerHomePage({super.key, required this.serverId, this.initialTab = 0});

  final String serverId;
  final int initialTab;

  static const chats = 0, contacts = 1, map = 2, rooms = 3, radio = 4;

  @override
  State<ServerHomePage> createState() => _ServerHomePageState();
}

class _ServerHomePageState extends State<ServerHomePage> {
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
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          for (var i = 0; i < 5; i++) _built.contains(i) ? _page(i) : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() {
          _tab = i;
          _built.add(i);
        }),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.chat_outlined), selectedIcon: const Icon(Icons.chat), label: l10n.tabChats),
          NavigationDestination(icon: const Icon(Icons.people_outline), selectedIcon: const Icon(Icons.people), label: l10n.tabContacts),
          NavigationDestination(icon: const Icon(Icons.map_outlined), selectedIcon: const Icon(Icons.map), label: l10n.tabMap),
          NavigationDestination(icon: const Icon(Icons.forum_outlined), selectedIcon: const Icon(Icons.forum), label: l10n.tabRooms),
          NavigationDestination(icon: const Icon(Icons.router_outlined), selectedIcon: const Icon(Icons.router), label: l10n.tabRadio),
        ],
      ),
    );
  }
}
