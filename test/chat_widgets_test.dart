import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/chat_bubble.dart';
import 'package:mc_app/features/conversations/message_text.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';

/// A backend serving fixed data to the conversation screen.
class FakeBackend implements MeshBackend {
  FakeBackend({this.messages = const [], this.conversation, this.myRole = DeviceRole.owner});
  final List<ChatMessage> messages;
  final ConversationSummary? conversation;
  final DeviceRole myRole;
  final contacts = <Contact>[];
  final blocked = <(String?, String?)>[];
  final marked = <String>[];

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) => Stream.value(messages);
  @override
  Stream<List<OutgoingMessage>> watchOutgoing(String conversationId) => Stream.value(const []);
  @override
  Stream<List<ConversationSummary>> watchConversations() =>
      Stream.value([?conversation]);
  @override
  Stream<BackendStatus> watchStatus() => Stream.value(const BackendStatus(link: LinkState.live));
  @override
  Stream<List<Contact>> watchContacts() => Stream.value(contacts);
  @override
  Stream<Contact?> watchContact(String publicKey) => Stream.value(null);
  @override
  Future<void> loadConversation(String conversationId) async {}
  @override
  Future<void> refreshContacts() async {}
  @override
  Future<SendLimits?> sendLimits() async => const SendLimits(channelMax: 120, dmMax: 150, hardMax: 160);
  @override
  Future<DeviceRole> role() async => myRole;
  @override
  Future<OwnRadio?> ownRadio() async => const OwnRadio(name: 'Me Node');
  @override
  Future<String?> channelRegion(String conversationId) async => 'pl-maz';
  @override
  Future<void> markRead(String conversationId, String messageId) async => marked.add(messageId);
  @override
  Future<List<EchoInfo>> echoes(String messageId) async =>
      const [EchoInfo(path: 'a1b2', hashSize: 1), EchoInfo(path: 'c3', hashSize: 1)];
  @override
  Future<void> blockSender({String? name, String? publicKey}) async => blocked.add((name, publicKey));

  final drafts = <String, String>{};
  final stopped = <String>[];
  @override
  Future<String?> draft(String conversationId) async => drafts[conversationId];
  @override
  Future<void> saveDraft(String conversationId, String text) async {
    if (text.trim().isEmpty) {
      drafts.remove(conversationId);
    } else {
      drafts[conversationId] = text;
    }
  }

  @override
  Stream<Map<String, String>> watchDrafts() => Stream.value(drafts);
  @override
  Future<bool> cancelDmRetry(String messageId) async {
    stopped.add(messageId);
    return true;
  }

  @override
  Capabilities get capabilities => Capabilities.unknown;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

ChatMessage chMsg(int n, String text,
        {String sender = 'alice', bool own = false, int ts = 1000, int? echoes, double? snr, int? hops, int? hashSize, String? region}) =>
    ChatMessage(
      id: 'cm:$n',
      conversationId: 'c:pub',
      text: text,
      ts: ts,
      own: own,
      sender: own ? null : sender,
      echoes: echoes,
      snr: snr,
      hops: hops,
      hashSize: hashSize,
      region: region,
    );

