// T20-T26 (2026-12-18): DM chat menu, Set Direct, DM details, DM retry
// settings, channel auto-resend, the echo badge that made the chat jump.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/chat_bubble.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/contacts/paths_page.dart';
import 'package:mc_app/core/routes/route_resolver.dart';
import 'package:mc_app/features/conversations/message_actions.dart';
import 'package:mc_app/features/map/route_map_page.dart';
import 'package:mc_app/features/radio/message_settings_page.dart';

import 'chat_widgets_test.dart' show FakeBackend, chMsg, app;
import 'stage49_test.dart' show RouteBackend;
import 'support/fake_server.dart' show msgJson;
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/features/sync/sync_engine.dart' show messageRow;
import 'package:mc_app/features/sync/remote_backend.dart' show echoFromApi;

const bobKey = 'b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0';

/// A DM with Bob, whose contact is on the radio.
class DmBackend extends FakeBackend {
  DmBackend({this.contact})
      : super(
          conversation: const ConversationSummary(
              id: 'd:$bobKey', kind: ConversationKind.direct, name: 'Bob', unreadCount: 0, attentionCount: 0, muted: false, favorite: false),
        );
  final Contact? contact;
  final setPaths = <(String, String, int)>[];
  @override
  Stream<Contact?> watchContact(String publicKey) => Stream.value(publicKey == bobKey ? contact : null);
  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => const [];
  @override
  Future<void> setPath(String publicKey, String path, int hashSize) async => setPaths.add((publicKey, path, hashSize));
}

/// DM retry settings kept as a server would.
class RetryBackend extends FakeBackend {
  RetryBackend({this.features = const {}});
  final Set<Cap> features;
  ChannelResendSettings resendSettings = ChannelResendSettings.defaults;
  final resendWrites = <(bool?, int?)>[];
  @override
  Future<Capabilities> loadCapabilities() async => Capabilities(features);
  @override
  Future<ChannelResendSettings> channelResend() async => resendSettings;
  @override
  Future<ChannelResendSettings> setChannelResend({bool? enabled, int? delay}) async {
    resendWrites.add((enabled, delay));
    return resendSettings = ChannelResendSettings(enabled: enabled ?? resendSettings.enabled, delay: delay ?? resendSettings.delay);
  }

  DmRetrySettings stored = DmRetrySettings.defaults;
  final writes = <Map<DmRetryField, int>>[];
  @override
  Future<DmRetrySettings> dmRetry() async => stored;
  @override
  Future<DmRetrySettings> setDmRetry(Map<DmRetryField, int> changes) async {
    writes.add(changes);
    for (final e in changes.entries) {
      stored = stored.copyWith(e.key, e.value);
    }
    return stored;
  }
}

/// Echoes read slowly: each read waits for [next].
class SlowEchoBackend extends FakeBackend {
  SlowEchoBackend({super.conversation});
  List<ChatMessage> list = const [];
  final _ctl = StreamController<List<ChatMessage>>.broadcast();

  void emit(List<ChatMessage> l) {
    list = l;
    _ctl.add(l);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) async* {
    yield list;
    yield* _ctl.stream;
  }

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

