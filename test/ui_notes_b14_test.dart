// beta.14 notes on the chats list: link dot, radio name and battery in the
// status bar, the chat filter, search in chat names and messages at once,
// the in-chat search text, favourite channels.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/channels/channel_info_page.dart';
import 'package:mc_app/features/conversations/chat_filter.dart';
import 'package:mc_app/features/conversations/conversations_page.dart';
import 'package:mc_app/features/search/message_search.dart';
import 'package:mc_app/features/search/search_page.dart';
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/features/sync/remote_backend.dart' show radioStatsOf;
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend, app;

ConversationSummary conv(String id, ConversationKind kind, String name,
        {int unread = 0, bool favorite = false, int ts = 100}) =>
    ConversationSummary(
      id: id,
      kind: kind,
      name: name,
      unreadCount: unread,
      attentionCount: 0,
      muted: false,
      favorite: favorite,
      lastTs: ts,
    );

final chats = [
  conv('c:pub', ConversationKind.channel, 'Public', unread: 3, ts: 500),
  conv('c:krk', ConversationKind.channel, '#krakow', favorite: true, ts: 400),
  conv('d:aa', ConversationKind.direct, 'Alice', unread: 1, ts: 300),
  conv('d:rr', ConversationKind.room, 'Club room', ts: 200),
];

class _Backend extends FakeBackend {
  _Backend({this.stats, this.link = LinkState.live});
  RadioStatsInfo? stats;
  final LinkState link;
  final searched = <(String, String?, String?)>[];
  final favourites = <(String, bool)>[];
  int statsReads = 0;

  @override
  Stream<List<ConversationSummary>> watchConversations() => Stream.value(chats);
  @override
  Stream<BackendStatus> watchStatus() => Stream.value(BackendStatus(link: link));
  @override
  Future<OwnRadio?> ownRadio() async => const OwnRadio(name: 'MarWoj 💡 Mobile');
  @override
  Future<RadioStatsInfo?> radioStats({bool fresh = false}) async {
    statsReads++;
    return stats;
  }

  @override
  Future<WebUiSupport> webUiSupport() async => WebUiSupport.none;

  @override
  Future<void> setChannelFavourite(String conversationId, bool on) async => favourites.add((conversationId, on));

  @override
  Future<SearchResults> searchMessages(String query, {String? conversationId, String? before, int limit = 50}) async {
    searched.add((query, conversationId, before));
    return SearchResults(
      next: before == null ? 'p2' : null,
      hits: [
        SearchHit(
          messageId: before == null ? 'cm:1' : 'cm:2',
          conversationId: 'c:pub',
          ts: 1000,
          own: false,
          sender: 'bob',
          snippet: before == null ? 'see you in krakow' : 'krakow again',
          ranges: const [],
        ),
      ],
    );
  }
}

int nowSecs() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

