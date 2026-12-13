// Testing week 2026-12 (T2-T5): mark all as read, swipe actions on the chats
// and contacts lists, swipe between chats.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/conversations/chat_list_actions.dart';
import 'package:mc_app/features/contacts/contacts_page.dart';
import 'package:mc_app/features/conversations/conversations_page.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend;

ConversationSummary conv(String id, ConversationKind kind, String name, {int unread = 0, int? ts = 100}) =>
    ConversationSummary(
      id: id,
      kind: kind,
      name: name,
      unreadCount: unread,
      attentionCount: 0,
      muted: false,
      favorite: false,
      lastTs: ts,
    );

class ListBackend extends FakeBackend {
  ListBackend(this.chats, {super.myRole});
  List<ConversationSummary> chats;
  final read = <(String, int)>[];
  final failFor = <String>{};

  /// Later lists (a message moved a chat up, ...).
  final more = StreamController<List<ConversationSummary>>.broadcast();
  @override
  Stream<List<ConversationSummary>> watchConversations() async* {
    yield chats;
    yield* more.stream;
  }
  @override
  Future<RadioStatsInfo?> radioStats({bool fresh = false}) async => null;
  @override
  Future<WebUiSupport> webUiSupport() async => WebUiSupport.none;
  @override
  Future<void> markReadAt(String conversationId, int ts) async {
    if (failFor.contains(conversationId)) throw const ActionFailed('offline');
    read.add((conversationId, ts));
  }

  final deleted = <String>[];
  @override
  Future<ChannelInfo> channelInfo(String conversationId) async => ChannelInfo(
      id: 'n0', conversationId: conversationId, name: conversationId == 'c:pub' ? 'Public' : '#krakow',
      isPublic: conversationId == 'c:pub');
  @override
  Future<bool> deleteChannel(String conversationId) async {
    deleted.add(conversationId);
    return true;
  }
}

final rptKey = 'a' * 64;
final aliceKey = 'b' * 64;
final cachedKey = 'c' * 64;
final ignoredKey = 'd' * 64;
final blockedKey = 'e' * 64;

class ContactsBackend extends ListBackend {
  ContactsBackend({super.myRole}) : super(const []) {
    contacts.addAll([
      Contact(publicKey: rptKey, name: 'Hill rpt', type: NodeType.repeater, onDevice: true, lat: 50, lon: 20, lastSeen: 30),
      Contact(publicKey: aliceKey, name: 'Alice', type: NodeType.chat, onDevice: true, conversationId: 'd:$aliceKey', lastSeen: 20),
      Contact(publicKey: cachedKey, name: 'Far node', type: NodeType.chat, lastSeen: 10),
      Contact(publicKey: ignoredKey, name: 'Quiet node', type: NodeType.chat, ignored: true, lastSeen: 9),
      Contact(publicKey: blockedKey, name: 'Spam node', type: NodeType.chat, blocked: true, lastSeen: 8),
    ]);
  }
  final storage = <String>[];
  final moreContacts = StreamController<List<Contact>>.broadcast();
  int pings = 0;

  @override
  Stream<List<Contact>> watchContacts() async* {
    yield contacts;
    yield* moreContacts.stream;
  }

  @override
  Future<MeshOp<PingResult>> ping(String publicKey) async {
    pings++;
    throw const ActionFailed('offline');
  }

  @override
  Future<List<PendingContact>> pendingContacts() async => const [];
  @override
  Future<void> moveToCache(String publicKey) async => storage.add('cache $publicKey');
  @override
  Future<void> pushToRadio(String publicKey) async => storage.add('radio $publicKey');
  @override
  Future<void> setContactState(String publicKey, {bool? protected, bool? ignored, bool? blocked}) async =>
      storage.add('state $publicKey ignored=$ignored blocked=$blocked');
}

final l10n = AppLocalizationsEn();

late Directory dir;