  group('T21: Set direct in the Paths screen', () {
    Future<DmBackend> pump(WidgetTester tester, String? path) async {
      final b = DmBackend(
        contact: Contact(publicKey: bobKey, name: 'Bob', type: NodeType.chat, onDevice: true, path: path, hashSize: 2),
      );
      await tester.pumpWidget(app(const PathsPage(serverId: 's', publicKey: bobKey),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await tester.pumpAndSettle();
      return b;
    }

    testWidgets('a flood contact: confirmed, an empty device path', (tester) async {
      final b = await pump(tester, null);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Set direct'));
      await tester.pumpAndSettle();
      expect(find.text('Set the path to direct?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Set direct'));
      await tester.pumpAndSettle();
      expect(b.setPaths, [(bobKey, '', 2)]);
    });

    testWidgets('already direct: greyed', (tester) async {
      await pump(tester, '');
      final button = tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Set direct'));
      expect(button.onPressed, isNull);
    });
  });

  group('T22: the route of a sent DM', () {
    final rep = const Contact(publicKey: 'a1aa000000000000000000000000000000000000000000000000000000000000',
        name: 'Rep A1', type: NodeType.repeater, lat: 50.1, lon: 19.9);
    final rep2 = const Contact(publicKey: 'b2aa000000000000000000000000000000000000000000000000000000000000',
        name: 'Rep B2', type: NodeType.repeater, lat: 50.0, lon: 19.5);
    final bob = const Contact(publicKey: bobKey, name: 'Bob', type: NodeType.chat, lat: 49.8, lon: 19.0,
        onDevice: true, conversationId: 'd:$bobKey');
    final sent = const ChatMessage(
        id: 'dm:5', conversationId: 'd:$bobKey', text: 'hi Bob', ts: 100, own: true,
        deliveryStatus: 'delivered', deliveryAttempt: 1, deliveryMaxAttempts: 3,
        deliveryPath: 'a1b2', deliveryHashSize: 1);

    test('from our radio through the hops to the contact', () {
      final copies = routeCopies(sent, const [EchoInfo(path: 'a1b2', hashSize: 1)], HopResolver([rep, rep2, bob]),
          own: const GeoPoint(50.06, 19.94), peer: bob);
      final points = copies.single.route!.points;
      expect(points.first.kind, RoutePointKind.origin);
      expect((points.first.at.lat, points.first.at.lon), (50.06, 19.94));
      expect([for (final p in points) if (p.kind == RoutePointKind.hop) p.hop], [0, 1]);
      expect(points.last.kind, RoutePointKind.own);
      expect((points.last.at.lat, points.last.at.lon), (49.8, 19.0));
    });

    test('a received DM: from the contact to our radio', () {
      final got = const ChatMessage(id: 'dm:6', conversationId: 'd:$bobKey', text: 'yo', ts: 100, own: false, hops: 1);
      final points = routeCopies(got, const [EchoInfo(path: 'a1', hashSize: 1)], HopResolver([rep, bob]),
              own: const GeoPoint(50.06, 19.94), peer: bob)
          .single
          .route!
          .points;
      expect((points.first.at.lat, points.first.at.lon), (49.8, 19.0));
      expect((points.last.at.lat, points.last.at.lon), (50.06, 19.94));
    });

    testWidgets('details: the route opens the map with that one path', (t) async {
      final b = RouteBackend(MessageDetails(message: sent, echoes: const []), [rep, rep2, bob]);
      await t.pumpWidget(app(
          MessageDetailsPage(serverId: 's', initial: sent, kind: ConversationKind.direct, senderName: 'Bob'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      expect(find.text('A1 \u2192 B2'), findsOneWidget);
      await t.tap(find.text('A1 \u2192 B2'));
      await t.pumpAndSettle();
      expect(find.byType(RouteMapPage), findsOneWidget);
      expect(find.text('A1 → B2'), findsOneWidget);
      // One path: no "other paths" switch, no paths count.
      expect(find.text('All paths'), findsNothing);
      expect(find.textContaining('Message paths'), findsNothing);
      expect(find.byKey(const Key('route-end')), findsOneWidget);
      expect(find.textContaining('SNR'), findsNothing);
    });
  });

  testWidgets('T24: DM retries: only what changed is sent; out of range cannot be saved', (t) async {
    final b = RetryBackend();
    await t.pumpWidget(app(const MessageSettingsPage(serverId: 's'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)]));
    await t.pumpAndSettle();
    TextField field(DmRetryField f) =>
        t.widget<TextField>(find.descendant(of: find.byKey(Key('dm-retry-${f.name}')), matching: find.byType(TextField)));
    expect(field(DmRetryField.directInterval).controller!.text, '30');
    expect(field(DmRetryField.gracePeriod).controller!.text, '60');
    TextButton save() => t.widget<TextButton>(find.widgetWithText(TextButton, 'Save'));
    expect(save().onPressed, isNull);

    await t.enterText(find.descendant(of: find.byKey(const Key('dm-retry-gracePeriod')), matching: find.byType(TextField)), '5');
    await t.pump();
    expect(find.text('From 10 to 300'), findsOneWidget);
    expect(save().onPressed, isNull);

    await t.enterText(find.descendant(of: find.byKey(const Key('dm-retry-gracePeriod')), matching: find.byType(TextField)), '90');
    await t.enterText(
        find.descendant(of: find.byKey(const Key('dm-retry-directMaxRetries')), matching: find.byType(TextField)), '5');
    await t.pump();
    await t.tap(find.widgetWithText(TextButton, 'Save'));
    await t.pumpAndSettle();
    expect(b.writes, [
      {DmRetryField.directMaxRetries: 5, DmRetryField.gracePeriod: 90}
    ]);
    expect(find.text('Saved on the server'), findsOneWidget);
    expect(save().onPressed, isNull);
  });

  testWidgets('sent DM bubble: icon 2/3 | icon short route, only the route a link', (t) async {
    var routeTaps = 0;
    var bubbleTaps = 0;
    await t.pumpWidget(app(
      Scaffold(
        body: MessageBubble(
          serverId: 's',
          m: const ChatMessage(
              id: 'dm:5', conversationId: 'd:$bobKey', text: 'Hej, test', ts: 100, own: true,
              deliveryStatus: 'delivered', deliveryAttempt: 2, deliveryMaxAttempts: 3,
              deliveryPath: 'd103df175673a6a89511220c', deliveryHashSize: 3),
          kind: ConversationKind.direct,
          onTap: () => bubbleTaps++,
          onRoute: () => routeTaps++,
        ),
      ),
      overrides: [backendProvider.overrideWith((ref, id) async => FakeBackend())],
    ));
    await t.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
    expect(find.byIcon(Icons.replay), findsOneWidget);
    expect(find.text('D103DF\u2192\u2026\u219211220C'), findsOneWidget);
    expect(find.byIcon(Icons.alt_route), findsOneWidget);
    await t.tap(find.text('2/3'));
    expect(routeTaps, 0);
    await t.tap(find.byKey(const Key('dm-route')));
    expect(routeTaps, 1);
  });

  group('T23: details of a received DM', () {
    final rep = const Contact(publicKey: 'a1aa000000000000000000000000000000000000000000000000000000000000',
        name: 'Rep A1', type: NodeType.repeater, lat: 50.1, lon: 19.9);
    final bob = const Contact(publicKey: bobKey, name: 'Bob', type: NodeType.chat, lat: 49.8, lon: 19.0,
        onDevice: true, conversationId: 'd:$bobKey');
    ChatMessage got({int? echoes}) => ChatMessage(
        id: 'dm:8', conversationId: 'd:$bobKey', text: 'hello', ts: 100, own: false, hops: 1, snr: 5.0,
        hashSize: 1, echoes: echoes, rssi: -97, packetHash: '0011223344556677');

    testWidgets('correlated: the copies with RSSI, the path opens the map', (t) async {
      final m = got(echoes: 2);
      final b = RouteBackend(
          MessageDetails(message: m, senderTs: 90, echoes: const [
            EchoInfo(path: 'a1', snr: 5.0, hashSize: 1, ts: 100, rssi: -97),
            EchoInfo(path: 'c3d4', snr: 1.0, hashSize: 1, ts: 101),
          ]),
          [rep, bob]);
      await t.pumpWidget(app(MessageDetailsPage(serverId: 's', initial: m, kind: ConversationKind.direct, senderName: 'Bob'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      expect(find.text('-97 dBm'), findsOneWidget);
      expect(find.text('0011223344556677'), findsOneWidget);
      expect(find.textContaining('RSSI: -97 dBm'), findsOneWidget);
      expect(find.text('A1'), findsOneWidget);
      expect(find.byTooltip('Show on the map'), findsOneWidget);
      await t.tap(find.text('A1'));
      await t.pumpAndSettle();
      expect(find.byType(RouteMapPage), findsOneWidget);
      // From Bob, through A1, to our radio: Bob is the origin.
      expect(find.byKey(const Key('route-origin')), findsOneWidget);
    });

    testWidgets('not correlated (older server): today\'s view, no copies, no map', (t) async {
      final m = got();
      final b = RouteBackend(MessageDetails(message: m, echoes: const []), [rep, bob]);
      await t.pumpWidget(app(MessageDetailsPage(serverId: 's', initial: m, kind: ConversationKind.direct, senderName: 'Bob'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      expect(find.byTooltip('Show on the map'), findsNothing);
      expect(find.textContaining('Message paths'), findsNothing);
      expect(find.textContaining('Paths it arrived by'), findsNothing);
    });
  });

  group('T25: channel resend', () {
    testWidgets('the setting shows only with the feature; changes are sent', (t) async {
      final old = RetryBackend();
      await t.pumpWidget(app(const MessageSettingsPage(serverId: 's'),
          overrides: [backendProvider.overrideWith((ref, id) async => old)]));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('channel-resend-on')), findsNothing);
      await t.pumpWidget(const SizedBox());

      final b = RetryBackend(features: {Cap.channelResend});
      await t.pumpWidget(app(const MessageSettingsPage(serverId: 's'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.byKey(const Key('channel-resend-delay')), 100, scrollable: find.byType(Scrollable).first);
      final delay = find.descendant(of: find.byKey(const Key('channel-resend-delay')), matching: find.byType(TextField));
      expect(t.widget<TextField>(delay).controller!.text, '10');
      await t.enterText(delay, '200');
      await t.pump();
      expect(find.text('From 1 to 120'), findsOneWidget);
      await t.enterText(delay, '7');
      await t.pump();
      await t.tap(find.widgetWithText(TextButton, 'Save'));
      await t.pumpAndSettle();
      expect(b.resendWrites, [(null, 7)]);
      expect(b.writes, isEmpty);
    });

    test('echo_state and auto_resent are stored; unknown or absent: none', () {
      final row = messageRow(v1.Message.fromJson(
          {...msgJson('cm:4', 'c:pub', 'x', own: true), 'echo_state': 'failed', 'auto_resent': true}))!;
      expect(row.echoState.value, 'failed');
      expect(row.autoResent.value, isTrue);
      final dm = messageRow(v1.Message.fromJson({...msgJson('dm:7', 'd:bb', 'hi'), 'rssi': -101, 'echoes': 2}))!;
      expect(dm.rssi.value, -101);
      expect(echoFromApi(v1.Echo.fromJson({'path': 'a1', 'snr': 4.5, 'hops': 1, 'hash_size': 1, 'ts': 5, 'direction': 'incoming', 'rssi': -99})).rssi, -99);
      final old = messageRow(v1.Message.fromJson(msgJson('cm:5', 'c:pub', 'y', own: true)))!;
      expect(old.echoState.value, isNull);
      expect(old.autoResent.value, isFalse);
      final odd = messageRow(v1.Message.fromJson({...msgJson('cm:6', 'c:pub', 'z'), 'echo_state': 'later'}))!;
      expect(odd.echoState.value, isNull);
    });

    Future<void> bubble(WidgetTester t, ChatMessage m) => t.pumpWidget(app(
          Scaffold(body: MessageBubble(serverId: 's', m: m, kind: ConversationKind.channel, onTap: () {})),
          overrides: [backendProvider.overrideWith((ref, id) async => FakeBackend())],
        ));

    testWidgets('failed: the not-heard icon in place of the repeater count', (t) async {
      await bubble(t, const ChatMessage(id: 'cm:9', conversationId: 'c:pub', text: 'x', ts: 1, own: true,
          echoState: 'failed', autoResent: true));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('echo-not-heard')), findsOneWidget);
      expect(find.byTooltip('No repeater was heard repeating it, also after the automatic resend'), findsOneWidget);
    });

    testWidgets('waiting, heard or an old server: no such icon', (t) async {
      for (final s in [null, 'waiting', 'resent']) {
        await bubble(t, ChatMessage(id: 'cm:9', conversationId: 'c:pub', text: 'x', ts: 1, own: true, echoState: s));
        await t.pumpAndSettle();
        expect(find.byKey(const Key('echo-not-heard')), findsNothing, reason: '$s');
      }
      await bubble(t, const ChatMessage(id: 'cm:9', conversationId: 'c:pub', text: 'x', ts: 1, own: true,
          echoState: 'heard', echoes: 1));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('echo-not-heard')), findsNothing);
      expect(find.byIcon(Icons.wifi_tethering), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 6));
    });
  });

  testWidgets('T26: in the chat, echoes coming in move no other bubble', (tester) async {
    final b = SlowEchoBackend(
      conversation: const ConversationSummary(
          id: 'c:pub', kind: ConversationKind.channel, name: 'Public', unreadCount: 0, attentionCount: 0,
          muted: false, favorite: false),
    );
    List<ChatMessage> msgs(int echoes) => [
          chMsg(1, 'older one', ts: 900),
          chMsg(2, 'older two', ts: 950),
          chMsg(3, 'mine', own: true, ts: 1000, echoes: echoes),
        ];
    b.list = msgs(1);
    await tester.pumpWidget(app(const MessagesPage(serverId: 's', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)]));
    b.next.complete(const [EchoInfo(path: 'a1', hashSize: 1)]);
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.text('older one'));
    // The same list again (a message.updated), then each new echo.
    b.emit(msgs(1));
    await tester.pump();
    expect(tester.getTopLeft(find.text('older one')), before);
    for (final n in [2, 3]) {
      b.next = Completer();
      b.emit(msgs(n));
      for (var i = 0; i < 3; i++) {
        await tester.pump();
        expect(tester.getTopLeft(find.text('older one')), before, reason: 'echo $n, frame $i');
      }
      b.next.complete([for (var k = 0; k < n; k++) EchoInfo(path: 'a${k + 1}', hashSize: 1)]);
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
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
