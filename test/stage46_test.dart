// Stage 4.6: drafts, composer share menu, cancel DM retries, the "both
// sides" hint, the blocked list, cached contact telemetry; schema 5.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/chat_format.dart';
import 'package:mc_app/features/conversations/messages_page.dart' show needsMutualHint;
import 'package:mc_app/features/conversations/share_composer.dart';
import 'package:mc_app/features/radio/op_runner.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/features/sync/sync_engine.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart' hide Table;

import 'outbox_test.dart' show FakeWrites;
import 'stage45_test.dart' show FakeManage, opJson;
import 'support/fake_server.dart';

const kKey = 'ae000000000000000000000000000000000000000000000000000000000000a4';

class _Manage extends FakeManage {
  final unblockedNames = <String>[];
  final updates = <(String, v1.ContactUpdate)>[];
  String shareUri = 'meshcore://channel/add?name=Test&secret=0123456789abcdef0123456789abcdef';
  bool keyUnknown = false;

  @override
  Future<v1.Blocklist> unblockName(String name, String? radio) async {
    unblockedNames.add(name);
    return v1.Blocklist.fromJson({'names': <Object>[], 'contacts': <Object>[]});
  }

  @override
  Future<v1.ChannelShare> shareChannel(String channelId) async {
    if (keyUnknown) throw httpError(409, {'error': {'code': 'key_unknown', 'message': 'no key'}});
    return v1.ChannelShare.fromJson({'key': '0123456789abcdef0123456789abcdef', 'name': 'Test', 'region': null, 'uri': shareUri});
  }

