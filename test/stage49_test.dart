// Stage 4.9: routes on the map (hop resolution as in the web UI Path
// Analyzer), trace on the map, node discovery.
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/routes/route_resolver.dart';
import 'package:mc_app/features/conversations/chat_format.dart';
import 'package:flutter_map/flutter_map.dart' show FlutterMap, InteractiveFlag, PolylineLayer;
import 'package:mc_app/features/map/route_map.dart' show mapInteraction;
import 'package:mc_app/features/map/route_map_page.dart';
import 'package:mc_app/features/map/trace_map_page.dart';
import 'package:mc_app/features/radio/discover_page.dart';
import 'package:material_ui/material_ui.dart';

import 'chat_widgets_test.dart' show FakeBackend, app;

/// Serves a message with its copies, contacts with positions, and a radio
/// with a position.
class RouteBackend extends FakeBackend {
  RouteBackend(this.details, List<Contact> list, {this.nodes = const []}) {
    contacts.addAll(list);
  }
  final MessageDetails details;
  final List<DiscoveredNode> nodes;
  NodeType? askedType;
  var discovered = 0;

  @override
  Future<OwnRadio?> ownRadio() async => const OwnRadio(name: 'Me Node', lat: 50.06, lon: 19.94);
  @override
  Future<MessageDetails> messageDetails(String messageId) async => details;
  @override
  Future<MeshOp<List<DiscoveredNode>>> discoverNodes({NodeType? type}) async {
    askedType = type;
    discovered++;
    return MeshOp(id: 'op1', result: Future.value(nodes), cancellable: true, cancel: () async {});
  }
}

String key(String prefix) => prefix.padRight(64, '0');

Contact c(String prefix, String name, {double? lat, double? lon, NodeType type = NodeType.repeater}) =>
    Contact(publicKey: key(prefix), name: name, type: type, lat: lat, lon: lon);

