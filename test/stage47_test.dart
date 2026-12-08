// Stage 4.7: channel management (add, join by link / QR / #name / key,
// share, delete, region per channel, chats list search and sort).
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/channels/channel_actions.dart';
import 'package:mc_app/features/channels/channel_info_page.dart';
import 'package:mc_app/features/conversations/chat_format.dart' as fmt;
import 'package:mc_app/features/conversations/conversations_page.dart' show shownChats;
import 'package:mc_app/features/conversations/message_text.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/manage_source.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/features/sync/sync_engine.dart';
import 'package:material_ui/material_ui.dart' hide Table;

import 'chat_widgets_test.dart' show FakeBackend, app;
import 'outbox_test.dart' show FakeWrites;
import 'stage45_test.dart' show FakeManage;
import 'support/fake_server.dart';

// Computed with the server's own rule (app/services/channels.py hashtag_key,
// app/domain/ids.py channel_id) in Python.
const kTestKey = '9cd8fcf22a47333b591d96a2b848b73f'; // #test
const kTestId = 'kd9f4e8fd5a720b48';
const kPrivKey = '0123456789abcdef0123456789abcdef';
const kPrivId = 'k223e0a160af9da0a';

Map<String, dynamic> channelJson(String id, String name, {int slot = 3, String? region}) => {
      'conversation': 'c:$id',
      'id': id,
      'is_public': false,
      'name': name,
      'region': region,
      'slot': slot,
    };

class _Manage extends FakeManage {
  final created = <v1.ChannelCreate>[];
  final deleted = <String>[];
  final regionPatches = <(String, String?)>[];
  final regionsAdded = <String>[];
  Object? createError;

  /// Runs when the channel is written (the server's events for the next sync).
  void Function(String id)? onDelete;
  void Function(v1.ChannelCreate body)? onCreate;

  @override
  Future<v1.Channel> createChannel(v1.ChannelCreate body, String? radio) async {
    created.add(body);
    if (createError != null) throw createError!;
    onCreate?.call(body);
    final id = body.name.startsWith('#') ? kTestId : kPrivId;
    return v1.Channel.fromJson(channelJson(id, body.name, region: body.region));
  }

  @override
  Future<void> deleteChannel(String channelId, String? radio) async {
    deleted.add(channelId);
    onDelete?.call(channelId);
  }

  @override
  Future<void> updateChannel(String channelId, v1.ChannelUpdate body, String? radio) async =>
      regionPatches.add((channelId, body.region));

  @override
  Future<v1.Region> createRegion(String name, String? radio) async {
    regionsAdded.add(name);
    return v1.Region.fromJson({'id': 7, 'name': name, 'is_default': false});
  }
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

ConversationSummary conv(String id, String name, {int? ts, ConversationKind kind = ConversationKind.channel}) =>
    ConversationSummary(
      id: id,
      kind: kind,
      name: name,
      unreadCount: 0,
      attentionCount: 0,
      muted: false,
      favorite: false,
      lastTs: ts,
    );

/// A backend for the channel screens: a list, slots and regions.
class _ChannelBackend extends FakeBackend {
  _ChannelBackend({this.list = const [], super.myRole, this.used = 5, this.max = 40, this.regionNames = const []});
  final List<ConversationSummary> list;
  final int used;
  final int max;
  final List<String> regionNames;
  final joined = <(String, String?, String?)>[];

  @override
  Stream<List<ConversationSummary>> watchConversations() => Stream.value(list);
  @override
  Future<RadioDetails?> radioDetails() async => RadioDetails(channelsUsed: used, channelsMax: max);
  @override
  Future<List<RegionInfo>> regions() async => [
        for (final (i, n) in regionNames.indexed) RegionInfo(id: i + 1, name: n),
      ];
  final regionsAdded = <String>[];
  @override
  Future<RegionInfo> addRegion(String name) async {
    regionsAdded.add(name);
    return RegionInfo(id: 9, name: name);
  }

