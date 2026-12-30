// Stage 4.8: notification profiles and mute, message search, room switches,
// paired devices.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/notifications/notify_profiles_page.dart';
import 'package:mc_app/features/rooms/room_settings_page.dart';
import 'package:mc_app/features/search/search_page.dart';
import 'package:mc_app/features/servers/devices_page.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/features/sync/sync_engine.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart' hide Table;

import 'chat_widgets_test.dart' show FakeBackend, app, chMsg;
import 'outbox_test.dart' show FakeWrites;
import 'stage45_test.dart' show FakeManage;
import 'support/fake_server.dart';

const kRoom = 'b1b2b3b4b5b6b7b8b9b0b1b2b3b4b5b6b7b8b9b0b1b2b3b4b5b6b7b8b9b0b1b2';

Map<String, dynamic> roomJson({bool muted = false, bool hasPassword = true, bool autoLogin = false, String viewers = 'read'}) => {
      'public_key': kRoom,
      'name': 'Club room',
      'conversation': 'd:$kRoom',
      'can_post': true,
      'viewers': viewers,
      'muted': muted,
      'has_password': hasPassword,
      'auto_login': autoLogin,
      'last_login_at': null,
      'last_login_role': null,
      'session': {'logged_in': false, 'role': null, 'logged_in_at': null, 'last_heard': null, 'stale': false},
    };

Map<String, dynamic> profileJson(String id, String name, {String match = 'any', List<Map<String, dynamic>>? rules}) => {
      'id': id,
      'name': name,
      'match': match,
      'rules': rules ?? [
        {'type': 'mention'},
      ],
    };

class _Manage extends FakeManage {
  final channelPatches = <(String, Map<String, dynamic>)>[];
  final roomPatches = <Map<String, dynamic>>[];
  final profileWrites = <(String?, Map<String, dynamic>)>[];
  final searches = <(String, String?, String?)>[];
  final revoked = <int>[];
  Object? profileError;
  v1.PairingState? pairing;
  bool pairingCancelled = false;

  @override
  Future<v1.Me> me() async => v1.Me.fromJson(
      {'auth': 'on', 'device_id': 2, 'kind': 'token', 'name': 'phone', 'role': 'owner', 'viewer_can_send': true});

  @override
  Future<void> updateChannel(String channelId, v1.ChannelUpdate body, String? radio) async =>
      channelPatches.add((channelId, jsonDecode(jsonEncode(body)) as Map<String, dynamic>));

  @override
  Future<v1.Room> room(String key) async => v1.Room.fromJson(roomJson());

  @override
  Future<v1.Room> updateRoom(String key, v1.RoomUpdate body, String? radio) async {
    final j = jsonDecode(jsonEncode(body)) as Map<String, dynamic>;
    roomPatches.add(j);
    return v1.Room.fromJson(roomJson(muted: j['muted'] == true));
  }

  @override
  Future<List<v1.NotificationProfile>> notifyProfiles() async =>
      [v1.NotificationProfile.fromJson(profileJson('p1', 'Mentions'))];

  @override
  Future<v1.NotificationProfile> createNotifyProfile(v1.NotificationProfileWrite body, String? radio) async {
    if (profileError != null) throw profileError!;
    final j = jsonDecode(jsonEncode(body)) as Map<String, dynamic>;
    profileWrites.add((null, j));
    return v1.NotificationProfile.fromJson({...j, 'id': 'p9', 'match': j['match'] ?? 'any'});
  }

  @override
  Future<v1.NotificationProfile> updateNotifyProfile(String id, v1.NotificationProfileWrite body, String? radio) async {
    final j = jsonDecode(jsonEncode(body)) as Map<String, dynamic>;
    profileWrites.add((id, j));
    return v1.NotificationProfile.fromJson({...j, 'id': id, 'match': j['match'] ?? 'any'});
  }

  @override
  Future<v1.NotificationProfileDeleted> deleteNotifyProfile(String id, String? radio) async =>
      v1.NotificationProfileDeleted.fromJson({'deleted': id, 'channels': ['k1', 'k2']});