Future<void> pumpPage(WidgetTester tester, MeshBackend b, Widget home) async {
  // A known server: the chats list's menu needs one.
  await tester.runAsync(() => ConfigStore(dir).save(const AppConfig(
      servers: [ServerConfig(id: 's1', name: 'Home', baseUrl: 'http://mc.test', role: 'owner')])));
  final container = ProviderContainer(overrides: [
    appDirProvider.overrideWith((ref) async => dir),
    secretStoreProvider.overrideWithValue(MemorySecretStore()),
    wrapperOffersProvider.overrideWith((ref) async => const <WrapperServer>[]),
    backendProvider.overrideWith((ref, id) async => b),
  ]);
  addTearDown(container.dispose);
  // Load the config store in the real zone: file I/O never ends in fake async.
  await tester.runAsync(() => container.read(configProvider.future));
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: McApp.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  ));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pumpAndSettle();
}

void main() {
  // The conversation screen tells the (absent) notification service which
  // chat is on screen.
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('flutter_foreground_task/methods'), (_) async => null);

  setUp(() => dir = Directory.systemTemp.createTempSync('mcapp_gestures'));
  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows: a handle may still be open.
    }
  });

  final chats = [
    conv('c:pub', ConversationKind.channel, 'Public', unread: 3, ts: 500),
    conv('c:krk', ConversationKind.channel, '#krakow', ts: 400),
    conv('d:aa', ConversationKind.direct, 'Alice', unread: 1, ts: 300),
    conv('d:bb', ConversationKind.direct, 'Bob', unread: 2, ts: null),
  ];

  group('T3 chats list swipe', () {
    Future<void> swipe(WidgetTester tester, String name, double dx) async {
      await tester.drag(find.text(name), Offset(dx, 0));
      await tester.pumpAndSettle();
    }

    testWidgets('right marks read at once; nothing for a read chat', (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await swipe(tester, 'Alice', 300);
      expect(b.read, [('d:aa', 300)]);
      await swipe(tester, '#krakow', 300);
      expect(b.read.length, 1);
      // A short drag fires nothing.
      await swipe(tester, 'Public', 40);
      expect(b.read.length, 1);
      // The row is back in place and still opens the chat on a tap.
      expect(tester.getTopLeft(find.text('Alice')).dx, lessThan(100));
    });

    testWidgets('left deletes a channel after the confirmation (owner)', (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await swipe(tester, '#krakow', -300);
      expect(find.text(l10n.channelDeleteTitle('#krakow')), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(b.deleted, isEmpty);
      await swipe(tester, '#krakow', -300);
      await tester.tap(find.widgetWithText(FilledButton, l10n.delete));
      await tester.pumpAndSettle();
      expect(b.deleted, ['c:krk']);
      expect(find.text(l10n.channelDeleted('#krakow')), findsOneWidget);
    });

    testWidgets('the delete still goes through when the list moves under the dialog', (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await swipe(tester, '#krakow', -300);
      expect(find.text(l10n.channelDeleteTitle('#krakow')), findsOneWidget);
      // A message in Bob's chat: it goes first, every row moves.
      b.more.add([conv('d:bb', ConversationKind.direct, 'Bob', unread: 3, ts: 900), ...chats.take(3)]);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, l10n.delete));
      await tester.pumpAndSettle();
      expect(b.deleted, ['c:krk']);
    });

    testWidgets('left: the Public channel is refused, a direct chat has none', (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await swipe(tester, 'Public', -300);
      expect(find.text(l10n.channelPublicNoDelete), findsOneWidget);
      expect(find.text(l10n.channelDeleteTitle('Public')), findsNothing);
      await swipe(tester, 'Alice', -300);
      expect(find.byType(AlertDialog), findsNothing);
      expect(b.deleted, isEmpty);
    });

    testWidgets('a viewer cannot delete by swipe', (tester) async {
      final b = ListBackend(chats, myRole: DeviceRole.viewer);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await swipe(tester, '#krakow', -300);
      expect(find.byType(AlertDialog), findsNothing);
      await swipe(tester, 'Public', 300);
      expect(b.read.single.$1, 'c:pub');
    });
  });

  group('T4 contacts list swipe', () {
    // An open row is covered (its tap closes it): no hit warning.
    Future<void> swipe(WidgetTester tester, String name, double dx) async {
      await tester.drag(find.text(name), Offset(dx, 0), warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    List<String> buttons(WidgetTester tester) => [
          for (final k in ['swipe-dm', 'swipe-map', 'swipe-admin', 'swipe-ping'])
            if (find.byKey(ValueKey(k)).hitTestable().evaluate().isNotEmpty) k,
        ];

    testWidgets('right moves between the radio and the cache (owner)', (tester) async {
      final b = ContactsBackend();
      await pumpPage(tester, b, const ContactsPage(serverId: 's1'));
      await swipe(tester, 'Alice', 300);
      expect(b.storage, ['cache $aliceKey']);
      expect(find.text(l10n.movedToCache), findsOneWidget);
      await swipe(tester, 'Far node', 300);
      expect(b.storage.last, 'radio $cachedKey');
    });

    testWidgets('putting an ignored contact on the radio unignores it; a blocked one asks first', (tester) async {
      final b = ContactsBackend();
      await pumpPage(tester, b, const ContactsPage(serverId: 's1'));
      await swipe(tester, 'Quiet node', 300);
      expect(b.storage, ['state $ignoredKey ignored=false blocked=null', 'radio $ignoredKey']);
      expect(find.text(l10n.pushedToRadioCleared), findsOneWidget);
      b.storage.clear();
      await swipe(tester, 'Spam node', 300);
      expect(find.text(l10n.pushUnblockTitle('Spam node')), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(b.storage, isEmpty);
      await swipe(tester, 'Spam node', 300);
      await tester.tap(find.text(l10n.pushUnblockOk));
      await tester.pumpAndSettle();
      expect(b.storage, ['state $blockedKey ignored=null blocked=false', 'radio $blockedKey']);
    });

    testWidgets('left reveals the buttons of the contact type', (tester) async {
      final b = ContactsBackend();
      await pumpPage(tester, b, const ContactsPage(serverId: 's1'));
      await swipe(tester, 'Hill rpt', -300);
      expect(buttons(tester), ['swipe-map', 'swipe-admin', 'swipe-ping']);
      // Another row's swipe closes this one.
      await swipe(tester, 'Alice', -300);
      expect(buttons(tester), ['swipe-dm', 'swipe-ping']);
      // A tap on the open row closes it and opens nothing (the row is
      // covered while open, hence no hit warning).
      await tester.tap(find.text('Alice'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(buttons(tester), isEmpty);
      expect(find.byType(ContactsPage), findsOneWidget);
      expect(tester.getTopLeft(find.text('Alice')).dx, lessThan(100));
      // Ping opens its sheet.
      await swipe(tester, 'Alice', -300);
      await tester.tap(find.byKey(const ValueKey('swipe-ping')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('the ping sheet outlives a re-sort of the list; an open row only closes on a right drag',
        (tester) async {
      final b = ContactsBackend();
      await pumpPage(tester, b, const ContactsPage(serverId: 's1'));
      await swipe(tester, 'Alice', -300);
      // Dragging the open row right closes it and moves nothing.
      await swipe(tester, 'Alice', 400);
      expect(b.storage, isEmpty);
      expect(buttons(tester), isEmpty);
      await swipe(tester, 'Alice', -300);
      await tester.tap(find.byKey(const ValueKey('swipe-ping')));
      await tester.pumpAndSettle();
      expect(b.pings, 1);
      // Alice heard just now: first in the list.
      b.moreContacts.add([
        for (final c in b.contacts)
          c.publicKey == aliceKey
              ? Contact(publicKey: aliceKey, name: 'Alice', type: NodeType.chat, onDevice: true,
                  conversationId: 'd:$aliceKey', lastSeen: 99)
              : c,
      ]);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.opTryAgain));
      await tester.pumpAndSettle();
      expect(b.pings, 2);
    });

    testWidgets('a viewer: no storage swipe, no admin or ping', (tester) async {
      final b = ContactsBackend(myRole: DeviceRole.viewer);
      await pumpPage(tester, b, const ContactsPage(serverId: 's1'));
      await swipe(tester, 'Alice', 300);
      expect(b.storage, isEmpty);
      await swipe(tester, 'Hill rpt', -300);
      expect(buttons(tester), ['swipe-map']);
      await swipe(tester, 'Far node', -300);
      expect(buttons(tester), isEmpty);
    });
  });

  group('T5 swipe between chats', () {
    String title(WidgetTester tester) =>
        (tester.widget<AppBar>(find.byType(AppBar)).title! as Text).data!;

    Future<void> swipe(WidgetTester tester, double dx, {double fromX = 200}) async {
      await tester.dragFrom(Offset(fromX, 300), Offset(dx, 0));
      await tester.pumpAndSettle();
    }

    testWidgets('left opens the next chat of the list, right the previous; back returns to the list',
        (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await tester.tap(find.text('#krakow'));
      await tester.pumpAndSettle();
      expect(title(tester), '#krakow');
      await swipe(tester, -200);
      expect(title(tester), 'Alice');
      await swipe(tester, -200);
      expect(title(tester), 'Bob');
      // The last one: nothing further.
      await swipe(tester, -200);
      expect(title(tester), 'Bob');
      await swipe(tester, 200);
      await swipe(tester, 200);
      await swipe(tester, 200);
      expect(title(tester), 'Public');
      // A short or mostly vertical drag, or one from the screen edge, does nothing.
      await swipe(tester, -40);
      expect(title(tester), 'Public');
      await tester.dragFrom(const Offset(200, 300), const Offset(-120, 150));
      await tester.pumpAndSettle();
      expect(title(tester), 'Public');
      await swipe(tester, -200, fromX: 795);
      expect(title(tester), 'Public');
      // Replaced, not stacked: one back is the list.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(MessagesPage), findsNothing);
      expect(find.byType(ConversationsPage), findsOneWidget);
    });

    testWidgets('follows the filtered list', (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await tester.tap(find.byTooltip(l10n.filterTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, l10n.chatFilterChannels));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Public'));
      await tester.pumpAndSettle();
      await swipe(tester, -200);
      expect(title(tester), '#krakow');
      await swipe(tester, -200);
      expect(title(tester), '#krakow');
    });

    testWidgets('a chat opened elsewhere (notification, search, contact) has no swipe', (tester) async {
      await pumpPage(tester, ListBackend(chats), const MessagesPage(serverId: 's1', conversationId: 'c:pub'));
      await swipe(tester, -200);
      expect(title(tester), 'Public');
    });
  });

  group('T2 mark all as read', () {
    test('targets: the unread chats shown; the marker goes to the newest message', () {
      expect(unreadChats(chats).map((c) => c.id), ['c:pub', 'd:aa', 'd:bb']);
      expect(readTarget(chats[0]), 500);
      expect(readTarget(chats[3], now: DateTime.fromMillisecondsSinceEpoch(9000 * 1000)), 9000);
    });

    Future<void> openMenuItem(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.chatsMarkAllRead));
      await tester.pumpAndSettle();
    }

    testWidgets('asks first, then marks every unread chat the list shows', (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await openMenuItem(tester);
      expect(find.text(l10n.chatsMarkAllReadBody(3)), findsOneWidget);
      // Cancel: nothing is sent.
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(b.read, isEmpty);
      await openMenuItem(tester);
      await tester.tap(find.widgetWithText(FilledButton, l10n.chatMarkRead));
      await tester.pumpAndSettle();
      expect(b.read.map((r) => r.$1), ['c:pub', 'd:aa', 'd:bb']);
      expect(b.read.first.$2, 500);
      expect(find.text(l10n.chatsMarkedRead(3)), findsOneWidget);
    });

    testWidgets('follows the filter', (tester) async {
      final b = ListBackend(chats);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await tester.tap(find.byTooltip(l10n.filterTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, l10n.chatFilterDirect));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await openMenuItem(tester);
      await tester.tap(find.widgetWithText(FilledButton, l10n.chatMarkRead));
      await tester.pumpAndSettle();
      expect(b.read.map((r) => r.$1), ['d:aa', 'd:bb']);
    });

    testWidgets('nothing unread: says so, asks nothing', (tester) async {
      final b = ListBackend([conv('c:krk', ConversationKind.channel, '#krakow')]);
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await openMenuItem(tester);
      expect(find.text(l10n.chatsNothingUnread), findsOneWidget);
      expect(find.text(l10n.chatsMarkAllReadTitle), findsNothing);
    });

    testWidgets('failures are reported, the rest still marked', (tester) async {
      final b = ListBackend(chats)..failFor.add('d:aa');
      await pumpPage(tester, b, const ConversationsPage(serverId: 's1'));
      await openMenuItem(tester);
      await tester.tap(find.widgetWithText(FilledButton, l10n.chatMarkRead));
      await tester.pumpAndSettle();
      expect(b.read.map((r) => r.$1), ['c:pub', 'd:bb']);
      expect(find.textContaining('1 of 3'), findsOneWidget);
    });
  });
}