  @override
  Future<String> addChannel(ChannelInvite invite, {String? region}) async {
    joined.add((invite.name, invite.key, region));
    return 'c:${invite.channelId ?? kPrivId}';
  }
}

class _StreamBackend extends _ChannelBackend {
  _StreamBackend(this.lists);
  final Stream<List<ConversationSummary>> lists;
  @override
  Stream<List<ConversationSummary>> watchConversations() => lists;
  @override
  Future<ChannelInfo> channelInfo(String conversationId) async =>
      ChannelInfo(id: conversationId.substring(2), conversationId: conversationId, name: '#bot', slot: 3);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('keys and ids', () {
    test('a #name has the server\'s key and id', () {
      expect(hashtagKeyHex('#test'), kTestKey);
      expect(channelIdForKey(kTestKey), kTestId);
      expect(const ChannelInvite(name: '#test').channelId, kTestId);
      // Case matters: another channel.
      expect(hashtagKeyHex('#Test'), isNot(kTestKey));
      expect(hashtagKeyHex('#Krakow'), '22d2d35b761b6587d736465a9a54084d');
      expect(hashtagKeyHex('#zażółć'), '79724d0c124a7d2d0a92e117b82fe806');
    });

    test('a private key has the server\'s id; without a key there is none', () {
      expect(channelIdForKey(kPrivKey), kPrivId);
      expect(channelIdForKey(kPrivKey.toUpperCase()), kPrivId);
      expect(const ChannelInvite(name: 'Team', key: kPrivKey).channelId, kPrivId);
      expect(const ChannelInvite(name: 'Team').channelId, isNull);
    });
  });

  group('links', () {
    test('the official link with a key and a region scope', () {
      final i = ChannelInvite.parseLink('meshcore://channel/add?name=Team%20A&secret=${kPrivKey.toUpperCase()}&region_scope=%23pl')!;
      expect(i.name, 'Team A');
      expect(i.key, kPrivKey);
      expect(i.regionScope, '#pl');
      expect(i.hashtag, isFalse);
    });

    test('a #name without a secret; a private one needs it', () {
      expect(ChannelInvite.parseLink('meshcore://channel/add?name=%23test')!.channelId, kTestId);
      expect(ChannelInvite.parseLink('meshcore://channel/add?name=Team'), isNull);
    });

    test('bad or doubtful links are refused', () {
      expect(ChannelInvite.parseLink('meshcore://channel/add?name=T&secret=123'), isNull);
      expect(ChannelInvite.parseLink('meshcore://channel/add?name=T&secret=${'0' * 32}'), isNull);
      expect(ChannelInvite.parseLink('meshcore://channel/add?secret=$kPrivKey'), isNull);
      // A repeated parameter could show one channel and join another.
      expect(ChannelInvite.parseLink('meshcore://channel/add?name=A&name=B&secret=$kPrivKey'), isNull);
      expect(ChannelInvite.parseLink('meshcore://contact/add?name=A&public_key=${'a' * 64}'), isNull);
      expect(ChannelInvite.parseLink('https://example.org/channel/add?name=%23x'), isNull);
      expect(ChannelInvite.parseLink('meshcore://channel/add?name=${'x' * 32}&secret=$kPrivKey'), isNull);
    });

    test('scanned or pasted text: a link or a bare #name', () {
      expect(parseChannelText('  #test ')!.name, '#test');
      expect(parseChannelText('#two words'), isNull);
      expect(parseChannelText('hello'), isNull);
      expect(parseChannelText('meshcore://channel/add?name=%23test')!.name, '#test');
    });
  });