  @override
  Future<v1.SearchPage> search(String q, {String? conversation, String? before, int limit = 50}) async {
    searches.add((q, conversation, before));
    return v1.SearchPage.fromJson({
      'next': before == null ? 'n1' : null,
      'truncated': before != null,
      'results': [
        {
          'message': msgJson('cm:${before == null ? 7 : 3}', 'c:pub', 'hello krakow'),
          'snippet': {
            'text': 'hello krakow',
            'ranges': [
              [6, 12],
            ],
          },
        },
      ],
    });
  }

  @override
  Future<List<v1.Device>> devices() async => [
        for (final (id, role, via) in [(2, 'owner', 'code'), (5, 'viewer', 'demo')])
          v1.Device.fromJson({
            'id': id,
            'name': 'dev$id',
            'role': role,
            'paired_via': via,
            'created_at': 1700000000,
            'last_seen_at': null,
            'last_seen_ip': '192.0.2.1',
            'user_agent': null,
            'notify_enabled': true,
            'notify_sound': true,
          }),
      ];

  @override
  Future<void> revokeDevice(int id) async => revoked.add(id);

  @override
  Future<v1.PairingCodeIssued> createPairingCode(v1.PairingCodeRequest body) async => v1.PairingCodeIssued.fromJson({
        'code': 'ABCD-1234',
        'device_name': body.deviceName,
        'expires_at': 1700000600,
        'qr_payload': 'mcwebui://pair?v=1&url=https%3A%2F%2Fexample.org&code=ABCD-1234',
        'qr_png': 'data:image/png;base64,',
        'role': body.role?.value ?? 'viewer',
        'server_url': 'https://example.org',
      });

  @override
  Future<v1.PairingState?> pairingStatus() async => pairing;

  @override
  Future<void> cancelPairingCode() async => pairingCancelled = true;
}

class _Writes extends FakeWrites {
  /// Older pages by the id they are asked before.
  final older = <String, Map<String, dynamic>>{};
  final asked = <String>[];

  @override
  Future<v1.MessagePage> olderMessages(String conversationId, String before, {int limit = 50}) async {
    asked.add(before);
    return v1.MessagePage.fromJson(older[before] ?? {'messages': [], 'has_more': false, 'has_older': false});
  }
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

/// The conversation screen's fake plus what stage 4.8 adds.
class _Backend extends FakeBackend {
  _Backend({super.messages, super.conversation, super.myRole});
  final notifySet = <(String, ChannelNotify)>[];
  final roomUpdates = <Map<String, Object?>>[];
  final searched = <(String, String?)>[];
  final located = <String>[];
  final revoked = <int>[];
  var states = <PairingCodeState>[PairingCodeState.pending];
  var cancelled = false;
  RoomInfo roomNow = const RoomInfo(
    publicKey: kRoom,
    name: 'Club room',
    conversationId: 'd:$kRoom',
    canPost: true,
    hasPassword: false,
    viewers: RoomViewers.read,
  );

  @override
  Future<List<NotifyProfile>> notifyProfiles() async => [
        const NotifyProfile(id: 'p1', name: 'Mentions', rules: [NotifyRule(NotifyRuleType.mention)]),
        ...moreProfiles,
      ];
  final moreProfiles = <NotifyProfile>[];

  @override
  Future<void> setChannelNotify(String conversationId, ChannelNotify notify) async =>
      notifySet.add((conversationId, notify));

  @override
  Future<RoomInfo> room(String publicKey) async => roomNow;

  @override
  Future<RoomInfo> updateRoom(String publicKey, {bool? autoLogin, bool? muted, RoomViewers? viewers, String? password}) async {
    roomUpdates.add({'auto_login': autoLogin, 'muted': muted, 'viewers': viewers, 'password': password});
    return roomNow;
  }

  @override
  Future<List<RoomInfo>> rooms() async => [roomNow];