void main() {
  // a1: two repeaters with a position (1-byte collision) and one without.
  // b2: one with a position, one without. c3: none with a position.
  // d4e5: a 2-byte hash, one match; d4: also a chat node named "Alice".
  final contacts = [
    c('a1aa', 'Rep A1 north', lat: 50.1, lon: 19.9),
    c('a1bb', 'Rep A1 south', lat: 49.9, lon: 20.0),
    c('a1cc', 'Rep A1 nowhere'),
    c('b2aa', 'Rep B2', lat: 50.0, lon: 19.5),
    c('b2bb', 'Rep B2 nowhere', lat: 0, lon: 19.5),
    c('c3aa', 'Rep C3 nowhere'),
    c('d4e5', 'Rep D4E5', lat: 50.3, lon: 19.0),
    c('d4ff', 'Alice', lat: 50.5, lon: 18.5, type: NodeType.chat),
    c('e0e0', 'Alice', lat: 51.0, lon: 18.0, type: NodeType.chat),
  ];
  final r = HopResolver(contacts);

  group('hop resolution (paResolveHop)', () {
    test('1-byte collision: two positioned candidates, none placed', () {
      final h = r.resolve('A1');
      expect(h.placed, isFalse);
      expect(h.ambiguous, isTrue);
      expect(h.candidates.map((c) => c.name), ['Rep A1 north', 'Rep A1 south']);
      expect(h.unplaced.map((c) => c.name), ['Rep A1 nowhere']);
    });

    test('one positioned and one unpositioned match: placed', () {
      final h = r.resolve('b2');
      expect(h.token, 'B2');
      expect(h.contact?.name, 'Rep B2');
      expect(h.picked, isFalse);
      expect(h.unplaced.map((c) => c.name), ['Rep B2 nowhere']); // lat 0 = no fix
    });

    test('no positioned match: unknown position, names kept', () {
      final h = r.resolve('c3');
      expect(h.placed, isFalse);
      expect(h.ambiguous, isFalse);
      expect(h.unknownPosition, isTrue);
      expect(h.unplaced.single.name, 'Rep C3 nowhere');
      expect(r.resolve('ff').unplaced, isEmpty);
    });

    test('any node type matches, as in the web UI', () {
      final h = r.resolve('d4');
      expect(h.ambiguous, isTrue);
      expect(h.candidates.map((c) => c.type), [NodeType.repeater, NodeType.chat]);
    });

    test('2-byte hash: one match', () {
      expect(r.resolve('D4E5').contact?.name, 'Rep D4E5');
    });

    test('a pick among the candidates wins; a pick outside them does not', () {
      final h = r.resolve('a1', picks: {'A1': key('a1bb')});
      expect(h.contact?.name, 'Rep A1 south');
      expect(h.picked, isTrue);
      expect(h.candidates, hasLength(2));
      // The unpositioned one cannot be picked onto the map.
      final p = r.resolve('a1', picks: {'A1': key('a1cc')});
      expect(p.placed, isFalse);
      expect(p.ambiguous, isTrue);
    });

    test('sender by name: the first with a position', () {
      expect(r.senderByName('Alice')?.publicKey, key('d4ff'));
      expect(r.senderByName('Rep C3 nowhere'), isNull);
      expect(r.senderByName(null), isNull);
    });
  });

  group('routes', () {
    const own = GeoPoint(50.06, 19.94);
    const sender = GeoPoint(51.0, 18.0);

    test('placed hops are joined; the line across an unplaced hop is dashed', () {
      final route = buildRoute(r, ['B2', 'A1', 'D4E5'], origin: sender, end: own, endSnr: 6.5);
      expect(route.hops.map((h) => h.placed), [true, false, true]);
      expect(route.points.map((p) => p.kind),
          [RoutePointKind.origin, RoutePointKind.hop, RoutePointKind.hop, RoutePointKind.own]);
      expect(route.points.map((p) => p.gapBefore), [false, false, true, false]);
      expect(route.points[2].hop, 2);
      expect(route.points.last.snr, 6.5);
    });

    test('unplaced last hop: the line to our radio is dashed; no origin: starts at the first placed hop', () {
      final route = buildRoute(r, ['B2', 'C3'], end: own);
      expect(route.points.first.kind, RoutePointKind.hop);
      expect(route.points.first.gapBefore, isFalse);
      expect(route.points.last.gapBefore, isTrue);
    });

    test('unplaced hops before the first point leave no dash', () {
      final route = buildRoute(r, ['C3', 'B2'], end: own);
      expect(route.points.first.gapBefore, isFalse);
    });

    test('nothing placed and no radio position: nothing to draw', () {
      final route = buildRoute(r, ['A1', 'C3']);
      expect(route.points, isEmpty);
      expect(route.drawable, isFalse);
    });

    test('picks place an ambiguous hop', () {
      final route = buildRoute(r, ['A1'], end: own, picks: {'A1': key('a1aa')});
      expect(route.points.first.at, const GeoPoint(50.1, 19.9));
      expect(route.drawable, isTrue);
    });

    test('shared lines are drawn once, by the primary route', () {
      final a = buildRoute(r, ['B2', 'D4E5'], origin: sender, end: own);
      final b = buildRoute(r, ['B2', 'A1'], origin: sender, end: own, picks: {'A1': key('a1aa')});
      final segs = routeLines([a, b], primary: 1);
      // b: sender-B2, B2-A1, A1-own; a adds only B2-D4E5 and D4E5-own.
      expect(segs.where((s) => s.route == 1), hasLength(3));
      expect(segs.where((s) => s.route == 0), hasLength(2));
    });

    test('an own message: from our radio and back to it', () {
      final route = buildRoute(r, ['B2'], origin: own, end: own);
      final segs = routeLines([route]);
      expect(segs, hasLength(1)); // own-B2 and B2-own are one line
    });

    test('a trace out and back keeps the SNR of both passes', () {
      final t = traceTokens([
        (hash: 'b2', snr: 5.0),
        (hash: 'd4e5', snr: 2.25),
        (hash: 'b2', snr: 4.0),
        (hash: null, snr: 7.5),
      ]);
      expect(t.tokens, ['b2', 'd4e5', 'b2']);
      expect(t.endSnr, 7.5);
      final route = buildRoute(r, t.tokens, origin: own, end: own, snrs: t.snrs, endSnr: t.endSnr);
      final segs = routeLines([route]);
      expect(segs, hasLength(2));
      expect(segs[0].snrs, [5.0, 7.5]); // own->B2 out, B2->own back
      expect(segs[1].snrs, [2.25, 4.0]);
    });
  });

  group('copies of a message', () {
    const m = ChatMessage(id: 'cm:1', conversationId: 'c:1', text: 'hi', ts: 1, own: false, hops: 2, snr: 6.0, hashSize: 1);
    final echoes = [
      const EchoInfo(path: '', snr: 9.0, hashSize: 1),
      const EchoInfo(path: 'b2a1c3', snr: 1.0, hashSize: 1),
      const EchoInfo(path: 'b2a1', snr: 6.25, hashSize: 1),
      const EchoInfo(path: 'd4e5', snr: 3.0, hashSize: 2),
      const EchoInfo(path: null, snr: 3.0, hashSize: 1),
      const EchoInfo(path: 'b2a', snr: 3.0, hashSize: 1),
    ];

    test('segments per copy by its own hash size; partial and damaged ones', () {
      final v = echoViews(m, echoes);
      expect(v[3].segments, ['D4E5']);
      expect(v[4].damaged, isTrue);
      expect(v[5].segments, ['B2', 'A']); // trailing partial kept, as the web UI
      expect(r.resolve('A').ambiguous, isTrue);
    });

    test('the decoded copy first (the main route), else the shortest routed one', () {
      final v = echoViews(m, echoes);
      final hops = [for (final x in v) x.damaged ? null : x.hops];
      final decoded = v.indexWhere((x) => x.delivered);
      expect(decoded, 2);
      expect(defaultCopy(hops, decoded: decoded), 2);
      expect(defaultCopy(hops), 3); // 1 hop, the first such
      expect(defaultCopy(hops, decoded: 0), 3); // a direct copy is not routed
      expect(defaultCopy([0, null]), isNull);
    });

    test('a copy in one line: three hops, else the first and the last', () {
      expect(compactRoute(['A1', 'B2', 'C3']), 'A1 \u2192 B2 \u2192 C3');
      expect(compactRoute(['A1', 'B2', 'C3', 'D4']), 'A1 \u2192 \u2026 \u2192 D4');
    });
  });

  group('discovery', () {
    test('result parsing', () {
      final nodes = DiscoveredNode.listOf({
        'nodes': [
          {'SNR': 7.25, 'RSSI': -60, 'path_len': 0, 'node_type': 2, 'SNR_in': 5.5, 'tag': '01020304', 'pubkey': key('B2AA')},
          {'SNR': 1.0, 'node_type': 1, 'pubkey': 'a1aa000000000000'},
          {'SNR': 1.0, 'node_type': 1, 'pubkey': 'zz'},
          'junk',
        ],
      });
      expect(nodes, hasLength(2));
      expect(nodes[0].key, key('b2aa'));
      expect(nodes[0].type, NodeType.repeater);
      expect(nodes[0].snr, 7.25);
      expect(nodes[0].snrThere, 5.5);
      expect(nodes[0].rssi, -60);
      expect(nodes[1].fullKey, isFalse);
      expect(DiscoveredNode.listOf(null), isEmpty);
    });

    test('contact of a node: whole key, or a prefix matching one contact', () {
      expect(contactOfDiscovered(contacts, DiscoveredNode(key: key('b2aa'), type: NodeType.repeater))?.name, 'Rep B2');
      expect(contactOfDiscovered(contacts, const DiscoveredNode(key: 'b2aa000000000000', type: NodeType.repeater))?.name,
          'Rep B2');
      // a prefix shared by several contacts names none
      expect(
          contactOfDiscovered([...contacts, c('b2aa000000000000ff', 'Twin')],
              const DiscoveredNode(key: 'b2aa000000000000', type: NodeType.repeater)),
          isNull);
    });
  });

  group('screens', () {
    setUp(() {
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(900, 2400);
      view.devicePixelRatio = 1;
    });
    tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio());

    const msg = ChatMessage(
        id: 'cm:7', conversationId: 'c:1', text: 'hello', ts: 1, own: false, hops: 2, snr: 6.0, hashSize: 1, sender: 'Alice', echoes: 3);
    final details = MessageDetails(message: msg, echoes: const [
      EchoInfo(path: 'b2a1', snr: 6.0, hashSize: 1, ts: 1),
      EchoInfo(path: 'c3', snr: 2.0, hashSize: 1, ts: 2),
      EchoInfo(path: '', snr: 9.0, hashSize: 1, ts: 3),
    ], hasMore: true);

    testWidgets('route map: copies, the decoded one shown, candidates picked and undone', (t) async {
      final b = RouteBackend(details, contacts);
      await t.pumpWidget(app(RouteMapPage(serverId: 's', message: msg),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      expect(find.text('B2 → A1'), findsOneWidget);
      expect(find.text('C3'), findsOneWidget);
      expect(find.textContaining('decoded'), findsOneWidget);
      expect(find.textContaining('Not drawn: 1'), findsOneWidget);
      expect(find.text('The server lists the first 200 copies only.'), findsOneWidget);
      expect(find.text('Message paths (3)'), findsOneWidget);
      // The decoded copy's legend: B2 placed, A1 two candidates.
      expect(find.text('— Rep B2'), findsOneWidget);
      expect(find.text('— 2 candidates:'), findsOneWidget);
      await t.tap(find.widgetWithText(ActionChip, 'Rep A1 south'));
      await t.pumpAndSettle();
      expect(find.text('— Rep A1 south'), findsOneWidget);
      expect(find.text('Reset choices'), findsOneWidget);
      await t.tap(find.text('Reset choices'));
      await t.pumpAndSettle();
      expect(find.text('— 2 candidates:'), findsOneWidget);
      // The other copy: C3 has no position.
      await t.tap(find.text('C3'));
      await t.pumpAndSettle();
      expect(find.text('— Rep C3 nowhere: no position'), findsOneWidget);
      expect(find.text('No hop of this copy has a known position.'), findsOneWidget);
    });

    testWidgets('route map: no name tags; a tap on a hop opens its bubble, a map tap closes it', (t) async {
      final b = RouteBackend(details, contacts);
      await t.pumpWidget(app(RouteMapPage(serverId: 's', message: msg),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      // Which message: sender and text; the hint behind the (i).
      expect(find.descendant(of: find.byKey(const Key('route-message')), matching: find.textContaining('hello')),
          findsOneWidget);
      expect(find.textContaining('Alice'), findsOneWidget);
      expect(find.textContaining('From the sender'), findsNothing);
      await t.tap(find.byKey(const Key('route-map-hint')));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('From the sender'), findsOneWidget);
      await t.pump(const Duration(seconds: 31));
      await t.pumpAndSettle();
      // The name is in the legend only, not next to the point.
      expect(find.text('Rep B2'), findsNothing);
      expect(find.text('— Rep B2'), findsOneWidget);
      final lines = t.widgetList<PolylineLayer>(find.byType(PolylineLayer)).expand((l) => l.polylines);
      expect(lines.map((p) => p.strokeWidth).reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(2.5));
      await t.tap(find.byKey(const Key('route-hop-0')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('route-bubble')), findsOneWidget);
      expect(find.text('1. Rep B2'), findsOneWidget);
      await t.tap(find.byKey(const Key('route-hop-0'))); // the same point again closes it
      await t.pumpAndSettle();
      expect(find.byKey(const Key('route-bubble')), findsNothing);
      await t.tap(find.byKey(const Key('route-hop-0')));
      await t.pumpAndSettle();
      await t.tapAt(t.getTopLeft(find.byType(FlutterMap)) + const Offset(20, 20));
      await t.pump(const Duration(milliseconds: 600)); // past the double-tap wait
      await t.pumpAndSettle();
      expect(find.byKey(const Key('route-bubble')), findsNothing);
    });

    testWidgets('route map: no copy through a repeater', (t) async {
      final b = RouteBackend(
          const MessageDetails(message: msg, echoes: [EchoInfo(path: '', snr: 9.0, hashSize: 1)]), contacts);
      await t.pumpWidget(app(RouteMapPage(serverId: 's', message: msg),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      expect(find.textContaining('No copy came through a repeater'), findsOneWidget);
    });

    testWidgets('trace map: hops with their SNR and back here', (t) async {
      final b = RouteBackend(details, contacts);
      const result = TraceResult(hops: [
        TraceHop(hash: 'b2', snr: 5.0),
        TraceHop(hash: 'a1', snr: 2.25),
        TraceHop(hash: 'b2', snr: 4.0),
        TraceHop(snr: 7.5),
      ]);
      await t.pumpWidget(app(const TraceMapPage(serverId: 's', result: result),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      expect(find.text('— Rep B2'), findsNWidgets(2));
      expect(find.text('— 2 candidates:'), findsOneWidget);
      expect(find.text('5.00 dB'), findsOneWidget);
      expect(find.text('Back at this radio: 7.50 dB'), findsOneWidget);
    });

    testWidgets('discovery: type asked, names from contacts, strongest first', (t) async {
      final b = RouteBackend(details, contacts, nodes: [
        const DiscoveredNode(key: 'f0f0f0f0f0f0f0f0', type: NodeType.chat, snr: 1.0, snrThere: 2.0),
        DiscoveredNode(key: key('b2aa'), type: NodeType.repeater, snr: 8.0, snrThere: 6.5, rssi: -70),
      ]);
      await t.pumpWidget(app(const DiscoverPage(serverId: 's'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNWidgets(3)); // all, and the two types that answer
      await t.tap(find.widgetWithText(ChoiceChip, 'Repeater'));
      await t.pump();
      await t.tap(find.text('Discover'));
      await t.pumpAndSettle();
      expect(b.askedType, NodeType.repeater);
      expect(find.text('2 nodes answered'), findsOneWidget);
      final rep = t.getTopLeft(find.text('Rep B2'));
      final other = t.getTopLeft(find.text('Not in contacts'));
      expect(rep.dy, lessThan(other.dy));
      expect(find.textContaining('Only the start of its key'), findsOneWidget);
      await t.tap(find.text('Show on the map'));
      await t.pumpAndSettle();
      expect(find.text('1 of 2 on the map'), findsOneWidget);
    });
  });

  test('maps never turn: north stays up', () {
    expect(InteractiveFlag.hasFlag(mapInteraction.flags, InteractiveFlag.rotate), isFalse);
    expect(InteractiveFlag.hasFlag(mapInteraction.flags, InteractiveFlag.pinchZoom), isTrue);
    expect(InteractiveFlag.hasFlag(mapInteraction.flags, InteractiveFlag.drag), isTrue);
  });
}
