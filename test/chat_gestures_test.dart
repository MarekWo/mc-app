// Testing week 2026-12 (T2-T5): mark all as read, swipe actions on the chats
// and contacts lists, swipe between chats.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/conversations/chat_list_actions.dart';
import 'package:mc_app/features/conversations/conversations_page.dart';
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

  @override
  Stream<List<ConversationSummary>> watchConversations() => Stream.value(chats);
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
