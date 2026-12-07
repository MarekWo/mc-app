// Deletions on the server (channel, contact, prefix conversation, retention)
// must never stall /sync: a conversation the server no longer has answers
// 404 not_found, and that removes it here and lets the cursor advance.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart';
import 'package:mc_app/core/net/http.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/sync_engine.dart';

import 'support/fake_server.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late DataDb db;
  late FakeSyncSource server;
  late SyncEngine engine;

  // A channel id as the server makes it: k + sha256 of the key (shortened).
  const bot = 'k3f2a';
  const pk = 'bb22000000000000000000000000000000000000000000000000000000000000';

  setUp(() {
    db = DataDb.memory();
    server = FakeSyncSource();
    engine = SyncEngine(db: db, api: server, radio: 'aa11');
  });
  tearDown(() => db.close());

  Future<List<String>> messageIds(String conv) async =>
      (await db.watchMessageRows(conv).first).map((m) => m.id).toList();
  Future<List<String>> convIds() async => (await db.watchConversationRows().first).map((c) => c.id).toList();

  /// The phone as it was before the delete: #bot listed, one message of it.
  Future<void> botStored() async {
    final m = msgJson('cm:9', 'c:$bot', 'bot says hi', ts: 500);
    await db.replaceConversations([
      conversationRow(Conversation.fromJson(convJson('c:pub', 'Public'))),
      conversationRow(Conversation.fromJson(convJson('c:$bot', '#bot', last: m))),
    ]);
    await db.upsertMessages([messageRow(Message.fromJson(m))!]);
  }

  /// What the server writes when the web UI deletes a channel
  /// (delete_channel_and_messages): its messages cleared, then the channel.
  List<Map<String, dynamic>> deleteEvents(String cursor) => [
    eventJson(
      'channel.messages_cleared',
      'channel',
      bot,
      cursor,
      conversation: 'c:$bot',
      data: {'slot': 3, 'count': 1},
    ),
    eventJson('channel.removed', 'channel', bot, cursor, data: {'slot': 3}),
  ];

  group('isGone', () {
    test('only a v1 404 not_found', () {
      expect(isGone(notFound()), isTrue);
      expect(isGone(httpError(404, '<html>Not Found</html>')), isFalse);
      expect(
        isGone(
          httpError(404, {
            'error': {'code': 'radio_changed'},
          }),
        ),
        isFalse,
      );
      expect(
        isGone(
          httpError(410, {
            'error': {'code': 'not_found'},
          }),
        ),
        isFalse,
      );
      expect(isGone(StateError('x')), isFalse);
    });
  });

  group('channel deleted on the server', () {
    test('a phone stuck on the delete page gets out: row and messages gone, cursor on', () async {
      // The state 1.0.0-beta.5 left: cursor before the page, #bot still here.
      await db.setState('cursor', 'r.40');
      await botStored();
      server.gone.add('c:$bot');
      server.convs = [convJson('c:pub', 'Public')];
      server.pages['r.40'] = pageJson(cursor: 'r.42', events: deleteEvents('r.42'));

      final out = await engine.syncOnce();

      expect(out, isA<SyncDone>());
      expect(server.latestIds, ['c:$bot']);
      expect(await db.getState('cursor'), 'r.42');
      expect(await convIds(), ['c:pub']);
      expect(await messageIds('c:$bot'), isEmpty);

      // The next run goes on from there.
      await engine.syncOnce();
      expect(server.syncCalls.last, 'r.42');
    });

    test('a bare 404 (no v1 body) still fails the sync and keeps everything', () async {
      await db.setState('cursor', 'r.40');
      await botStored();
      server.bare404.add('c:$bot');
      server.convs = [convJson('c:pub', 'Public')];
      server.pages['r.40'] = pageJson(cursor: 'r.42', events: deleteEvents('r.42'));

      await expectLater(engine.syncOnce(), throwsA(isA<Exception>()));

      expect(await db.getState('cursor'), 'r.40');
      expect(await convIds(), containsAll(['c:pub', 'c:$bot']));
      expect(await messageIds('c:$bot'), ['cm:9']);
    });

    test('removed and re-added with the same key in one page: the read is empty', () async {
      await db.setState('cursor', 'r.40');
      await botStored();
      server.convs = [convJson('c:pub', 'Public'), convJson('c:$bot', '#bot')];
      server.pages['r.40'] = pageJson(
        cursor: 'r.43',
        events: [
          ...deleteEvents('r.42'),
          eventJson('channel.added', 'channel', bot, 'r.43', conversation: 'c:$bot', data: {'slot': 3}),
        ],
      );

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.43');
      expect(await convIds(), containsAll(['c:pub', 'c:$bot']));
      // The old history was deleted on the server: none of it comes back.
      expect(await messageIds('c:$bot'), isEmpty);
    });

    test('removed, then re-added with the same key one page later', () async {
      await db.setState('cursor', 'r.40');
      await botStored();
      server.gone.add('c:$bot');
      server.convs = [convJson('c:pub', 'Public')];
      server.pages['r.40'] = pageJson(cursor: 'r.42', events: deleteEvents('r.42'));
      await engine.syncOnce();
      expect(await convIds(), ['c:pub']);

      server.gone.clear();
      final fresh = msgJson('cm:20', 'c:$bot', 'new life', ts: 900);
      server.messages['cm:20'] = fresh;
      server.convs = [convJson('c:pub', 'Public'), convJson('c:$bot', '#bot', last: fresh)];
      server.pages['r.42'] = pageJson(
        cursor: 'r.44',
        events: [
          eventJson('channel.added', 'channel', bot, 'r.43', conversation: 'c:$bot', data: {'slot': 3}),
          eventJson('message.added', 'channel_message', 'cm:20', 'r.44', conversation: 'c:$bot'),
        ],
      );
      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.44');
      expect(await convIds(), containsAll(['c:pub', 'c:$bot']));
      expect(await messageIds('c:$bot'), ['cm:20']);
    });

    test('the id moves from the name to the key (replaced_by): messages follow', () async {
      await db.setState('cursor', 'r.1');
      final old = msgJson('cm:5', 'c:nbot', 'before', ts: 100);
      await db.replaceConversations([conversationRow(Conversation.fromJson(convJson('c:nbot', '#bot')))]);
      await db.upsertMessages([
        messageRow(Message.fromJson(old))!,
        messageRow(Message.fromJson(msgJson('cm:2', 'c:nbot', 'stale', ts: 10)))!,
      ]);
      server.gone.add('c:nbot');
      server.messages['cm:5'] = {...old, 'conversation': 'c:$bot'};
      server.convs = [convJson('c:$bot', '#bot')];
      server.pages['r.1'] = pageJson(
        cursor: 'r.3',
        events: [
          eventJson('channel.removed', 'channel', 'nbot', 'r.2', data: {'slot': 3, 'replaced_by': bot}),
          eventJson('channel.added', 'channel', bot, 'r.3', conversation: 'c:$bot', data: {'slot': 3}),
        ],
      );

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.3');
      expect(await convIds(), ['c:$bot']);
      expect(await messageIds('c:nbot'), isEmpty);
      expect(await messageIds('c:$bot'), ['cm:5']);
      expect(server.latestIds, containsAll(['c:nbot', 'c:$bot']));
    });

    test('a resync skips a conversation removed after the list was read', () async {
      final m = msgJson('cm:9', 'c:$bot', 'x', ts: 500);
      server.messages['cm:9'] = m;
      server.convs = [convJson('c:pub', 'Public'), convJson('c:$bot', '#bot', last: m)];
      server.gone.add('c:$bot');
      server.pages[null] = pageJson(cursor: 'r.50', resync: true, reason: 'no_cursor');

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.50');
      expect(await convIds(), ['c:pub']);
      expect(await messageIds('c:$bot'), isEmpty);
    });
  });

  group('other deletions', () {
    test('an unblock re-reads every channel; one deleted meanwhile is dropped', () async {
      await db.setState('cursor', 'r.1');
      await db.setState(
        'blocklist',
        blocklistSnapshot(
          Blocklist.fromJson({
            'names': [
              {'name': 'Spammer', 'since': 1},
            ],
            'contacts': <Object>[],
          }),
        ),
      );
      await botStored();
      server.gone.add('c:$bot');
      server.convs = [convJson('c:pub', 'Public')];
      server.messages['cm:1'] = msgJson('cm:1', 'c:pub', 'hi', sender: 'Spammer');
      server.pages['r.1'] = pageJson(
        cursor: 'r.2',
        events: [eventJson('blocklist.changed', 'blocklist', 'names', 'r.2')],
      );

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.2');
      expect(await convIds(), ['c:pub']);
      expect(await messageIds('c:pub'), ['cm:1']);
      expect(await messageIds('c:$bot'), isEmpty);
    });

    test('contact deleted: its DMs move to the prefix conversation, the old one 404s', () async {
      await db.setState('cursor', 'r.1');
      final dm = msgJson('dm:7', 'd:$pk', 'hello', ts: 300);
      await db.replaceConversations([conversationRow(Conversation.fromJson(convJson('d:$pk', 'Bob', kind: 'direct')))]);
      await db.upsertMessages([
        messageRow(Message.fromJson(dm))!,
        // Not in the newest page of the prefix conversation: only dropping
        // the gone side removes it.
        messageRow(Message.fromJson(msgJson('dm:3', 'd:$pk', 'stale', ts: 10)))!,
      ]);
      final prefix = 'd:${pk.substring(0, 12)}';
      server.gone.add('d:$pk');
      server.messages['dm:7'] = {...dm, 'conversation': prefix};
      server.convs = [convJson(prefix, pk.substring(0, 12), kind: 'direct')];
      server.pages['r.1'] = pageJson(
        cursor: 'r.3',
        events: [
          eventJson('contact.deleted', 'contact', pk, 'r.2'),
          eventJson(
            'conversation.relinked',
            'contact',
            pk,
            'r.3',
            conversation: prefix,
            data: {
              'count': 1,
              'moved': [
                {'from': 'd:$pk', 'to': prefix},
              ],
            },
          ),
        ],
      );

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.3');
      expect(await convIds(), [prefix]);
      expect(await messageIds('d:$pk'), isEmpty);
      expect(await messageIds(prefix), ['dm:7']);
    });

    test('relinked into the contact: the emptied prefix conversation 404s and is dropped', () async {
      await db.setState('cursor', 'r.1');
      final prefix = 'd:${pk.substring(0, 12)}';
      final dm = msgJson('dm:8', prefix, 'who am i', ts: 300);
      await db.replaceConversations([
        conversationRow(Conversation.fromJson(convJson(prefix, pk.substring(0, 12), kind: 'direct'))),
      ]);
      await db.upsertMessages([
        messageRow(Message.fromJson(dm))!,
        messageRow(Message.fromJson(msgJson('dm:4', prefix, 'stale', ts: 10)))!,
      ]);
      server.gone.add(prefix);
      server.messages['dm:8'] = {...dm, 'conversation': 'd:$pk'};
      server.convs = [convJson('d:$pk', 'Bob', kind: 'direct')];
      server.pages['r.1'] = pageJson(
        cursor: 'r.2',
        events: [
          // Several contacts at once: no single conversation, only data.moved.
          eventJson(
            'conversation.relinked',
            'contact',
            '*',
            'r.2',
            data: {
              'count': 1,
              'moved': [
                {'from': prefix, 'to': 'd:$pk'},
              ],
            },
          ),
        ],
      );

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.2');
      expect(await convIds(), ['d:$pk']);
      expect(await messageIds(prefix), isEmpty);
      expect(await messageIds('d:$pk'), ['dm:8']);
    });

    test('messages.pruned drops the copies older than the cutoffs', () async {
      await db.setState('cursor', 'r.1');
      await db.upsertMessages([
        messageRow(Message.fromJson(msgJson('cm:1', 'c:pub', 'old', ts: 100)))!,
        messageRow(Message.fromJson(msgJson('cm:2', 'c:pub', 'new', ts: 300)))!,
        messageRow(Message.fromJson(msgJson('dm:1', 'd:$pk', 'old dm', ts: 100)))!,
        messageRow(Message.fromJson(msgJson('dm:2', 'd:$pk', 'kept dm', ts: 150)))!,
      ]);
      server.convs = [convJson('c:pub', 'Public'), convJson('d:$pk', 'Bob', kind: 'direct')];
      server.pages['r.1'] = pageJson(
        cursor: 'r.2',
        events: [
          eventJson(
            'messages.pruned',
            'retention',
            'messages',
            'r.2',
            data: {'channel_messages': 1, 'direct_messages': 1, 'channel_before': 200, 'dm_before': 120},
          ),
        ],
      );

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.2');
      expect(await messageIds('c:pub'), ['cm:2']);
      expect(await messageIds('d:$pk'), ['dm:2']);
    });

    test('messages.pruned without DMs keeps every DM', () async {
      await db.setState('cursor', 'r.1');
      await db.upsertMessages([messageRow(Message.fromJson(msgJson('dm:1', 'd:$pk', 'old dm', ts: 100)))!]);
      server.convs = [convJson('d:$pk', 'Bob', kind: 'direct')];
      server.pages['r.1'] = pageJson(
        cursor: 'r.2',
        events: [
          eventJson(
            'messages.pruned',
            'retention',
            'messages',
            'r.2',
            data: {'channel_messages': 3, 'channel_before': 200},
          ),
        ],
      );

      await engine.syncOnce();

      expect(await messageIds('d:$pk'), ['dm:1']);
    });

    // Needs no read of its own (no 404 involved); pinned so it stays so.
    test('room removed: the conversation list re-read drops the row', () async {
      await db.setState('cursor', 'r.1');
      await db.replaceConversations([conversationRow(Conversation.fromJson(convJson('d:$pk', 'Room', kind: 'room')))]);
      server.convs = [];
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [eventJson('room.changed', 'room', pk, 'r.2')]);

      await engine.syncOnce();

      expect(await db.getState('cursor'), 'r.2');
      expect(await convIds(), isEmpty);
    });
  });
}