void main() {
  final l10n = AppLocalizationsEn();

  group('battery', () {
    test('percent from millivolts', () {
      expect(batteryPercent(null), isNull);
      expect(batteryPercent(0), isNull);
      expect(batteryPercent(4300), 100);
      expect(batteryPercent(4200), 100);
      expect(batteryPercent(4110), 90);
      expect(batteryPercent(3840), 50);
      expect(batteryPercent(3700), 13);
      expect(batteryPercent(3000), 0);
    });

    test('linear percent, close to the MeshCore app (B4)', () {
      int? p(num? mv) => batteryPercent(mv, linear: true);
      expect([p(4300), p(4200), p(3950), p(3710), p(3000), p(2600)], [100, 100, 79, 59, 0, 0]);
      expect([p(null), p(0)], [null, null]);
    });

    test('battery_read_at is read from the stats', () {
      final s = radioStatsOf({'read_at': 10, 'battery_mv': 3900, 'battery_read_at': 1700000000});
      expect(s!.batteryReadAt, 1700000000);
      expect(radioStatsOf({'battery_mv': 3900})!.batteryReadAt, isNull);
    });

    test('shown only from a recent reading, also when full', () {
      final now = DateTime.now();
      final at = now.millisecondsSinceEpoch ~/ 1000;
      expect(shownBattery(RadioStatsInfo(batteryMv: 4150, batteryReadAt: at), now: now), 4150);
      expect(shownBattery(RadioStatsInfo(batteryMv: 3840, batteryReadAt: at), now: now), 3840);
      expect(shownBattery(RadioStatsInfo(batteryMv: 3840, batteryReadAt: at - 16 * 60), now: now), isNull);
      // A server without battery_read_at (older than the beta.14 change): none.
      expect(shownBattery(RadioStatsInfo(batteryMv: 3840, readAt: at), now: now), isNull);
      expect(shownBattery(const RadioStatsInfo(), now: now), isNull);
      expect(shownBattery(null, now: now), isNull);
    });
  });

  group('chat filter', () {
    String t(ConversationSummary c) => c.name;
    test('kind, unread and favourites narrow the list', () {
      List<String> ids(ChatFilter f, [String q = '']) => shownChats(chats, q, 'recent', t, filter: f).map((c) => c.id).toList();
      expect(ids(const ChatFilter()), ['c:pub', 'c:krk', 'd:aa', 'd:rr']);
      expect(ids(const ChatFilter(kind: ConversationKind.direct)), ['d:aa']);
      expect(ids(const ChatFilter(kind: ConversationKind.channel)), ['c:pub', 'c:krk']);
      expect(ids(const ChatFilter(kind: ConversationKind.room)), ['d:rr']);
      expect(ids(const ChatFilter(unreadOnly: true)), ['c:pub', 'd:aa']);
      expect(ids(const ChatFilter(favouritesOnly: true)), ['c:krk']);
      expect(ids(const ChatFilter(unreadOnly: true, kind: ConversationKind.channel)), ['c:pub']);
      expect(ids(const ChatFilter(kind: ConversationKind.channel), 'kra'), ['c:krk']);
      // Direct chats: favourite through the contact (the server marks none).
      bool fav(ConversationSummary c) => isFavouriteChat(c, {'aa'});
      expect(shownChats(chats, '', 'recent', t, filter: const ChatFilter(favouritesOnly: true), favourite: fav)
          .map((c) => c.id), ['c:krk', 'd:aa']);
      expect(isFavouriteChat(chats[3], {'rr'}), isTrue);
      expect(isFavouriteChat(chats[0], {'pub'}), isFalse);
      expect(const ChatFilter().active, isFalse);
      expect(const ChatFilter(unreadOnly: true).active, isTrue);
    });
  });

  group('message search state', () {
    test('waits for a pause, drops older answers, pages, clears', () async {
      final b = _Backend();
      final s = MessageSearch(backend: () async => b);
      addTearDown(s.dispose);
      s.type('kr');
      s.type('krakow');
      expect(b.searched, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(b.searched, [('krakow', null, null)]);
      expect(s.hits.map((h) => h.messageId), ['cm:1']);
      expect(s.canLoadMore, isTrue);
      await s.more();
      expect(b.searched.last, ('krakow', null, 'p2'));
      expect(s.hits.map((h) => h.messageId), ['cm:1', 'cm:2']);
      expect(s.canLoadMore, isFalse);
      s.type('  ');
      expect(s.shown, '');
      expect(s.hits, isEmpty);
    });

    test('one chat: the search names it', () async {
      final b = _Backend();
      final s = MessageSearch(backend: () async => b, conversationId: 'c:krk');
      addTearDown(s.dispose);
      s.type('x', now: true);
      await Future<void>.delayed(Duration.zero);
      expect(b.searched.single, ('x', 'c:krk', null));
    });
  });

  testWidgets('in-chat search says it searches this chat', (tester) async {
    final b = _Backend();
    await tester.pumpWidget(app(
      const MessageSearchPage(serverId: 's1', conversationId: 'c:krk'),
      overrides: [backendProvider.overrideWith((ref, id) async => b)],
    ));
    await tester.pumpAndSettle();
    expect(find.text(l10n.searchInChatIntro), findsOneWidget);
    expect(find.text(l10n.searchMessagesIntro), findsNothing);
    expect(find.text(l10n.searchInChatHint('#krakow')), findsOneWidget);
  });

  group('chats list', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('mcapp_b14'));
    tearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows: a handle may still be open.
      }
    });

    Future<void> pump(WidgetTester tester, _Backend b) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          appDirProvider.overrideWith((ref) async => dir),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          wrapperOffersProvider.overrideWith((ref) async => const <WrapperServer>[]),
          backendProvider.overrideWith((ref, id) async => b),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: McApp.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ConversationsPage(serverId: 's1'),
        ),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
    }

    testWidgets('status bar: green dot, radio name, battery', (tester) async {
      final b = _Backend(stats: RadioStatsInfo(batteryMv: 3840, batteryReadAt: nowSecs()));
      await pump(tester, b);
      expect(find.text(l10n.statusLive), findsOneWidget);
      final dot = tester.widget<Container>(find.byKey(const ValueKey('link-dot')));
      expect((dot.decoration! as BoxDecoration).color, statusGreen);
      expect(find.text('MarWoj 💡 Mobile'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);
      // The favourite channel has a star.
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('a tap on the battery: volts and back; the curve warns the same (B4)', (tester) async {
      final b = _Backend(stats: RadioStatsInfo(batteryMv: 3710, batteryReadAt: nowSecs()));
      await pump(tester, b);
      final config = ProviderScope.containerOf(tester.element(find.byType(ConversationsPage))).read(configProvider.notifier);
      Color? color(String t) => tester.widget<Text>(find.text(t)).style?.color;
      // The choice is written to a file: real time and frames by turns.
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      expect(color('59%'), statusAmber);
      await tester.tap(find.byKey(const Key('radio-battery')));
      await settle();
      expect(color('3.71 V'), statusAmber);
      await tester.runAsync(() async => expect((await ConfigStore(dir).load()).batteryVolts, isTrue));
      await tester.tap(find.byKey(const Key('radio-battery')));
      await settle();
      expect(find.text('59%'), findsOneWidget);
      await tester.runAsync(() => config.setBatteryLinear(false));
      await settle();
      expect(color('15%'), statusAmber);
    });

    testWidgets('status bar: a full battery is shown; red dot offline', (tester) async {
      final b = _Backend(stats: RadioStatsInfo(batteryMv: 4190, batteryReadAt: nowSecs()), link: LinkState.offline);
      await pump(tester, b);
      expect(find.text('99%'), findsOneWidget);
      final dot = tester.widget<Container>(find.byKey(const ValueKey('link-dot')));
      expect((dot.decoration! as BoxDecoration).color, statusRed);
    });

    testWidgets('filter sheet narrows the list and holds the order', (tester) async {
      await pump(tester, _Backend());
      expect(find.byIcon(Icons.sort), findsNothing);
      await tester.tap(find.byTooltip(l10n.filterTitle));
      await tester.pumpAndSettle();
      expect(find.text('${l10n.chatFilterUnread} (2)'), findsOneWidget);
      expect(find.text(l10n.chatSortNewest), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, l10n.chatFilterDirect));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Public'), findsNothing);
      expect(find.text('Club room'), findsNothing);
    });

    testWidgets('search: chat names first, then messages from every chat', (tester) async {
      final b = _Backend();
      await pump(tester, b);
      await tester.tap(find.byTooltip(l10n.searchChatsAndMessages));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'krakow');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchSectionChats), findsOneWidget);
      expect(find.text('#krakow'), findsOneWidget);
      expect(find.text(l10n.searchSectionMessages), findsOneWidget);
      expect(b.searched.first, ('krakow', null, null));
      expect(find.textContaining('see you in krakow', findRichText: true), findsOneWidget);
      // Back closes the search first.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchSectionMessages), findsNothing);
      expect(find.text('Public'), findsOneWidget);
    });
  });

  testWidgets('the owner marks a channel as a favourite', (tester) async {
    final b = _ChannelInfoBackend();
    await tester.pumpWidget(app(
      const ChannelInfoPage(serverId: 's1', conversationId: 'c:pub'),
      overrides: [backendProvider.overrideWith((ref, id) async => b)],
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, l10n.channelFavourite));
    await tester.pumpAndSettle();
    expect(b.favourites.single, ('c:pub', true));
  });
}

class _ChannelInfoBackend extends _Backend {
  @override
  Future<ChannelInfo> channelInfo(String conversationId) async =>
      const ChannelInfo(id: 'n0000000000000000', conversationId: 'c:pub', name: 'Public', isPublic: true, slot: 0);
  @override
  Future<List<NotifyProfile>> notifyProfiles() async => const [];
}