  group('names, keys, regions', () {
    test('name rules as the server\'s', () {
      expect(channelNameError('Team_1-a', hasKey: false), isNull);
      expect(channelNameError('Team A', hasKey: false), ChannelNameError.badChars);
      expect(channelNameError('Team A', hasKey: true), isNull);
      expect(channelNameError('#any thing', hasKey: false), isNull);
      expect(channelNameError('', hasKey: false), ChannelNameError.empty);
      expect(channelNameError('#', hasKey: false), ChannelNameError.empty);
      expect(channelNameError('a' * 31, hasKey: false), isNull);
      expect(channelNameError('a' * 32, hasKey: false), ChannelNameError.tooLong);
      // Two-byte letters: # + 15 = 31 bytes, # + 16 = 33.
      expect(channelNameError('#${'ą' * 15}', hasKey: true), isNull);
      expect(channelNameError('#${'ą' * 16}', hasKey: true), ChannelNameError.tooLong);
      expect(channelNameError('a\tb', hasKey: true), ChannelNameError.badChars);
    });

    test('key rules', () {
      expect(channelKeyError(kPrivKey), isNull);
      expect(channelKeyError(kPrivKey.toUpperCase()), isNull);
      expect(channelKeyError('abc'), ChannelKeyError.format);
      expect(channelKeyError('0' * 32), ChannelKeyError.allZero);
    });

    test('a shared scope matches the registry as the web UI does', () {
      expect(matchRegion('#pl', ['de', 'pl']), 'pl');
      // Another case is another scope key: not the sender's region.
      expect(matchRegion('#pl', ['de', 'PL']), isNull);
      expect(matchRegion('pl-ma', ['pl', 'pl-ma']), 'pl-ma');
      expect(matchRegion('#cz', ['pl']), isNull);
      expect(matchRegion('#', ['pl']), isNull);
    });
  });

  group('the radio has it already', () {
    final list = [
      conv('c:pub', 'Public'),
      conv('c:$kTestId', '#test'),
      conv('c:kother', 'Team'),
      conv('d:${'a' * 64}', 'Team', kind: ConversationKind.direct),
    ];

    test('joined: same key', () {
      expect(joinedConversation(list, const ChannelInvite(name: '#test')), 'c:$kTestId');
      expect(joinedConversation(list, const ChannelInvite(name: '#Test')), isNull);
      expect(joinedConversation(list, const ChannelInvite(name: 'Team', key: kPrivKey)), isNull);
    });

    test('a channel known by name only (n id) is left to the server', () {
      final l = [conv('c:n0123456789abcdef', 'Team')];
      expect(nameTakenBy(l, const ChannelInvite(name: 'Team', key: kPrivKey)), isNull);
    });

    test('a name taken by another key is a conflict, a DM of that name is not', () {
      expect(nameTakenBy(list, const ChannelInvite(name: 'team', key: kPrivKey))?.id, 'c:kother');
      expect(nameTakenBy(list, const ChannelInvite(name: '#test')), isNull);
      expect(nameTakenBy(list, const ChannelInvite(name: 'Other', key: kPrivKey)), isNull);
    });
  });

  group('chats list', () {
    final list = [
      conv('c:b', '#beta', ts: 30),
      conv('d:x', 'zed', ts: 20, kind: ConversationKind.direct),
      conv('c:a', 'Alpha', ts: 10),
      conv('c:p', 'Public'),
    ];
    String t(ConversationSummary c) => c.name;

    test('recent keeps the newest-first order; A-Z ignores # and case', () {
      expect(shownChats(list, '', 'recent', t).map((c) => c.id), ['c:b', 'd:x', 'c:a', 'c:p']);
      expect(shownChats(list, '', 'name', t).map((c) => c.id), ['c:a', 'c:b', 'c:p', 'd:x']);
    });

    test('search by the shown name, any case, # optional', () {
      expect(shownChats(list, 'BET', 'recent', t).map((c) => c.id), ['c:b']);
      expect(shownChats(list, '#be', 'recent', t).map((c) => c.id), ['c:b']);
      expect(shownChats(list, 'E', 'name', t).map((c) => c.id), ['c:b', 'd:x']);
      expect(shownChats(list, 'nothing', 'name', t), isEmpty);
    });
  });

  group('server errors', () {
    test('channel_exists carries the channel; a 400 its message', () {
      final a = actionFailedOf(httpError(409, {
        'error': {'code': 'channel_exists', 'message': 'there', 'channel': kTestId},
      }));
      expect(a.code, 'channel_exists');
      expect(a.channel, kTestId);
      final b = actionFailedOf(httpError(400, {
        'error': {'code': 'invalid_request', 'message': ' region must be the name of an existing region '},
      }));
      expect(b.message, 'region must be the name of an existing region');
      expect(b.channel, isNull);
      expect(actionFailedOf(httpError(504, {'error': {'code': 'radio_timeout'}})).maybeDone, isTrue);
    });
  });

