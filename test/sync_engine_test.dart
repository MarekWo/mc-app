import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/sync_engine.dart';

import 'support/fake_server.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late DataDb db;
  late FakeSyncSource server;
  late SyncEngine engine;

  setUp(() {
    db = DataDb.memory();
    server = FakeSyncSource();
    engine = SyncEngine(db: db, api: server, radio: 'aa11');
  });
  tearDown(() => db.close());

  Future<List<String>> messageIds(String conv) async =>
      (await db.watchMessageRows(conv).first).map((m) => m.id).toList();

  test('first sync without a cursor resyncs: conversations, recent messages, cursor', () async {
    final m1 = msgJson('cm:1', 'c:pub', 'hello', ts: 100);
    server.messages['cm:1'] = m1;
    server.convs = [convJson('c:pub', 'Public', unread: 1, last: m1)];
    server.pages[null] = pageJson(cursor: 'r.10', resync: true, reason: 'no_cursor');

    final out = await engine.syncOnce();

    expect(out, isA<SyncDone>().having((d) => d.resynced, 'resynced', true));
    expect(await db.getState('cursor'), 'r.10');
    final convs = await db.watchConversationRows().first;
    expect(convs.single.unreadCount, 1);
    expect(convs.single.lastText, 'hello');
    expect(await messageIds('c:pub'), ['cm:1']);
    // follows /sync from the kept cursor in the same run? No: one page, more=false.
    expect(server.syncCalls, [null]);
  });

  test('events become reads of the resources; pages are followed while more', () async {
    await db.setState('cursor', 'r.10');
    server.messages['cm:2'] = msgJson('cm:2', 'c:pub', 'two', ts: 200);
    server.messages['dm:7'] = msgJson('dm:7', 'd:bb22', 'direct', ts: 210);
    server.convs = [
      convJson('c:pub', 'Public', unread: 1),
      convJson('d:bb22', 'Bob', unread: 1, kind: 'direct'),
    ];
    server.pages['r.10'] = pageJson(cursor: 'r.11', more: true, events: [
      eventJson('message.added', 'channel_message', '2', 'r.11', conversation: 'c:pub'),
    ]);
    server.pages['r.11'] = pageJson(cursor: 'r.12', events: [
      eventJson('message.added', 'direct_message', '7', 'r.12', conversation: 'd:bb22'),
      // free-form data with null values must decode (api-v1-gaps J11)
      eventJson('read_marker.moved', 'read_marker', 'k', 'r.12',
          conversation: 'c:pub', data: {'ts': null, 'other': null}),
    ]);

    final out = await engine.syncOnce();

    expect(out, isA<SyncDone>().having((d) => d.pages, 'pages', 2));
    expect(server.syncCalls, ['r.10', 'r.11']);
    expect(server.idCalls, [
      ['cm:2'],
      ['dm:7'],
    ]);
    expect(await messageIds('c:pub'), ['cm:2']);
    expect(await messageIds('d:bb22'), ['dm:7']);
    expect(await db.getState('cursor'), 'r.12');
    expect((await db.watchConversationRows().first).length, 2);
  });

  test('a failed read keeps the cursor; the next run repeats the page', () async {
    await db.setState('cursor', 'r.10');
    server.messages['cm:2'] = msgJson('cm:2', 'c:pub', 'two');
    server.convs = [convJson('c:pub', 'Public')];
    server.pages['r.10'] = pageJson(cursor: 'r.11', events: [
      eventJson('message.added', 'channel_message', '2', 'r.11'),
    ]);
    server.failNextIds = true;

    await expectLater(engine.syncOnce(), throwsStateError);
    expect(await db.getState('cursor'), 'r.10');
    expect(await messageIds('c:pub'), isEmpty);

    await engine.syncOnce();
    expect(await db.getState('cursor'), 'r.11');
    expect(await messageIds('c:pub'), ['cm:2']);
  });

  test('message.updated replaces the stored row (delivery status)', () async {
    await db.setState('cursor', 'r.1');
    server.messages['dm:3'] = msgJson('dm:3', 'd:bb', 'x', own: true,
        delivery: {'status': 'pending', 'attempt': 1, 'max_attempts': 4, 'hash_size': 1,
            'path': null, 'route': null, 'snr': null});
    server.convs = [convJson('d:bb', 'Bob', kind: 'direct')];
    server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
      eventJson('message.added', 'direct_message', '3', 'r.2'),
    ]);
    await engine.syncOnce();
    server.messages['dm:3'] = {
      ...server.messages['dm:3']!,
      'delivery': <String, dynamic>{
        ...(server.messages['dm:3']!['delivery'] as Map<String, dynamic>),
        'status': 'delivered',
      },
    };
    server.pages['r.2'] = pageJson(cursor: 'r.3', events: [
      eventJson('message.updated', 'direct_message', '3', 'r.3'),
    ]);
    await engine.syncOnce();
    final rows = await db.watchMessageRows('d:bb').first;
    expect(rows.single.deliveryStatus, 'delivered');
  });

  test('resync_required later drops local state and keeps the new cursor', () async {
    await db.setState('cursor', 'r.5');
    await db.upsertMessages([messageRow(Message.fromJson(msgJson('cm:9', 'c:old', 'stale')))!]);
    server.convs = [convJson('c:pub', 'Public')];
    server.pages['r.5'] = pageJson(cursor: 'r.900', resync: true, reason: 'expired');

    await engine.syncOnce();

    expect(await messageIds('c:old'), isEmpty);
    expect(await db.getState('cursor'), 'r.900');
    expect((await db.watchConversationRows().first).single.id, 'c:pub');
  });

  test('another radio on the server: nothing is applied, the caller switches', () async {
    await db.setState('cursor', 'r.5');
    server.pages['r.5'] = pageJson(cursor: 'x.1', radio: 'ff99', resync: true, reason: 'log_changed');

    final out = await engine.syncOnce();

    expect(out, isA<SyncRadioChanged>().having((r) => r.radio, 'radio', 'ff99'));
    expect(await db.getState('cursor'), 'r.5');
    expect(server.conversationCalls, 0);
  });

  test('channel.messages_cleared drops and re-reads that conversation', () async {
    await db.setState('cursor', 'r.1');
    await db.upsertMessages([messageRow(Message.fromJson(msgJson('cm:1', 'c:pub', 'old')))!]);
    server.convs = [convJson('c:pub', 'Public')];
    server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
      eventJson('channel.messages_cleared', 'channel', 'pub', 'r.2', data: {'slot': 0, 'count': 1}),
    ]);

    await engine.syncOnce();

    expect(await messageIds('c:pub'), isEmpty);
    expect(server.latestCalls, 1);
  });

  test('concurrent calls coalesce into one run plus one more', () async {
    await db.setState('cursor', 'r.1');
    final a = engine.syncOnce();
    final b = engine.syncOnce();
    final c = engine.syncOnce();
    await Future.wait([a, b, c]);
    expect(server.syncCalls, ['r.1', 'r.1']);
  });

  test('message ids are read in chunks of 200', () async {
    await db.setState('cursor', 'r.1');
    server.convs = [convJson('c:pub', 'Public')];
    server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
      for (var i = 0; i < 450; i++)
        eventJson('message.added', 'channel_message', '$i', 'r.2'),
    ]);
    await engine.syncOnce();
    expect(server.idCalls.map((c) => c.length), [200, 200, 50]);
  });

  test('a DM of an unknown contact (no conversation) is not stored', () {
    final m = Message.fromJson({...msgJson('dm:1', 'd:x', 't'), 'conversation': null});
    expect(messageRow(m), isNull);
  });

  test('database file name: per server and radio, no other characters', () {
    expect(DataDb.fileName('s1', null), 'data_s1_none.sqlite');
    expect(DataDb.fileName('s1', 'ABCDEF0123456789ABCDEF'), 'data_s1_abcdef0123456789.sqlite');
  });

  test('unknown enum values decode to the default case', () {
    final c = Conversation.fromJson(convJson('c:x', 'X', kind: 'something_new'));
    expect(c.kind, ConversationKindEnum.unknownDefaultOpenApi);
    expect(conversationRow(c).kind, const Value('unknown_default_open_api'));
  });
}