  @override
  Future<v1.Contact> updateContact(String key, v1.ContactUpdate body, String? radio) async {
    updates.add((key, body));
    return v1.Contact.fromJson(contactJson(key, name: 'Bad'));
  }
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('schema 5', () {
    test('a schema 4 file keeps its rows and gains drafts and telemetry', () async {
      final dir = await Directory.systemTemp.createTemp('mc46');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/v4.sqlite');
      // Build the file as beta.10 left it.
      final ddl = File('test/fixtures/data_db_v4.sql').readAsStringSync();
      final raw = NativeDatabase(file, setup: (db) {
        for (final stmt in ddl.split(';\n')) {
          final s = stmt.split('\n').where((l) => !l.startsWith('--')).join('\n').trim();
          if (s.isNotEmpty) db.execute(s);
        }
        db.execute("INSERT INTO conversations (id, kind, name) VALUES ('c:pub', 'channel', 'Public')");
        db.execute("INSERT INTO messages (id, conversation_id, seq, body, ts) VALUES ('cm:1', 'c:pub', 1, 'hi', 5)");
        db.execute("INSERT INTO outbox (client_id, conversation_id, body, created_at, state) VALUES ('x', 'c:pub', 'later', 1, 'sending')");
        db.execute("INSERT INTO sync_state (key, value) VALUES ('cursor', 'r.9')");
        db.execute('PRAGMA user_version = 4');
      });
      final old = _Raw(raw);
      await old.customSelect('SELECT 1').get();
      await old.close();

      final db = DataDb(NativeDatabase(file));
      addTearDown(db.close);
      expect((await db.watchMessageRows('c:pub').first).single.body, 'hi');
      expect((await db.outboxRows()).single.body, 'later');
      expect(await db.getState('cursor'), 'r.9');
      await db.setDraft('c:pub', 'not sent yet');
      expect(await db.draft('c:pub'), 'not sent yet');
      await db.putTelemetry(kKey.toUpperCase(), '[]', 7);
      expect((await db.telemetry(kKey))!.receivedAt, 7);
      final v = await db.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.single, 7); // upgraded all the way (schema 7: T25)
      final cols = [for (final r in await db.customSelect('PRAGMA table_info(messages)').get()) r.data['name']];
      expect(cols, containsAll(['echo_state', 'auto_resent', 'rssi']));
    });

    test('a new database has every table', () async {
      final db = DataDb.memory();
      addTearDown(db.close);
      final names = [
        for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get())
          r.read<String>('name'),
      ];
      expect(names, containsAll(['drafts', 'contact_telemetry', 'messages', 'outbox']));
    });
  });

  group('drafts', () {
    test('blank text removes a draft; a resync keeps drafts and telemetry', () async {
      final db = DataDb.memory();
      addTearDown(db.close);
      await db.setDraft('d:$kKey', 'hello');
      await db.putTelemetry(kKey, '[{"channel":1,"type":"voltage","value":4.1}]', 1);
      expect(await db.watchDrafts().first, {'d:$kKey': 'hello'});
      await db.clearData();
      expect(await db.draft('d:$kKey'), 'hello');
      expect(await db.telemetry(kKey), isNotNull);
      await db.setDraft('d:$kKey', '  \n ');
      expect(await db.draft('d:$kKey'), isNull);
      expect(await db.watchDrafts().first, isEmpty);
    });
  });

  group('share tokens', () {
    test('a contact token parses back to the same contact', () {
      final t = contactToken(kKey.toUpperCase(), NodeType.repeater, ' Rep>A\n ')!;
      expect(t, '<$kKey:2:RepA>');
      final parsed = parseShares('see $t').single.$2 as ContactShare;
      expect(parsed.publicKey, kKey);
      expect(parsed.type, NodeType.repeater);
      expect(parsed.name, 'RepA');
      expect(contactToken('abc', NodeType.chat, 'x'), isNull);
      expect(contactToken(kKey, NodeType.chat, ' > '), isNull);
      expect(contactToken(kKey, NodeType.unknown, 'x'), '<$kKey:1:x>');
    });

    test('a location token has six decimals and parses back', () {
      final t = locationToken(50.0614, 19.9366)!;
      expect(t, '50.061400,19.936600');
      final p = parseShares(t).single.$2 as LocationShare;
      expect(p.lat, 50.0614);
      expect(p.lon, 19.9366);
      expect(locationToken(91, 0), isNull);
    });

    test('the server\'s channel link is a card', () {
      const uri = 'meshcore://channel/add?name=Test&secret=0123456789abcdef0123456789abcdef&region_scope=%23pl';
      final c = parseShares(uri).single.$2 as ChannelShare;
      expect(c.name, 'Test');
      expect(c.regionScope, '#pl');
    });

    test('a token is padded so it never joins a word', () {
      expect(insertToken('', 0, 0, 'T'), ('T', 1));
      expect(insertToken('ab', 1, 1, 'T'), ('a T b', 3));
      expect(insertToken('a b', 2, 2, 'T'), ('a T b', 3));
      expect(insertToken('hello', 0, 5, 'T'), ('T', 1));
      expect(insertToken('x', -1, -1, 'T'), ('x T', 3));
    });
  });

  test('the "both sides" hint shows until something came back', () {
    ChatMessage m(String id, {bool own = true, String? status}) =>
        ChatMessage(id: id, conversationId: 'd:$kKey', text: 't', ts: 1, own: own, deliveryStatus: status);
    expect(needsMutualHint(null), isFalse);
    expect(needsMutualHint([]), isTrue);
    expect(needsMutualHint([m('dm:1', status: 'failed'), m('dm:2', status: 'pending')]), isTrue);
    expect(needsMutualHint([m('dm:1', status: 'delivered')]), isFalse);
    expect(needsMutualHint([m('dm:1', own: false)]), isFalse);
  });

  group('backend', () {
    late _Manage manage;
    late FakeSyncSource sync;
    late RemoteBackend backend;
    late DataDb db;

    setUp(() async {
      db = DataDb.memory();
      manage = _Manage();
      // No sync runs in these tests (the writes' refresh fails at once), so
      // what a write leaves in the database stays to be looked at.
      sync = _Offline();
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

    test('every block or unblock written here flags the blocklist for the sync', () async {
      await backend.blockSender(publicKey: kKey, name: 'Bad');
      final first = await db.getState('blocklist_check');
      expect(first, isNotNull);
      await db.setState('blocklist_check', null);
      await backend.setContactState(kKey, blocked: false);
      expect(await db.getState('blocklist_check'), isNotNull);
      await db.setState('blocklist_check', null);
      await backend.unblockName('Spammer');
      expect(await db.getState('blocklist_check'), isNotNull);
    });

    test('drafts are kept per conversation', () async {
      await backend.saveDraft('c:pub', 'one');
      await backend.saveDraft('d:$kKey', 'two');
      expect(await backend.draft('c:pub'), 'one');
      expect(await backend.watchDrafts().first, {'c:pub': 'one', 'd:$kKey': 'two'});
      await backend.saveDraft('c:pub', '');
      expect(await backend.draft('c:pub'), isNull);
    });

    test('cancel retry: stopped, or nothing running any more', () async {
      manage.script['dm.cancel_retry'] = [
        (id) => opJson(id, 'dm.cancel_retry', 'succeeded', result: {'dm_id': 42, 'cancelled': true}),
      ];
      expect(await backend.cancelDmRetry('dm:42'), isTrue);
      expect(manage.started.last.$1, 'dm.cancel_retry');
      expect(manage.started.last.$2, {'dm_id': 42});
      manage.script['dm.cancel_retry'] = [
        (id) => opJson(id, 'dm.cancel_retry', 'failed', errorType: 'LookupError'),
      ];
      expect(await backend.cancelDmRetry('dm:43'), isFalse);
      await expectLater(backend.cancelDmRetry('cm:1'), throwsA(isA<ActionFailed>()));
    });

    test('blocked list, unblock by name and by contact', () async {
      sync.blocked = {
        'names': [
          {'name': 'Spammer', 'since': 100},
        ],
        'contacts': [
          {'name': 'Bad', 'public_key': kKey.toUpperCase()},
        ],
      };
      final b = await backend.blocklist();
      expect(b.names.single.name, 'Spammer');
      expect(b.names.single.since, 100);
      expect(b.contacts.single.publicKey, kKey);
      await backend.unblockName('Spammer');
      expect(manage.unblockedNames, ['Spammer']);
      await backend.setContactState(kKey, blocked: false);
      expect(manage.updates.single.$2.blocked, isFalse);
    });

    test('channel link from the server; key_unknown is its own code', () async {
      expect(await backend.channelShareUri('c:k1'), manage.shareUri);
      manage.keyUnknown = true;
      await expectLater(
          backend.channelShareUri('c:k1'), throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'key_unknown')));
      await expectLater(backend.channelShareUri('d:$kKey'), throwsA(isA<ActionFailed>()));
    });

    test('a telemetry answer is kept with its time', () async {
      expect(await backend.cachedTelemetry(kKey), isNull);
      manage.script['contact.telemetry'] = [
        (id) => opJson(id, 'contact.telemetry', 'succeeded', result: {
              'lpp': [
                {'channel': 1, 'type': 'voltage', 'value': 4.12},
                {'channel': 2, 'type': 'gps', 'value': {'latitude': 50.1, 'longitude': 19.9, 'altitude': 200}},
              ],
            }),
      ];
      final before = DateTime.now();
      final op = await backend.contactTelemetry(kKey);
      final values = await op.result;
      expect(values, hasLength(2));
      final c = (await backend.cachedTelemetry(kKey.toUpperCase()))!;
      expect(c.values.first.value, 4.12);
      expect((c.values.last.value as Map)['latitude'], 50.1);
      expect(c.receivedAt.isBefore(before.subtract(const Duration(seconds: 1))), isFalse);
    });

    test('a failed telemetry request keeps the old answer', () async {
      manage.script['contact.telemetry'] = [
        (id) => opJson(id, 'contact.telemetry', 'succeeded', result: {
              'lpp': [
                {'channel': 1, 'type': 'voltage', 'value': 3.9},
              ],
            }),
      ];
      await (await backend.contactTelemetry(kKey)).result;
      manage.script['contact.telemetry'] = [(id) => opJson(id, 'contact.telemetry', 'failed', errorType: 'RadioTimeout')];
      await expectLater((await backend.contactTelemetry(kKey)).result, throwsA(isA<ActionFailed>()));
      expect((await backend.cachedTelemetry(kKey))!.values.single.value, 3.9);
    });
  });

  group('sync after an unblock written here', () {
    test('the flag makes the sync read the blocklist and bring the DM back', () async {
      final db = DataDb.memory();
      addTearDown(db.close);
      final server = FakeSyncSource();
      final engine = SyncEngine(db: db, api: server, radio: 'aa11');
      await db.setState('cursor', 'r.1');
      await db.setState('radio', 'aa11');
      // Contacts loaded; the row already says "not blocked" (stored by the
      // write), the snapshot still has the contact blocked.
      server.contactsByKey[kKey] = contactJson(kKey, name: 'Bad');
      await db.replaceContacts([contactRow(v1.Contact.fromJson(contactJson(kKey, name: 'Bad')))]);
      await db.setState('blocklist', blocklistSnapshot(v1.Blocklist.fromJson({
        'names': <Object>[],
        'contacts': [
          {'name': 'Bad', 'public_key': kKey},
        ],
      })));
      server.convs = [convJson('d:$kKey', 'Bad', kind: 'direct')];
      server.messages['dm:2'] = msgJson('dm:2', 'd:$kKey', 'back');
      server.pages['r.1'] = pageJson(cursor: 'r.2', events: [eventJson('contact.changed', 'contact', kKey, 'r.2')]);

      // Without the flag the comparison sees nothing.
      await engine.syncOnce();
      expect(server.blocklistCalls, 0);

      await db.setState('blocklist_check', '1');
      server.pages['r.2'] = pageJson(cursor: 'r.3', events: [eventJson('contact.changed', 'contact', kKey, 'r.3')]);
      await engine.syncOnce();
      expect(server.blocklistCalls, 1);
      expect((await db.watchMessageRows('d:$kKey').first).single.body, 'back');
      expect(await db.getState('blocklist_check'), isNull);
    });

    test('a flag set while a sync runs survives that run', () async {
      final db = DataDb.memory();
      addTearDown(db.close);
      final server = _FlagDuringBlocklist(db);
      final engine = SyncEngine(db: db, api: server, radio: 'aa11');
      await db.setState('cursor', 'r.1');
      await db.setState('radio', 'aa11');
      await db.setState('blocklist_check', 'w1');
      server.pages['r.1'] = pageJson(cursor: 'r.2');
      await engine.syncOnce();
      expect(server.blocklistCalls, 1);
      expect(await db.getState('blocklist_check'), 'w2');
    });
  });

  group('widgets', () {
    Widget app(Widget child) => ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: child),
          ),
        );

    testWidgets('a cached answer shows with its date until a new one comes', (t) async {
      final at = DateTime(2026, 12, 1, 14, 30);
      await t.pumpWidget(app(OpRunner<int>(
        actionLabel: 'Ask',
        start: () async => MeshOp<int>(id: 'x', result: Future.value(7), cancellable: false, cancel: () async {}),
        cached: () async => (3, at),
        resultBuilder: (_, v) => Text('value $v'),
      )));
      await t.pumpAndSettle();
      expect(find.text('value 3'), findsOneWidget);
      expect(find.textContaining('12/1/2026'), findsOneWidget);
      await t.tap(find.text('Ask'));
      await t.pumpAndSettle();
      expect(find.text('value 7'), findsOneWidget);
    });
  });
}

class _Offline extends FakeSyncSource {
  @override
  Future<v1.SyncPage> sync(String? since, {int limit = 500}) async => throw StateError('offline');
}

/// A server whose blocklist read coincides with another block written here.
class _FlagDuringBlocklist extends FakeSyncSource {
  _FlagDuringBlocklist(this.db);
  final DataDb db;

  @override
  Future<v1.Blocklist> blocklist() async {
    final b = await super.blocklist();
    await db.setState('blocklist_check', 'w2');
    return b;
  }
}

/// A bare drift database over a raw executor (builds the old file).
class _Raw extends GeneratedDatabase {
  _Raw(super.e);
  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];
  @override
  int get schemaVersion => 4;
  @override
  MigrationStrategy get migration => MigrationStrategy(onCreate: (_) async {}, onUpgrade: (_, _, _) async {});
}