  @override
  Future<SearchResults> searchMessages(String query, {String? conversationId, String? before, int limit = 50}) async {
    searched.add((query, conversationId));
    searchCalls++;
    if (searchError != null && before != null) throw searchError!;
    return SearchResults(next: searchError != null ? 'more' : null, hits: [
      const SearchHit(
        messageId: 'cm:2',
        conversationId: 'c:pub',
        ts: 1000,
        own: false,
        sender: 'alice',
        snippet: 'meet in krakow',
        ranges: [(8, 14)],
      ),
      for (var i = 0; i < (searchError != null ? 30 : 0); i++)
        SearchHit(messageId: 'cm:${100 + i}', conversationId: 'c:pub', ts: 1000, own: false, snippet: 'x$i', ranges: const []),
    ]);
  }

  @override
  Future<bool> loadUntil(String conversationId, String messageId, {int maxMessages = 3000}) async {
    located.add(messageId);
    if (locateError != null) throw locateError!;
    return found;
  }

  bool found = true;
  Object? locateError;

  /// The database answers later than the page's first frame (as drift does).
  bool slowMessages = false;
  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) => slowMessages
      ? Stream.fromFuture(Future.delayed(const Duration(milliseconds: 50), () => messages))
      : super.watchMessages(conversationId);

  int searchCalls = 0;
  Object? searchError;

  @override
  Future<List<PairedDevice>> pairedDevices() async => const [
        PairedDevice(id: 2, name: 'This phone', owner: true, pairedVia: 'code', createdAt: 1700000000, isThis: true),
        PairedDevice(id: 5, name: 'Tablet', owner: false, pairedVia: 'demo', createdAt: 1700000000, lastSeenAt: 1700000100),
      ];

  @override
  Future<void> revokeDevice(int id) async => revoked.add(id);

  @override
  Future<PairingCodeState> pairingCodeState() async => states.length > 1 ? states.removeAt(0) : states.first;

  @override
  Future<void> cancelPairingCode() async => cancelled = true;
}

