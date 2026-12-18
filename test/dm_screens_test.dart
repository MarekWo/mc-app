// T20-T26 (2026-12-18): DM chat menu, Set Direct, DM details, DM retry
// settings, channel auto-resend, the echo badge that made the chat jump.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/chat_bubble.dart';
import 'package:mc_app/features/conversations/messages_page.dart';

import 'chat_widgets_test.dart' show FakeBackend, chMsg, app;

const bobKey = 'b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0';

/// A DM with Bob, whose contact is on the radio.
class DmBackend extends FakeBackend {
  DmBackend({this.contact})
      : super(
          conversation: const ConversationSummary(
              id: 'd:$bobKey', kind: ConversationKind.direct, name: 'Bob', unreadCount: 0, attentionCount: 0, muted: false, favorite: false),
        );
  final Contact? contact;
  @override
  Stream<Contact?> watchContact(String publicKey) => Stream.value(publicKey == bobKey ? contact : null);
}

/// Echoes read slowly: each read waits for [next].
class SlowEchoBackend extends FakeBackend {
  Completer<List<EchoInfo>> next = Completer();
  int reads = 0;

  @override
  Future<List<EchoInfo>> echoes(String messageId) {
    reads++;
    return next.future;
  }
}

void main() {
  testWidgets('T20: the DM chat menu has the contact screen\'s actions, not "Message"', (tester) async {
    final b = DmBackend(
      contact: const Contact(
          publicKey: bobKey,
          name: 'Bob',
          type: NodeType.chat,
          onDevice: true,
          lat: 50,
          lon: 20,
          conversationId: 'd:$bobKey'),
    );
    await tester.pumpWidget(app(const MessagesPage(serverId: 's', conversationId: 'd:$bobKey'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)]));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Contact actions'));
    await tester.pumpAndSettle();
    for (final t in ['Contact', 'Map', 'Share', 'Paths', 'Ping', 'Favourite']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.descendant(of: find.byWidgetPredicate((w) => w is PopupMenuItem), matching: find.text('Message')), findsNothing);
    expect(find.byWidgetPredicate((w) => w is PopupMenuItem), findsNWidgets(6));
  });

  testWidgets('T20: no menu while the contact is not known', (tester) async {
    final b = DmBackend();
    await tester.pumpWidget(app(const MessagesPage(serverId: 's', conversationId: 'd:$bobKey'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)]));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Contact actions'), findsNothing);
  });

  testWidgets('T26: a new echo keeps the badge (and the bubble height) while it is read', (tester) async {
    final b = SlowEchoBackend();
    Widget bubble(int echoes) => Scaffold(
          body: Align(
            alignment: Alignment.bottomRight,
            child: MessageBubble(
                serverId: 's', m: chMsg(2, 'mine', own: true, echoes: echoes), kind: ConversationKind.channel, onTap: () {}),
          ),
        );
    final overrides = [backendProvider.overrideWith((ref, id) async => b)];
    await tester.pumpWidget(app(bubble(1), overrides: overrides));
    b.next.complete(const [EchoInfo(path: 'a1', hashSize: 1)]);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.wifi_tethering), findsOneWidget);
    final height = tester.getSize(find.byType(MessageBubble)).height;

    // The second echo: the count changes, the new read has not answered yet.
    b.next = Completer();
    await tester.pumpWidget(app(bubble(2), overrides: overrides));
    await tester.pump();
    expect(b.reads, 2);
    expect(find.byIcon(Icons.wifi_tethering), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(tester.getSize(find.byType(MessageBubble)).height, height);

    b.next.complete(const [EchoInfo(path: 'a1', hashSize: 1), EchoInfo(path: 'c3', hashSize: 1)]);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });
}