Widget app(Widget home, {List overrides = const []}) => ProviderScope(
      overrides: [...overrides],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void main() {
  late List<Uri> opened;
  setUp(() {
    opened = [];
    linkOpener = (_, uri) async => opened.add(uri);
  });

  group('taps inside a bubble', () {
    late int bubbleTaps;
    late List<String> channelTaps;

    Future<void> pump(WidgetTester tester, String text) async {
      bubbleTaps = 0;
      channelTaps = [];
      await tester.pumpWidget(app(Scaffold(
        body: MessageBubble(
          serverId: 's',
          m: chMsg(1, text),
          kind: ConversationKind.channel,
          onTap: () => bubbleTaps++,
          onChannelLink: channelTaps.add,
        ),
      )));
      await tester.pumpAndSettle();
    }

    testWidgets('a link opens only the link', (tester) async {
      await pump(tester, 'https://example.org');
      await tester.tap(find.textContaining('https://example.org', findRichText: true));
      await tester.pumpAndSettle();
      expect(opened, [Uri.parse('https://example.org')]);
      expect(bubbleTaps, 0);
    });

    testWidgets('plain text and a mention pill open the actions', (tester) async {
      await pump(tester, '@[Bob] hello there');
      await tester.tap(find.textContaining('hello there', findRichText: true));
      await tester.pumpAndSettle();
      expect(bubbleTaps, 1);
      await tester.tap(find.text('@Bob'));
      await tester.pumpAndSettle();
      expect(bubbleTaps, 2);
      expect(opened, isEmpty);
    });

    testWidgets('a #channel link takes its own tap', (tester) async {
      await pump(tester, 'join #test now');
      await tester.tap(find.text('#test'));
      await tester.pumpAndSettle();
      expect(channelTaps, ['#test']);
      expect(bubbleTaps, 0);
    });
  });

  testWidgets('status line: SNR, hops, copies with the hash size, region', (tester) async {
    await tester.pumpWidget(app(Scaffold(
      body: MessageBubble(
        serverId: 's',
        m: chMsg(1, 'hi', snr: 6.25, hops: 2, echoes: 3, hashSize: 2, region: 'pl-maz'),
        kind: ConversationKind.channel,
        onTap: () {},
      ),
    )));
    await tester.pumpAndSettle();
    expect(find.text('SNR: 6.3 dB'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('(3) 2B', findRichText: true), findsOneWidget);
    expect(find.text('pl-maz'), findsOneWidget);
    expect(find.text('alice'), findsOneWidget);
    expect(find.text('A'), findsOneWidget); // avatar initials
  });

  testWidgets('own channel message: the repeaters that echoed it', (tester) async {
    final b = FakeBackend();
    await tester.pumpWidget(app(
      Scaffold(
        body: MessageBubble(serverId: 's', m: chMsg(2, 'mine', own: true, echoes: 2), kind: ConversationKind.channel, onTap: () {}),
      ),
      overrides: [backendProvider.overrideWith((ref, id) async => b)],
    ));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.byTooltip('Heard repeated by 2: A1, C3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });

  group('conversation page', () {
    final conv = const ConversationSummary(
      id: 'c:pub',
      kind: ConversationKind.channel,
      name: 'Public',
      unreadCount: 2,
      attentionCount: 2,
      muted: false,
      favorite: false,
      readTs: 1500,
    );

    testWidgets('unread divider, tap opens the actions, reply fills the composer, @ suggests', (tester) async {
      final b = FakeBackend(conversation: conv, messages: [
        chMsg(1, 'old one', ts: 1000),
        chMsg(2, 'new one', sender: 'carol', ts: 2000),
        chMsg(3, 'newer @[Me Node]', ts: 3000),
      ]);
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.text('NEW MESSAGES'), findsOneWidget);
      // The divider sits between the read and the unread message.
      final divider = tester.getCenter(find.text('NEW MESSAGES')).dy;
      expect(tester.getCenter(find.text('old one', findRichText: true)).dy, lessThan(divider));
      expect(tester.getCenter(find.text('new one', findRichText: true)).dy, greaterThan(divider));
      // Composer state.
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('pl-maz'), findsOneWidget);
      expect(find.text('Writing as Me Node'), findsOneWidget);

      await tester.tap(find.text('new one', findRichText: true));
      await tester.pumpAndSettle();
      expect(find.text('Reply'), findsOneWidget);
      expect(find.text('Quote'), findsOneWidget);
      expect(find.text('Block carol'), findsOneWidget);
      await tester.tap(find.text('Reply'));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '@[carol] ');

      // @ suggests recent senders, a pick writes the mention.
      await tester.enterText(find.byType(TextField), '@[carol] hi @al');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'alice'), findsOneWidget);
      await tester.tap(find.widgetWithText(ListTile, 'alice'));
      await tester.pumpAndSettle();
      expect(field.controller!.text, '@[carol] hi @[alice] ');
    });

    testWidgets('a viewer gets no block; a long message asks how to quote', (tester) async {
      final long = 'a message that is clearly longer than twenty bytes';
      final b = FakeBackend(conversation: conv, myRole: DeviceRole.viewer, messages: [chMsg(1, long, ts: 2000)]);
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text(long, findRichText: true));
      await tester.pumpAndSettle();
      expect(find.textContaining('Block'), findsNothing);
      await tester.tap(find.text('Quote'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shortened'));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '@[alice] >a message that is cl...\n');
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('block asks first, then blocks the sender by name', (tester) async {
      final b = FakeBackend(conversation: conv, messages: [chMsg(1, 'spam', sender: 'Spammer', ts: 2000)]);
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('spam', findRichText: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Block Spammer'));
      await tester.pumpAndSettle();
      expect(b.blocked, isEmpty);
      await tester.tap(find.widgetWithText(FilledButton, 'Block Spammer'));
      await tester.pumpAndSettle();
      expect(b.blocked, [('Spammer', null)]);
      unawaited(Future<void>.value());
    });
    testWidgets('a draft comes back on open and is kept while typing', (tester) async {
      final b = FakeBackend(conversation: conv, messages: [chMsg(1, 'hi', ts: 1000)]);
      b.drafts['c:pub'] = 'half a thought';
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'half a thought');
      await tester.enterText(find.byType(TextField), 'a whole thought');
      await tester.pump(const Duration(seconds: 1));
      expect(b.drafts['c:pub'], 'a whole thought');
      await tester.enterText(find.byType(TextField), '');
      // Leaving the page saves at once (no debounce).
      await tester.pumpWidget(app(const SizedBox(), overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      expect(b.drafts.containsKey('c:pub'), isFalse);
    });

    testWidgets('a DM being retried offers a stop; nothing came back: the "both sides" hint', (tester) async {
      const key = 'ae000000000000000000000000000000000000000000000000000000000000a4';
      const dm = ConversationSummary(
          id: 'd:$key', kind: ConversationKind.direct, name: 'Bob', unreadCount: 0, attentionCount: 0, muted: false, favorite: false);
      final b = FakeBackend(conversation: dm, messages: [
        const ChatMessage(id: 'dm:7', conversationId: 'd:$key', text: 'are you there', ts: 1000, own: true, deliveryStatus: 'pending'),
      ]);
      b.contacts.add(const Contact(publicKey: key, name: 'Bob', type: NodeType.chat));
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'd:$key'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('both of you have each other'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Stop retrying'));
      await tester.pumpAndSettle();
      expect(b.stopped, ['dm:7']);
      expect(find.text('Retrying stopped.'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Hide'));
      await tester.pumpAndSettle();
      expect(find.textContaining('both of you have each other'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a room server listed as a DM gets no "both sides" hint', (tester) async {
      const key = 'af000000000000000000000000000000000000000000000000000000000000a5';
      const dm = ConversationSummary(
          id: 'd:$key', kind: ConversationKind.direct, name: 'Room', unreadCount: 0, attentionCount: 0, muted: false, favorite: false);
      final b = FakeBackend(conversation: dm, messages: const []);
      b.contacts.add(const Contact(publicKey: key, name: 'Room', type: NodeType.room));
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'd:$key'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('both of you have each other'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a share token in the composer is previewed as a card', (tester) async {
      final b = FakeBackend(conversation: conv, messages: [chMsg(1, 'hi', ts: 1000)]);
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.text('Shown to others as:'), findsNothing);
      await tester.enterText(find.byType(TextField), 'meet at 50.061400,19.936600');
      await tester.pumpAndSettle();
      expect(find.text('Shown to others as:'), findsOneWidget);
      await tester.tap(find.byTooltip('Share in the message'));
      await tester.pumpAndSettle();
      expect(find.text('My contact'), findsOneWidget);
      expect(find.text('A channel'), findsOneWidget);
      expect(find.text('A position from the map'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
