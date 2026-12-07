import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/sync_engine.dart';

import 'support/fake_server.dart';

const pk = 'aa000000000000000000000000000000000000000000000000000000000000a1';

Map<String, dynamic> richMsg(String id, String conv, String text,
        {String? sender = 'alice', int ts = 1000, int echoes = 0, bool own = false}) =>
    {
      ...msgJson(id, conv, text, ts: ts, sender: sender, own: own),
      'snr': 6.25,
      'hash_size': 2,
      'hops': 3,
      'region': 'pl-maz',
      'packet_hash': 'DEADBEEF',
      'echoes': echoes,
    };

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('data DB schema 3 -> 4 keeps messages, adds the fields, asks for a backfill', () async {
    final db = DataDb(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE "conversations" ("id" TEXT NOT NULL, "kind" TEXT NOT NULL, '
          '"name" TEXT NOT NULL, "unread_count" INTEGER NOT NULL DEFAULT 0, '
          '"attention_count" INTEGER NOT NULL DEFAULT 0, "muted" INTEGER NOT NULL DEFAULT 0, '
          '"favorite" INTEGER NOT NULL DEFAULT 0, "last_message_id" TEXT NULL, '
          '"last_text" TEXT NULL, "last_sender" TEXT NULL, "last_ts" INTEGER NULL, '
          'PRIMARY KEY ("id"))');
      raw.execute('CREATE TABLE "messages" ("id" TEXT NOT NULL, "conversation_id" TEXT NOT NULL, '
          '"seq" INTEGER NOT NULL, "body" TEXT NOT NULL, "ts" INTEGER NOT NULL, '
          '"own" INTEGER NOT NULL DEFAULT 0, "sender" TEXT NULL, "delivery_status" TEXT NULL, '
          '"hops" INTEGER NULL, "can_resend" INTEGER NOT NULL DEFAULT 0, "echoes" INTEGER NULL, '
          'PRIMARY KEY ("id"))');
      raw.execute('CREATE TABLE "sync_state" ("key" TEXT NOT NULL, "value" TEXT NULL, PRIMARY KEY ("key"))');
      raw.execute('CREATE TABLE "outbox" ("client_id" TEXT NOT NULL, "conversation_id" TEXT NOT NULL, '
          '"body" TEXT NOT NULL, "created_at" INTEGER NOT NULL, "state" TEXT NOT NULL, '
          '"error" TEXT NULL, PRIMARY KEY ("client_id"))');
      raw.execute('CREATE TABLE "contacts" ("public_key" TEXT NOT NULL, "name" TEXT NOT NULL, '
          '"type" INTEGER NOT NULL, "flags" INTEGER NOT NULL DEFAULT 0, "last_seen" INTEGER NULL, '
          '"last_advert" INTEGER NULL, "first_seen" INTEGER NULL, "lat" REAL NULL, "lon" REAL NULL, '
          '"path" TEXT NULL, "out_path_len" INTEGER NULL, "hash_size" INTEGER NULL, '
          '"on_device" INTEGER NOT NULL DEFAULT 0, "pending" INTEGER NOT NULL DEFAULT 0, '
          '"blocked" INTEGER NOT NULL DEFAULT 0, "ignored" INTEGER NOT NULL DEFAULT 0, '
          '"protected" INTEGER NOT NULL DEFAULT 0, "no_auto_flood" INTEGER NOT NULL DEFAULT 0, '
          '"source" TEXT NULL, "conversation" TEXT NULL, PRIMARY KEY ("public_key"))');
      raw.execute('CREATE INDEX messages_by_conversation ON messages (conversation_id, ts, seq)');
      raw.execute("INSERT INTO conversations (id, kind, name) VALUES ('c:pub', 'channel', 'Public')");
      raw.execute("INSERT INTO messages (id, conversation_id, seq, body, ts, sender) "
          "VALUES ('cm:1', 'c:pub', 1, 'old', 100, 'alice')");
      raw.execute('PRAGMA user_version = 3');
    }));
    final row = (await db.watchMessageRows('c:pub').first).single;
    expect(row.body, 'old');
    expect(row.snr, isNull);
    expect((await db.watchConversationRows().first).single.readTs, 0);
    expect(await db.getState('meta_backfill'), '1');

    // The backfill reads the stored messages again, once.
    final server = FakeSyncSource()..messages['cm:1'] = richMsg('cm:1', 'c:pub', 'old');
    final engine = SyncEngine(db: db, api: server, radio: 'aa11');
    await engine.backfillMessageMeta();
    final after = (await db.watchMessageRows('c:pub').first).single;
    expect(after.snr, 6.25);
    expect(after.hashSize, 2);
    expect(after.region, 'pl-maz');
    expect(after.packetHash, 'DEADBEEF');
    expect(await db.getState('meta_backfill'), isNull);
    await engine.backfillMessageMeta();
    expect(server.idCalls.length, 1);
    await db.close();
  });

  group('sync', () {
    late DataDb db;
    late FakeSyncSource server;
    late SyncEngine engine;

    setUp(() async {
      db = DataDb.memory();
      server = FakeSyncSource();
      engine = SyncEngine(db: db, api: server, radio: 'aa11');
      await db.setState('cursor', 'r.1');
      await db.setState('radio', 'aa11');
    });
    tearDown(() => db.close());

    test('message.echoes_changed re-reads the message (the echo count moves on)', () async {
      server.messages['cm:5'] = richMsg('cm:5', 'c:pub', 'mine', own: true, echoes: 1);
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
        eventJson('message.added', 'channel_message', 'cm:5', 'r.2', conversation: 'c:pub'),
      ]);
      await engine.syncOnce();
      expect((await db.watchMessageRows('c:pub').first).single.echoes, 1);
      server.messages['cm:5'] = richMsg('cm:5', 'c:pub', 'mine', own: true, echoes: 4);
      server.pages['r.2'] = pageJson(cursor: 'r.3', events: [
        eventJson('message.echoes_changed', 'channel_message', '5', 'r.3', conversation: 'c:pub'),
      ]);
      await engine.syncOnce();
      expect((await db.watchMessageRows('c:pub').first).single.echoes, 4);
    });

    test('blocklist.changed drops the stored messages of blocked senders', () async {
      server.messages['cm:1'] = richMsg('cm:1', 'c:pub', 'spam', sender: 'Spammer');
      server.messages['cm:2'] = richMsg('cm:2', 'c:pub', 'ok', sender: 'Ala');
      server.messages['cm:3'] = richMsg('cm:3', 'c:pub', 'mine', sender: 'Spammer', own: true);
      server.messages['dm:4'] = msgJson('dm:4', 'd:$pk', 'dm');
      server.messages['cm:6'] = richMsg('cm:6', 'c:pub', 'other alias', sender: 'Bad Node');
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
        for (final id in ['cm:1', 'cm:2', 'cm:3', 'dm:4', 'cm:6'])
          eventJson('message.added', id.startsWith('cm') ? 'channel_message' : 'direct_message', id, 'r.2'),
      ]);
      await engine.syncOnce();
      expect(server.blocklistCalls, 0);
      server.blocked = {
        'names': [
          {'name': 'Spammer', 'since': 1},
        ],
        'contacts': [
          {'name': 'Bad Node', 'public_key': pk.toUpperCase()},
        ],
      };
      server.pages['r.2'] = pageJson(cursor: 'r.3', events: [
        eventJson('blocklist.changed', 'blocklist', 'names', 'r.3'),
      ]);
      await engine.syncOnce();
      expect(server.blocklistCalls, 1);
      expect((await db.watchMessageRows('c:pub').first).map((r) => r.body), ['ok', 'mine']);
      expect(await db.watchMessageRows('d:$pk').first, isEmpty);
      expect(await db.getState('cursor'), 'r.3');
    });

    test('a contact change reads the blocklist too (a blocked contact has no event of its own)', () async {
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
        eventJson('contact.changed', 'contact', pk, 'r.2'),
      ]);
      await engine.syncOnce();
      expect(server.blocklistCalls, 1);
    });

    test('read_ts of a conversation is stored', () async {
      server.convs = [
        {...convJson('c:pub', 'Public'), 'read_ts': 1234},
      ];
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
        eventJson('read_marker.moved', 'conversation', 'c:pub', 'r.2'),
      ]);
      await engine.syncOnce();
      expect((await db.watchConversationRows().first).single.readTs, 1234);
    });
  });

  group('review fixes', () {
    late DataDb db;
    late FakeSyncSource server;
    late SyncEngine engine;

    setUp(() async {
      db = DataDb.memory();
      server = FakeSyncSource();
      engine = SyncEngine(db: db, api: server, radio: 'aa11');
      await db.setState('cursor', 'r.1');
      await db.setState('radio', 'aa11');
    });
    tearDown(() => db.close());

    test('a block re-reads the conversations; an unblock brings the messages back', () async {
      server.convs = [convJson('c:pub', 'Public'), convJson('d:$pk', 'Bad', kind: 'direct')];
      server.messages['cm:1'] = richMsg('cm:1', 'c:pub', 'hi', sender: 'Spammer');
      server.messages['dm:2'] = msgJson('dm:2', 'd:$pk', 'dm');
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [
        eventJson('message.added', 'channel_message', 'cm:1', 'r.2'),
        eventJson('message.added', 'direct_message', 'dm:2', 'r.2'),
      ]);
      await engine.syncOnce();
      final before = server.conversationCalls;
      server.blocked = {
        'names': [
          {'name': 'Spammer', 'since': 1},
        ],
        'contacts': [
          {'name': 'Bad', 'public_key': pk},
        ],
      };
      server.convs = [convJson('c:pub', 'Public')];
      server.pages['r.2'] = pageJson(cursor: 'r.3', events: [eventJson('blocklist.changed', 'blocklist', 'names', 'r.3')]);
      await engine.syncOnce();
      expect(server.conversationCalls, before + 1);
      expect((await db.watchConversationRows().first).map((c) => c.id), ['c:pub']);
      expect(await db.watchMessageRows('c:pub').first, isEmpty);

      // The same blocklist again: nothing to do.
      server.pages['r.3'] = pageJson(cursor: 'r.4', events: [eventJson('blocklist.changed', 'blocklist', 'names', 'r.4')]);
      final latest = server.latestCalls;
      await engine.syncOnce();
      expect(server.conversationCalls, before + 1);
      expect(server.latestCalls, latest);

      // Unblocked: the channel and the DM are read again.
      server.blocked = {'names': <Object>[], 'contacts': <Object>[]};
      server.convs = [convJson('c:pub', 'Public'), convJson('d:$pk', 'Bad', kind: 'direct')];
      server.pages['r.4'] = pageJson(cursor: 'r.5', events: [eventJson('blocklist.changed', 'blocklist', 'names', 'r.5')]);
      await engine.syncOnce();
      expect((await db.watchMessageRows('c:pub').first).single.body, 'hi');
      expect((await db.watchMessageRows('d:$pk').first).single.body, 'dm');
    });

    test('with contacts loaded, only a changed blocked flag reads the blocklist', () async {
      server.contactsByKey[pk] = contactJson(pk, name: 'Node');
      await db.replaceContacts([contactRow(v1.Contact.fromJson(contactJson(pk, name: 'Node')))]);
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [eventJson('contact.changed', 'contact', pk, 'r.2')]);
      await engine.syncOnce();
      expect(server.blocklistCalls, 0);
      server.contactsByKey[pk] = {...contactJson(pk, name: 'Node'), 'blocked': true};
      server.pages['r.2'] = pageJson(cursor: 'r.3', events: [eventJson('contact.changed', 'contact', pk, 'r.3')]);
      await engine.syncOnce();
      expect(server.blocklistCalls, 1);
    });

    test('the backfill resumes where it stopped and stops on another radio', () async {
      await db.upsertMessages([
        for (var i = 1; i <= 450; i++)
          messageRow(v1.Message.fromJson(msgJson('cm:$i', 'c:pub', 'm$i', ts: i)))!,
      ]);
      for (var i = 1; i <= 450; i++) {
        server.messages['cm:$i'] = richMsg('cm:$i', 'c:pub', 'm$i', ts: i);
      }
      await db.setState('meta_backfill', '1');
      server.failNextIds = true;
      await expectLater(engine.backfillMessageMeta(), throwsA(isA<StateError>()));
      expect(await db.getState('meta_backfill'), '0');
      server.idCalls.clear();
      // Another radio now: nothing is written.
      server.pages['r.1'] = pageJson(cursor: 'r.1', radio: 'bb22');
      await engine.backfillMessageMeta();
      expect(server.idCalls, isEmpty);
      server.pages.remove('r.1');
      await engine.backfillMessageMeta();
      expect(server.idCalls.map((c) => c.length), [200, 200, 50]);
      expect(await db.getState('meta_backfill'), isNull);
      expect((await db.watchMessageRows('c:pub').first).every((r) => r.snr == 6.25), isTrue);
    });
  });
}