  group('backend', () {
    late _Manage manage;
    late FakeSyncSource sync;
    late RemoteBackend backend;
    late DataDb db;

    Future<List<String>> convIds() async => (await db.watchConversationRows().first).map((c) => c.id).toList();

    setUp(() async {
      db = DataDb.memory();
      manage = _Manage();
      sync = FakeSyncSource();
      await db.setState('cursor', 'r.1');
      await db.setState('radio', 'aa11');
      await db.replaceConversations([
        conversationRow(v1.Conversation.fromJson(convJson('c:pub', 'Public'))),
        conversationRow(v1.Conversation.fromJson(convJson('c:kbot', '#bot'))),
      ]);
      sync.convs = [convJson('c:pub', 'Public'), convJson('c:kbot', '#bot')];
      backend = RemoteBackend(
        serverId: 's1',
        dataDir: Directory.systemTemp,
        source: sync,
        writes: FakeWrites(),
        sink: _Sink(),
        manage: manage,
        lastRadio: 'aa11',
        openDb: (_, _, _) => db,
      );
      await backend.start();
    });
    tearDown(() => backend.dispose());

    test('a #name is sent without its key, with the region; the sync stores it before it returns', () async {
      manage.onCreate = (body) {
        sync.convs = [...sync.convs, convJson('c:$kTestId', '#test')];
        sync.pages['r.1'] = pageJson(cursor: 'r.2', events: [
          eventJson('channel.added', 'channel', kTestId, 'r.2', conversation: 'c:$kTestId'),
        ]);
      };
      final id = await backend.addChannel(
          ChannelInvite(name: '#test', key: hashtagKeyHex('#test')), region: 'pl');
      expect(id, 'c:$kTestId');
      expect(manage.created.single.name, '#test');
      expect(manage.created.single.key, isNull);
      expect(manage.created.single.region, 'pl');
      expect(await convIds(), contains('c:$kTestId'));
    });

    test('a private key goes as it is; a new private channel goes without one', () async {
      await backend.addChannel(const ChannelInvite(name: 'Team', key: kPrivKey));
      await backend.addChannel(const ChannelInvite(name: 'Fresh'));
      expect(manage.created.map((c) => c.key), [kPrivKey, null]);
    });

    test('a #name with another key goes with it (the server explains its 400)', () async {
      await backend.addChannel(const ChannelInvite(name: '#test', key: kPrivKey));
      expect(manage.created.single.key, kPrivKey);
    });

    test('already on the radio: the code and the channel come back', () async {
      manage.createError = httpError(409, {
        'error': {'code': 'channel_exists', 'message': 'x', 'channel': kTestId},
      });
      await expectLater(
        backend.addChannel(const ChannelInvite(name: '#test')),
        throwsA(isA<ActionFailed>()
            .having((e) => e.code, 'code', 'channel_exists')
            .having((e) => e.channel, 'channel', kTestId)),
      );
    });

    test('delete: the sync after it drops the channel and goes on (no 404 stall)', () async {
      manage.onDelete = (id) {
        sync.gone.add('c:$id');
        sync.convs = [convJson('c:pub', 'Public')];
        sync.pages['r.1'] = pageJson(cursor: 'r.2', events: [
          eventJson('channel.messages_cleared', 'channel', id, 'r.2', conversation: 'c:$id', data: {'slot': 3, 'count': 1}),
          eventJson('channel.removed', 'channel', id, 'r.2', data: {'slot': 3}),
        ]);
      };
      final status = backend.watchStatus();
      await db.setDraft('c:kbot', 'unsent');
      expect(await backend.deleteChannel('c:kbot'), isTrue);
      expect(manage.deleted, ['kbot']);
      expect(await db.draft('c:kbot'), isNull);
      expect(await convIds(), ['c:pub']);
      expect(await db.getState('cursor'), 'r.2');
      expect((await status.first).lastSyncError, isNull);
    });

    test('delete of a channel in two slots: it stays, and so does its draft', () async {
      // The server empties the highest slot only (channel.changed).
      manage.onDelete = (id) => sync.pages['r.1'] = pageJson(cursor: 'r.2', events: [
            eventJson('channel.changed', 'channel', id, 'r.2', data: {'slot': 4}),
          ]);
      await db.setDraft('c:kbot', 'unsent');
      expect(await backend.deleteChannel('c:kbot'), isFalse);
      expect(await convIds(), contains('c:kbot'));
      expect(await db.draft('c:kbot'), 'unsent');
    });

    test('region: a name, or an empty string to clear it', () async {
      await backend.setChannelRegion('c:kbot', 'pl');
      await backend.setChannelRegion('c:kbot', null);
      expect(manage.regionPatches, [('kbot', 'pl'), ('kbot', '')]);
    });

    test('channel writes refuse a conversation that is no channel', () async {
      await expectLater(backend.deleteChannel('d:${'a' * 64}'),
          throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'not_a_channel')));
      expect(manage.deleted, isEmpty);
    });
  });

  group('screens', () {
    Future<void> openJoin(WidgetTester tester, _ChannelBackend b, ChannelInvite invite) async {
      await tester.pumpWidget(app(
        Consumer(builder: (context, ref, _) {
          // Loaded as the app would have them.
          ref.watch(conversationsProvider('s1'));
          ref.watch(roleProvider('s1'));
          return Scaffold(
            body: TextButton(
              onPressed: () => confirmJoinChannel(context, ref, 's1', invite),
              child: const Text('go'),
            ),
          );
        }),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('join sheet: slots, a known shared region, join', (tester) async {
      final b = _ChannelBackend(regionNames: ['pl']);
      await openJoin(tester, b, const ChannelInvite(name: 'Team', key: kPrivKey, regionScope: '#pl'));
      expect(find.text('Free channel slots on the radio: 35 of 40.'), findsOneWidget);
      expect(find.text('Send in region pl'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Join'));
      await tester.pumpAndSettle();
      expect(b.joined.single, ('Team', kPrivKey, 'pl'));
    });

    testWidgets('join sheet: the radio is full, Join is off', (tester) async {
      final b = _ChannelBackend(used: 40, max: 40);
      await openJoin(tester, b, const ChannelInvite(name: '#test'));
      expect(find.textContaining('All 40 channel slots'), findsOneWidget);
      final join = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Join'));
      expect(join.onPressed, isNull);
    });

    testWidgets('join sheet: an unknown region is offered to be added', (tester) async {
      final b = _ChannelBackend(regionNames: ['de']);
      await openJoin(tester, b, const ChannelInvite(name: '#test', regionScope: '#pl'));
      expect(find.text('Add region pl and send in it'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Join'));
      await tester.pumpAndSettle();
      expect(b.regionsAdded, ['pl']);
      expect(b.joined.single, ('#test', null, 'pl'));
    });

    testWidgets('join sheet: the region left out when unticked', (tester) async {
      final b = _ChannelBackend(regionNames: ['de']);
      await openJoin(tester, b, const ChannelInvite(name: '#test', regionScope: '#pl'));
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Join'));
      await tester.pumpAndSettle();
      expect(b.regionsAdded, isEmpty);
      expect(b.joined.single, ('#test', null, null));
    });

    testWidgets('join sheet: a name taken by another key cannot be joined', (tester) async {
      final b = _ChannelBackend(list: [conv('c:kother', 'Team')]);
      await openJoin(tester, b, const ChannelInvite(name: 'Team', key: kPrivKey));
      expect(find.textContaining('another channel called Team'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Join')).onPressed, isNull);
    });

    testWidgets('a channel on the radio already opens instead of a sheet', (tester) async {
      final b = _ChannelBackend(list: [conv('c:$kTestId', '#test')]);
      await openJoin(tester, b, const ChannelInvite(name: '#test'));
      expect(find.text('#test is already on the radio.'), findsOneWidget);
      expect(find.text('Join a channel'), findsNothing);
    });

    testWidgets('a viewer gets no join sheet', (tester) async {
      final b = _ChannelBackend(myRole: DeviceRole.viewer);
      await openJoin(tester, b, const ChannelInvite(name: '#test'));
      expect(find.text('Join a channel'), findsNothing);
      expect(b.joined, isEmpty);
    });

    Future<void> card(WidgetTester tester, _ChannelBackend b, fmt.ChannelShare share) async {
      await tester.pumpWidget(app(
        Scaffold(body: ShareCard(share: share, own: false, serverId: 's1')),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
    }

    const shared = fmt.ChannelShare('meshcore://channel/add?name=%23test', name: '#test');

    testWidgets('share card: Join for the owner opens the join sheet', (tester) async {
      await card(tester, _ChannelBackend(), shared);
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(find.text('Join a channel'), findsOneWidget);
    });

    testWidgets('share card: a link the parser refuses offers no Join', (tester) async {
      await card(tester, _ChannelBackend(),
          fmt.ChannelShare('meshcore://channel/add?name=T&secret=${'0' * 32}', name: 'T', secret: '0' * 32));
      expect(find.text('Join'), findsNothing);
      expect(find.text('Copy link'), findsOneWidget);
    });

    testWidgets('share card: a viewer can only copy', (tester) async {
      await card(tester, _ChannelBackend(myRole: DeviceRole.viewer), shared);
      expect(find.text('Join'), findsNothing);
      expect(find.text('Copy link'), findsOneWidget);
    });

    testWidgets('share card: on the radio already', (tester) async {
      await card(tester, _ChannelBackend(list: [conv('c:$kTestId', '#test')]), shared);
      expect(find.text('Already on the radio'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('share card: a name taken by another key', (tester) async {
      // #TEST has another key than #test, but the names clash for people.
      await card(tester, _ChannelBackend(list: [conv('c:kother', '#TEST')]), shared);
      expect(find.text('Name taken by another key'), findsOneWidget);
      expect(find.text('Join'), findsNothing);
    });

    Future<void> tapTag(WidgetTester tester, _ChannelBackend b, String name) async {
      await tester.pumpWidget(app(
        Consumer(builder: (context, ref, _) {
          ref.watch(conversationsProvider('s1'));
          ref.watch(roleProvider('s1'));
          return Scaffold(
            body: TextButton(onPressed: () => openOrJoinHashtag(context, ref, 's1', name), child: const Text('tag')),
          );
        }),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('tag'));
      await tester.pumpAndSettle();
    }

    testWidgets('#hashtag in a message: the owner is offered to join', (tester) async {
      await tapTag(tester, _ChannelBackend(), '#test');
      expect(find.text('Join a channel'), findsOneWidget);
      expect(find.text('#test'), findsOneWidget);
    });

    testWidgets('#hashtag in a message: a viewer is told it is not here', (tester) async {
      await tapTag(tester, _ChannelBackend(myRole: DeviceRole.viewer), '#test');
      expect(find.text('Join a channel'), findsNothing);
      expect(find.text('#test is not on this radio.'), findsOneWidget);
    });

    testWidgets('the channel page closes when the channel leaves the list', (tester) async {
      final lists = StreamController<List<ConversationSummary>>();
      final b = _StreamBackend(lists.stream);
      await tester.pumpWidget(app(
        Builder(builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const ChannelInfoPage(serverId: 's1', conversationId: 'c:kbot'))),
              child: const Text('open'),
            )),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      lists.add([conv('c:kbot', '#bot')]);
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Slot on the radio'), findsOneWidget);
      // Deleted (here or on another device): the sync drops it.
      lists.add([]);
      await tester.pumpAndSettle();
      expect(find.text('Slot on the radio'), findsNothing);
      expect(find.text('open'), findsOneWidget);
      unawaited(lists.close());
    });
  });
}
