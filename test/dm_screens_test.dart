// T20-T26 (2026-12-18): DM chat menu, Set Direct, DM details, DM retry
// settings, channel auto-resend, the echo badge that made the chat jump.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/chat_bubble.dart';

import 'chat_widgets_test.dart' show FakeBackend, chMsg, app;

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