ConversationSummary pubConv({bool muted = false, String? profile}) => ConversationSummary(
      id: 'c:pub',
      kind: ConversationKind.channel,
      name: 'Public',
      unreadCount: 0,
      attentionCount: 0,
      muted: muted,
      favorite: false,
      notifyProfile: profile,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final l10n = AppLocalizationsEn();

  group('channel notification mode', () {
    test('a mute wins over a profile; an empty profile is every message', () {
      expect(ChannelNotify.of(muted: true, profile: 'p1'), const ChannelNotify.muted());
      expect(ChannelNotify.of(muted: false, profile: 'p1'), const ChannelNotify.profile('p1'));
      expect(ChannelNotify.of(muted: false, profile: ''), const ChannelNotify.all());
      expect(ChannelNotify.of(muted: false), const ChannelNotify.all());
    });

    test('a profile id the server no longer has reads as every message (the server alerts for all)', () {
      const p = [NotifyProfile(id: 'p1', name: 'Mentions', rules: [NotifyRule(NotifyRuleType.mention)])];
      expect(channelNotifyText(l10n, const ChannelNotify.profile('p1'), p), 'Profile: Mentions');
      expect(channelNotifyText(l10n, const ChannelNotify.profile('gone'), p), l10n.notifyModeAll);
    });

    test('profile summary', () {
      const p = NotifyProfile(id: 'p', name: 'x', matchAll: true, rules: [
        NotifyRule(NotifyRuleType.mention),
        NotifyRule(NotifyRuleType.text, 'krakow'),
        NotifyRule(NotifyRuleType.sender, 'bob'),
      ]);
      expect(notifyProfileSummary(l10n, p), 'mention and text "krakow" and sender "bob"');
    });
  });

  group('backend', () {
    late _Manage manage;
    late _Writes writes;
    late FakeSyncSource sync;
    late RemoteBackend backend;
    late DataDb db;

    setUp(() async {
      db = DataDb.memory();
      manage = _Manage();
      writes = _Writes();
      sync = FakeSyncSource();
      await db.setState('cursor', 'r.1');
      await db.setState('radio', 'aa11');
      sync.convs = [convJson('c:pub', 'Public')];
      await db.replaceConversations([conversationRow(v1.Conversation.fromJson(sync.convs.single))]);
      backend = RemoteBackend(
        serverId: 's1',
        dataDir: Directory.systemTemp,
        source: sync,
        writes: writes,
        sink: _Sink(),
        manage: manage,
        lastRadio: 'aa11',
        openDb: (_, _, _) => db,
      );
      await backend.start();
    });
    tearDown(() => backend.dispose());

    test('channel mode bodies: muted, every message (profile cleared with ""), a profile', () async {
      await backend.setChannelNotify('c:k1', const ChannelNotify.muted());
      await backend.setChannelNotify('c:k1', const ChannelNotify.all());
      await backend.setChannelNotify('c:k1', const ChannelNotify.profile('p1'));
      expect(manage.channelPatches.map((p) => p.$1), ['k1', 'k1', 'k1']);
      expect(manage.channelPatches.map((p) => p.$2).toList(), [
        {'muted': true},
        {'muted': false, 'notify_profile': ''},
        {'notify_profile': 'p1'},
      ]);
      await backend.setChannelNotify('c:k1', const ChannelNotify.anyProfile());
      expect(manage.channelPatches.last.$2, {'notify_profile': '*'});
      expect(() => backend.setChannelNotify('d:abc', const ChannelNotify.muted()), throwsA(isA<ActionFailed>()));
    });

    test('the sync stores a channel profile; the list reads it as the profile mode', () async {
      sync.convs = [
        {...convJson('c:pub', 'Public'), 'notify_profile': 'p1'},
        {...convJson('c:k2', '#busy'), 'muted': true},
      ];
      sync.pages['r.1'] = pageJson(cursor: 'r.2', events: [eventJson('channel.prefs_changed', 'channel', 'pub', 'r.2')]);
      await backend.refresh();
      final list = await backend.watchConversations().first;
      expect(list.firstWhere((c) => c.id == 'c:pub').notify, const ChannelNotify.profile('p1'));
      expect(list.firstWhere((c) => c.id == 'c:k2').notify, const ChannelNotify.muted());
    });

    test('any of the profiles: read from the server, and its count again after a change of the profiles (B16)', () async {
      sync.convs = [{...convJson('c:pub', 'Public'), 'notify_profile': '*'}];
      sync.pages['r.1'] = pageJson(cursor: 'r.2', events: [eventJson('channel.prefs_changed', 'channel', 'pub', 'r.2')]);
      await backend.refresh();
      expect((await backend.watchConversations().first).single.notify, const ChannelNotify.anyProfile());
      sync.convs = [{...sync.convs.single, 'unread_count': 3, 'attention_count': 2}];
      sync.pages['r.2'] = pageJson(cursor: 'r.3', events: [eventJson('setting.changed', 'setting', 'notification_profiles', 'r.3')]);
      await backend.refresh();
      expect((await backend.watchConversations().first).single.attentionCount, 2);
    });

    test('profiles: trimmed body, no value for a mention, match sent; server refusals keep their code', () async {
      final saved = await backend.saveNotifyProfile(const NotifyProfile(id: '', name: ' Busy ', matchAll: true, rules: [
        NotifyRule(NotifyRuleType.mention, 'ignored'),
        NotifyRule(NotifyRuleType.text, ' krakow '),
      ]));
      expect(saved.id, 'p9');
      expect(manage.profileWrites.single.$1, isNull);
      expect(manage.profileWrites.single.$2, <String, Object?>{
        'name': 'Busy',
        'match': 'all',
        'rules': [
          {'type': 'mention'},
          {'type': 'text', 'value': 'krakow'},
        ],
      });
      await backend.saveNotifyProfile(saved, id: 'p9');
      expect(manage.profileWrites.last.$1, 'p9');
      manage.profileError = httpError(409, {'error': {'code': 'profile_exists', 'message': 'x'}});
      await expectLater(
        backend.saveNotifyProfile(saved),
        throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'profile_exists')),
      );
      expect(await backend.deleteNotifyProfile('p9'), ['c:k1', 'c:k2']);
      final read = await backend.notifyProfiles();
      expect(read.single.rules.single, const NotifyRule(NotifyRuleType.mention));
    });

    test('room switches: password "" forgets, viewers as the API spells them', () async {
      final r = await backend.updateRoom(kRoom, muted: true, viewers: RoomViewers.post, password: '');
      expect(manage.roomPatches.single, {'muted': true, 'viewers': 'post', 'password': ''});
      expect(r.muted, isTrue);
      expect(r.viewers, RoomViewers.read);
      await backend.updateRoom(kRoom, autoLogin: true);
      expect(manage.roomPatches.last, {'auto_login': true});
    });

    test('search: hits, snippet ranges, paging', () async {
      final first = await backend.searchMessages('krak', conversationId: 'c:pub');
      expect(first.hits.single.messageId, 'cm:7');
      expect(first.hits.single.conversationId, 'c:pub');
      expect(first.hits.single.ranges, [(6, 12)]);
      expect(first.next, 'n1');
      final second = await backend.searchMessages('krak', before: first.next);
      expect(second.next, isNull);
      expect(second.truncated, isTrue);
      expect(manage.searches, [('krak', 'c:pub', null), ('krak', null, 'n1')]);
    });

    test('loadUntil pages back until the message is stored', () async {
      await db.upsertMessages([messageRow(v1.Message.fromJson(msgJson('cm:100', 'c:pub', 'new', ts: 900)))!]);
      writes.older['cm:100'] = {
        'messages': [msgJson('cm:90', 'c:pub', 'older', ts: 800)],
        'has_more': false,
        'has_older': true,
      };
      writes.older['cm:90'] = {
        'messages': [msgJson('cm:42', 'c:pub', 'found', ts: 700)],
        'has_more': false,
        'has_older': true,
      };
      expect(await backend.loadUntil('c:pub', 'cm:42'), isTrue);
      expect(writes.asked, ['cm:100', 'cm:90']);
      // Not in this conversation: stops when the server has nothing older.
      expect(await backend.loadUntil('c:pub', 'cm:1'), isFalse);
      // Stops at the limit.
      writes.asked.clear();
      writes.older['cm:42'] = {
        'messages': [msgJson('cm:41', 'c:pub', 'x', ts: 600)],
        'has_more': false,
        'has_older': true,
      };
      writes.older['cm:41'] = {
        'messages': [msgJson('cm:40', 'c:pub', 'y', ts: 500)],
        'has_more': false,
        'has_older': true,
      };
      expect(await backend.loadUntil('c:pub', 'cm:2', maxMessages: 1), isFalse);
      expect(writes.asked, ['cm:42']);
    });

    test('paired devices: this app is marked; pairing code and its state', () async {
      final list = await backend.pairedDevices();
      expect(list.map((d) => (d.id, d.isThis, d.owner, d.pairedVia)), [(2, true, true, 'code'), (5, false, false, 'demo')]);
      final code = await backend.issuePairingCode(owner: false, deviceName: '  ');
      expect(code.owner, isFalse);
      expect(code.deviceName, isNull);
      expect(code.code, 'ABCD-1234');
      expect(await backend.pairingCodeState(), PairingCodeState.none);
      manage.pairing = v1.PairingState.fromJson(
          {'device_id': 9, 'device_name': null, 'expires_at': 1, 'role': 'viewer', 'state': 'used'});
      expect(await backend.pairingCodeState(), PairingCodeState.used);
      await backend.revokeDevice(5);
      expect(manage.revoked, [5]);
      await backend.cancelPairingCode();
      expect(manage.pairingCancelled, isTrue);
    });
  });

  group('schema 6', () {
    test('a schema 5 file gains notify_profile and reads its conversations again once', () async {
      final dir = await Directory.systemTemp.createTemp('mc48');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/v5.sqlite');
      // A schema 6 file taken back to schema 5 (the column did not exist).
      final fresh = DataDb(NativeDatabase(file));
      await fresh.replaceConversations([conversationRow(v1.Conversation.fromJson(convJson('c:pub', 'Public')))]);
      await fresh.setState('cursor', 'r.1');
      await fresh.setState('radio', 'aa11');
      await fresh.customStatement('ALTER TABLE conversations DROP COLUMN notify_profile');
      // Nor did those of schema 7.
      for (final c in ['echo_state', 'auto_resent', 'rssi']) {
        await fresh.customStatement('ALTER TABLE messages DROP COLUMN $c');
      }
      final cols = await fresh.customSelect('PRAGMA table_info(conversations)').get();
      expect(cols.map((r) => r.data['name']), isNot(contains('notify_profile')));
      await fresh.customStatement('PRAGMA user_version = 5');
      await fresh.close();

      final db = DataDb(NativeDatabase(file));
      addTearDown(db.close);
      expect((await db.watchConversationRows().first).single.name, 'Public');
      expect(await db.getState('conversations_reload'), '1');
      final v = await db.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.single, 7); // the latest schema (7: echo_state, T25)

      // The next sync reads the conversations although no event says so.
      final sync = FakeSyncSource()..convs = [{...convJson('c:pub', 'Public'), 'notify_profile': 'p1'}];
      final engine = SyncEngine(db: db, api: sync, radio: 'aa11');
      await engine.syncOnce();
      expect((await db.watchConversationRows().first).single.notifyProfile, 'p1');
      expect(await db.getState('conversations_reload'), isNull);
      final calls = sync.conversationCalls;
      await engine.syncOnce();
      expect(sync.conversationCalls, calls, reason: 'only once');
    });
  });

  group('widgets', () {
    testWidgets('a server offers any of the profiles only when it has the feature (B16)', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      for (final (id, caps) in [('new', {Cap.notifyProfiles, Cap.anyNotifyProfile}), ('old', {Cap.notifyProfiles})]) {
        final b = _Backend(conversation: pubConv(profile: 'p1'))
          ..moreProfiles.add(const NotifyProfile(id: 'p2', name: 'Storm', rules: [NotifyRule(NotifyRuleType.text, 'storm')]));
        await tester.pumpWidget(app(
          Scaffold(key: ValueKey(id), body: ChannelNotifyTile(serverId: id, conversationId: 'c:pub')),
          overrides: [
            backendProvider.overrideWith((ref, id) async => b),
            capabilitiesProvider(id).overrideWith((ref) async => Capabilities(caps)),
          ],
        ));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ChannelNotifyTile));
        await tester.pumpAndSettle();
        expect(find.text('Storm'), findsOneWidget);
        expect(find.text(l10n.notifyModeAnyProfile), id == 'new' ? findsOneWidget : findsNothing);
        await tester.tap(find.text(id == 'new' ? l10n.notifyModeAnyProfile : 'Storm'));
        await tester.pumpAndSettle();
        expect(b.notifySet.single.$2, id == 'new' ? const ChannelNotify.anyProfile() : const ChannelNotify.profile('p2'));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('owner picks Muted for a channel; viewers only read the mode', (tester) async {
      final b = _Backend(conversation: pubConv(profile: 'p1'));
      await tester.pumpWidget(app(
        const Scaffold(body: ChannelNotifyTile(serverId: 's1', conversationId: 'c:pub')),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.text('Profile: Mentions'), findsOneWidget);
      await tester.tap(find.byType(ChannelNotifyTile));
      await tester.pumpAndSettle();
      expect(find.text('mention'), findsOneWidget, reason: 'the profile summary in the sheet');
      await tester.tap(find.text('Muted'));
      await tester.pumpAndSettle();
      expect(b.notifySet.single, ('c:pub', const ChannelNotify.muted()));

      final v = _Backend(conversation: pubConv(muted: true), myRole: DeviceRole.viewer);
      await tester.pumpWidget(app(
        const Scaffold(body: ChannelNotifyTile(serverId: 's2', conversationId: 'c:pub')),
        overrides: [backendProvider.overrideWith((ref, id) async => v)],
      ));
      await tester.pumpAndSettle();
      expect(find.text('Muted'), findsOneWidget);
      await tester.tap(find.byType(ChannelNotifyTile));
      await tester.pumpAndSettle();
      expect(find.text('Every message'), findsNothing, reason: 'no sheet for a viewer');
    });

    testWidgets('the profile editor checks before sending', (tester) async {
      final b = _Backend();
      await tester.pumpWidget(app(
        const NotifyProfileEditPage(serverId: 's1'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text(l10n.notifyProfileNameMissing), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Busy');
      await tester.tap(find.text('Add rule'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text(l10n.notifyRuleValueMissing), findsOneWidget);
    });

    testWidgets('search shows the snippet; a hit opens the chat at the message', (tester) async {
      final b = _Backend(
        conversation: pubConv(),
        messages: [for (var i = 1; i <= 3; i++) chMsg(i, 'm$i', ts: 1000 + i)],
      );
      await tester.pumpWidget(app(
        const MessageSearchPage(serverId: 's1', initialQuery: 'krak'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(b.searched.single, ('krak', null));
      expect(find.textContaining('meet in krakow', findRichText: true), findsOneWidget);
      expect(find.textContaining('Public · alice'), findsOneWidget);
      await tester.tap(find.textContaining('meet in krakow', findRichText: true));
      await tester.pumpAndSettle();
      expect(find.byType(MessagesPage), findsOneWidget);
      expect(b.located, ['cm:2']);
      expect(find.text(l10n.searchNotLoaded), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });

    test('snippet ranges count code points', () {
      const hit = SearchHit(messageId: 'cm:1', conversationId: 'c:x', ts: 1, own: false, snippet: '😀 krakow!', ranges: [(2, 8)]);
      final span = highlightedSnippet(hit, ThemeData());
      final parts = span.children!.cast<TextSpan>().map((s) => s.text).toList();
      expect(parts, ['😀 ', 'krakow', '!']);
    });

    testWidgets('room settings: auto-login needs a saved password; mute writes', (tester) async {
      final b = _Backend();
      await tester.pumpWidget(app(
        const RoomSettingsPage(serverId: 's1', publicKey: kRoom),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      final auto = tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Log in automatically'));
      expect(auto.onChanged, isNull);
      expect(find.text(l10n.roomAutoLoginNeedsPassword), findsOneWidget);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Mute'));
      await tester.pumpAndSettle();
      expect(b.roomUpdates.single['muted'], isTrue);
      expect(b.roomUpdates.single['password'], isNull);
      await tester.tap(find.text('Read and post'));
      await tester.pumpAndSettle();
      expect(b.roomUpdates.last['viewers'], RoomViewers.post);
    });

    testWidgets('devices: this app cannot be revoked here; another one after a confirmation', (tester) async {
      final b = _Backend();
      await tester.pumpWidget(app(
        const DevicesPage(serverId: 's1'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.text('This phone (this app)'), findsOneWidget);
      expect(find.byTooltip('Revoke'), findsOneWidget);
      await tester.tap(find.byTooltip('Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Revoke'));
      await tester.pumpAndSettle();
      expect(b.revoked, [5]);
    });

    testWidgets('pairing sheet: code and QR until the device used it', (tester) async {
      final b = _Backend()..states = [PairingCodeState.pending, PairingCodeState.used];
      bool? result;
      const code = PairingCode(code: 'ABCD-1234', qrPayload: 'mcwebui://pair?v=1&code=ABCD-1234', expiresAt: 2000, owner: false);
      await tester.pumpWidget(app(Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (_) => PairingCodeSheet(
              backend: b,
              code: code,
              now: () => DateTime.fromMillisecondsSinceEpoch(1000 * 1000),
            ),
          ),
          child: const Text('go'),
        ),
      )));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('ABCD-1234'), findsOneWidget);
      expect(find.text('Valid for 16:40'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(find.text('ABCD-1234'), findsNothing);
    });

    testWidgets('pairing sheet: cancel cancels the code on the server', (tester) async {
      final b = _Backend();
      bool? result;
      const code = PairingCode(code: 'ABCD-1234', qrPayload: 'x', expiresAt: 2000, owner: true);
      await tester.pumpWidget(app(Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (_) => PairingCodeSheet(backend: b, code: code, now: () => DateTime.fromMillisecondsSinceEpoch(1000 * 1000)),
          ),
          child: const Text('go'),
        ),
      )));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel the code'));
      await tester.pumpAndSettle();
      expect(b.cancelled, isTrue);
      expect(result, isFalse);
    });
    for (final size in [const Size(400, 800), const Size(1200, 2400)]) {
      testWidgets('a stored hit far up is scrolled to and marked for a moment (${size.height.toInt()} px)', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final b = _Backend(
          conversation: pubConv(),
          messages: [for (var i = 1; i <= 400; i++) chMsg(i, 'message number $i', ts: 1000 + i)],
        )..slowMessages = true;
        await tester.pumpWidget(app(
          const MessagesPage(serverId: 's1', conversationId: 'c:pub', focusMessageId: 'cm:20'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)],
        ));
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }
        await tester.pumpAndSettle();
        expect(find.text('message number 20'), findsOneWidget);
        final box = tester.getRect(find.text('message number 20'));
        expect(box.top, greaterThan(0));
        expect(box.bottom, lessThan(size.height));
        final marked = find.byWidgetPredicate((w) => w is AnimatedContainer && w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).color != Colors.transparent);
        expect(marked, findsOneWidget);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(marked, findsNothing, reason: 'the mark goes after a moment');
      });
    }

    testWidgets('a hit that cannot be loaded says why: too far back, or the error', (tester) async {
      final b = _Backend(conversation: pubConv(), messages: [chMsg(1, 'm1')])..found = false;
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's1', conversationId: 'c:pub', focusMessageId: 'cm:9'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchNotLoaded), findsOneWidget);

      final e = _Backend(conversation: pubConv(), messages: [chMsg(1, 'm1')])
        ..locateError = const ActionFailed('unreachable');
      await tester.pumpWidget(app(
        const MessagesPage(key: ValueKey(2), serverId: 's2', conversationId: 'c:pub', focusMessageId: 'cm:9'),
        overrides: [backendProvider.overrideWith((ref, id) async => e)],
      ));
      // The first snack bar goes first (the same messenger).
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(l10n.errOffline), findsOneWidget);
    });

    testWidgets('search inside a chat brings the hit back to that page (no second page)', (tester) async {
      final b = _Backend(conversation: pubConv(), messages: [for (var i = 1; i <= 3; i++) chMsg(i, 'm$i', ts: 1000 + i)]);
      await tester.pumpWidget(app(
        const MessagesPage(serverId: 's1', conversationId: 'c:pub'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.searchInChat));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'krakow');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(b.searched.last, ('krakow', 'c:pub'));
      await tester.tap(find.textContaining('meet in krakow', findRichText: true));
      await tester.pumpAndSettle();
      expect(find.byType(MessagesPage), findsOneWidget);
      expect(find.byType(MessageSearchPage), findsNothing);
      expect(b.located, ['cm:2']);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a failed results page is not asked again on every scroll', (tester) async {
      final b = _Backend(conversation: pubConv())..searchError = const ActionFailed('busy');
      await tester.pumpWidget(app(
        const MessageSearchPage(serverId: 's1', initialQuery: 'x'),
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
      ));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(find.text(l10n.searchBusy), findsOneWidget);
      final calls = b.searchCalls;
      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, 200));
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      expect(b.searchCalls, calls);
    });

    testWidgets('system back on the pairing sheet cancels the code', (tester) async {
      final b = _Backend();
      const code = PairingCode(code: 'ABCD-1234', qrPayload: 'x', expiresAt: 2000, owner: true);
      await tester.pumpWidget(app(Builder(
        builder: (context) => TextButton(
          onPressed: () => showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (_) => PairingCodeSheet(backend: b, code: code, now: () => DateTime.fromMillisecondsSinceEpoch(1000 * 1000)),
          ),
          child: const Text('go'),
        ),
      )));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('ABCD-1234'), findsNothing);
      expect(b.cancelled, isTrue);
    });

    testWidgets('a code cancelled elsewhere shows as ended', (tester) async {
      final b = _Backend()..states = [PairingCodeState.none];
      const code = PairingCode(code: 'ABCD-1234', qrPayload: 'x', expiresAt: 2000, owner: true);
      await tester.pumpWidget(app(Scaffold(
          body: PairingCodeSheet(backend: b, code: code, now: () => DateTime.fromMillisecondsSinceEpoch(1000 * 1000)))));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.text(l10n.devicePairExpired), findsOneWidget);
    });
  });
}
