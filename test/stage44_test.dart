import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/contacts/contacts_page.dart';
import 'package:mc_app/features/map/map_page.dart';
import 'package:mc_app/features/notifications/notify_db.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:mc_app/features/sync/sync_engine.dart';

import 'support/fake_server.dart';

const k1 = 'aa000000000000000000000000000000000000000000000000000000000000a1';
const k2 = 'bb000000000000000000000000000000000000000000000000000000000000b2';
const k3 = 'cc000000000000000000000000000000000000000000000000000000000000c3';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('data DB schema 2 -> 3 keeps messages and the outbox, adds contacts', () async {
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
      raw.execute('CREATE INDEX messages_by_conversation ON messages (conversation_id, ts, seq)');
      raw.execute("INSERT INTO messages (id, conversation_id, seq, body, ts) VALUES ('cm:1', 'c:pub', 1, 'old', 100)");
      raw.execute("INSERT INTO outbox VALUES ('a', 'c:pub', 'x', 1, 'sending', NULL)");
      raw.execute("INSERT INTO sync_state (key, value) VALUES ('cursor', 'r.5')");
      raw.execute('PRAGMA user_version = 2');
    }));
    expect((await db.watchMessageRows('c:pub').first).single.body, 'old');
    expect((await db.outboxRows()).single.clientId, 'a');
    expect(await db.contactsLoaded(), isFalse);
    await db.replaceContacts([contactRow(_c(contactJson(k1, name: 'Ala')))]);
    expect((await db.watchContactRows().first).single.name, 'Ala');
    expect(await db.contactsLoaded(), isTrue);
    await db.close();
  });

  group('contact sync', () {
    late DataDb db;
    late FakeSyncSource server;
    late SyncEngine engine;

    setUp(() async {
      db = DataDb.memory();
      server = FakeSyncSource();
      engine = SyncEngine(db: db, api: server, radio: 'aa11', maxContactReads: 2);
      await db.setState('cursor', 'r.1');
      await db.setState('radio', 'aa11');
    });
    tearDown(() => db.close());

    test('contact events are ignored until the contacts were loaded once', () async {
      server.contactsByKey[k1] = contactJson(k1);
      server.pages['r.1'] = pageJson(cursor: 'r.2', radio: 'aa11', events: [
        eventJson('contact.changed', 'contact', k1, 'r.2'),
      ]);
      await engine.syncOnce();
      expect(server.contactGets, isEmpty);
      expect(await db.watchContactRows().first, isEmpty);
    });

    test('changed contacts are read one by one; deleted ones go', () async {
      await db.replaceContacts([contactRow(_c(contactJson(k1, name: 'Old'))), contactRow(_c(contactJson(k2)))]);
      server.contactsByKey[k1] = contactJson(k1, name: 'New', flags: 1);
      server.pages['r.1'] = pageJson(cursor: 'r.2', radio: 'aa11', events: [
        eventJson('contact.changed', 'contact', k1, 'r.2'),
        eventJson('contact.deleted', 'contact', k2, 'r.2'),
      ]);
      await engine.syncOnce();
      final rows = await db.watchContactRows().first;
      expect(rows.map((r) => r.name), ['New']);
      expect(contactOf(rows.single).favourite, isTrue);
      expect(server.contactListCalls, 0);
      expect(server.contactGets, [k1]); // a deleted one is not asked for
    });

    test('a cleanup of many: deleted without a full read; added again after counts', () async {
      await db.replaceContacts([for (final k in [k1, k2, k3]) contactRow(_c(contactJson(k)))]);
      server.contactsByKey[k3] = contactJson(k3, name: 'Back');
      server.pages['r.1'] = pageJson(cursor: 'r.2', radio: 'aa11', events: [
        for (final k in [k1, k2, k3]) eventJson('contact.deleted', 'contact', k, 'r.2'),
        eventJson('contact.changed', 'contact', k3, 'r.2'),
      ]);
      await engine.syncOnce();
      expect(server.contactListCalls, 0);
      expect((await db.watchContactRows().first).map((r) => r.name), ['Back']);
    });

    test('many changes or contacts.changed -> one full read', () async {
      await db.replaceContacts([contactRow(_c(contactJson(k1)))]);
      for (final k in [k1, k2, k3]) {
        server.contactsByKey[k] = contactJson(k);
      }
      server.pages['r.1'] = pageJson(cursor: 'r.2', radio: 'aa11', events: [
        for (final k in [k1, k2, k3]) eventJson('contact.changed', 'contact', k, 'r.2'),
      ]);
      await engine.syncOnce();
      expect(server.contactListCalls, 1);
      expect(server.contactGets, isEmpty);
      expect((await db.watchContactRows().first).length, 3);
    });

    test('a resync reads loaded contacts again (list and map do not go empty)', () async {
      await db.replaceContacts([contactRow(_c(contactJson(k1)))]);
      server.contactsByKey[k2] = contactJson(k2, name: 'Fresh');
      server.pages['r.1'] = pageJson(cursor: 'r.9', radio: 'aa11', resync: true, reason: 'expired');
      await engine.syncOnce();
      expect(await db.contactsLoaded(), isTrue);
      expect((await db.watchContactRows().first).map((r) => r.name), ['Fresh']);
    });

    test('a resync before contacts were ever loaded does not read them', () async {
      server.contactsByKey[k2] = contactJson(k2);
      server.pages['r.1'] = pageJson(cursor: 'r.9', radio: 'aa11', resync: true, reason: 'expired');
      await engine.syncOnce();
      expect(server.contactListCalls, 0);
      expect(await db.contactsLoaded(), isFalse);
    });

    test('a contact change without a rename does not re-read the conversations', () async {
      await db.replaceContacts([contactRow(_c(contactJson(k1, name: 'Same')))]);
      server.contactsByKey[k1] = contactJson(k1, name: 'Same', flags: 1);
      server.pages['r.1'] = pageJson(cursor: 'r.2', radio: 'aa11', events: [
        eventJson('contact.changed', 'contact', k1, 'r.2'),
      ]);
      await engine.syncOnce();
      expect(server.conversationCalls, 0);
      server.contactsByKey[k1] = contactJson(k1, name: 'Renamed');
      server.pages['r.2'] = pageJson(cursor: 'r.3', radio: 'aa11', events: [
        eventJson('contact.changed', 'contact', k1, 'r.3'),
      ]);
      await engine.syncOnce();
      expect(server.conversationCalls, 1);
    });

    test('a full contact load waits for a running sync (no stale snapshot over newer events)', () async {
      await db.replaceContacts([contactRow(_c(contactJson(k1, name: 'Old')))]);
      server.contactsByKey[k1] = contactJson(k1, name: 'New');
      server.pages['r.1'] = pageJson(cursor: 'r.2', radio: 'aa11', events: [
        eventJson('contact.changed', 'contact', k1, 'r.2'),
      ]);
      final sync = engine.syncOnce();
      final load = engine.reloadContacts();
      await Future.wait([sync, load]);
      // The load ran after the sync: one GET per contact, then the list.
      expect(server.contactGets, [k1]);
      expect(server.contactListCalls, 1);
      expect((await db.watchContactRows().first).single.name, 'New');
    });

    test('loadAllContacts pages in key order', () async {
      for (final k in [k1, k2, k3]) {
        server.contactsByKey[k] = contactJson(k);
      }
      final rows = await loadAllContacts(_Paged(server));
      expect(rows.length, 3);
    });
  });

  test('setState(key, null) clears a stored value', () async {
    final db = DataDb.memory();
    await db.setState('radio', 'aa');
    await db.setState('radio', null);
    expect(await db.getState('radio'), isNull);
    await db.close();
  });

  test('alert lines read elsewhere (up to read_ts) are dropped before a new alert', () async {
    final db = NotifyDb.memory();
    RecentAlertRow row(String id, int sec) =>
        RecentAlertRow(serverId: 's', conversation: 'd:bb', messageId: id, sender: 'T', body: id, ts: sec * 1000);
    await db.addRecent(row('dm:1', 100));
    await db.addRecent(row('dm:2', 200));
    await db.addRecent(row('dm:3', 300));
    expect(await db.dropReadRecent('s', 'd:bb', 200 * 1000), 1);
    final left = await db.addRecent(row('dm:4', 400));
    expect(left.map((r) => r.messageId), ['dm:3', 'dm:4']);
    await db.close();
  });

  group('models', () {
    test('positions: the web UI rule (zero means no fix, range, finite)', () {
      expect(validPosition(52.1, 21.0), isTrue);
      expect(validPosition(0, 21.0), isFalse);
      expect(validPosition(52.1, 0), isFalse);
      expect(validPosition(1642, 21), isFalse);
      expect(validPosition(52, -1768), isFalse);
      expect(validPosition(double.nan, 1), isFalse);
      expect(validPosition(null, 1), isFalse);
    });

    test('paths: format, parse, hops', () {
      expect(formatPath('a1b2c3', 1), 'a1,b2,c3');
      expect(formatPath('a1b2c3d4', 2), 'a1b2,c3d4');
      expect(parsePath('A1, b2 c3', 1), 'a1b2c3');
      expect(parsePath('a1b2c', 1), isNull);
      expect(parsePath('a1b2c3', 2), isNull);
      expect(parsePath('', 1), '');
      expect(parsePath('zz', 1), isNull);
      expect(parsePath('aa' * 64, 1), isNull); // 64 hops > 63
      const c = Contact(publicKey: k1, name: 'x', type: NodeType.chat, path: 'a1b2', hashSize: 1, onDevice: true);
      expect(c.hops, 2);
      expect(c.pathLabel, 'a1,b2');
    });

    test('invites: contact links, bare keys, signed adverts; anything else is refused', () {
      final i = ContactInvite.parse('meshcore://contact/add?name=Ala%20K&public_key=${k1.toUpperCase()}&type=3')!;
      expect(i.publicKey, k1);
      expect(i.name, 'Ala K');
      expect(i.type, NodeType.room);
      expect(i.uri, isNotNull);
      expect(ContactInvite.parse(k2)!.uri, isNull);
      expect(ContactInvite.parse('meshcore://${'ab' * 60}')!.uri, isNotNull);
      expect(ContactInvite.parse('https://evil.example/?public_key=$k1'), isNull);
      expect(ContactInvite.parse('meshcore://contact/add?name=x&public_key=12'), isNull);
      // A repeated parameter could show one key and add another: refused.
      expect(ContactInvite.parse('meshcore://contact/add?public_key=$k2&name=Bob&public_key=$k1'), isNull);
      final link = ContactInvite.linkFor(k1, 'Ala K', NodeType.chat);
      final back = ContactInvite.parse(link)!;
      expect((back.publicKey, back.name, back.type), (k1, 'Ala K', NodeType.chat));
    });

    test('distance', () {
      expect(distanceKm(52.2297, 21.0122, 50.0647, 19.9450), closeTo(252, 2));
    });
  });

  test('contacts filter: favourites first, then the most recently heard; type, place, search', () {
    const a = Contact(publicKey: k1, name: 'Alfa', type: NodeType.chat, lastSeen: 10, onDevice: true);
    const b = Contact(publicKey: k2, name: 'Beta', type: NodeType.repeater, lastSeen: 50, onDevice: false);
    const c = Contact(publicKey: k3, name: 'Gamma', type: NodeType.chat, lastSeen: 5, flags: 1, onDevice: true);
    const pending = Contact(publicKey: 'dd', name: 'P', type: NodeType.chat, pending: true);
    const f = ContactFilter();
    expect(f.apply([a, b, c, pending]).map((x) => x.name), ['Gamma', 'Beta', 'Alfa']);
    expect(f.copyWith(type: NodeType.repeater).apply([a, b, c]).single.name, 'Beta');
    expect(f.copyWith(place: ContactPlace.cache).apply([a, b, c]).single.name, 'Beta');
    expect(f.copyWith(favouritesOnly: true).apply([a, b, c]).single.name, 'Gamma');
    expect(f.copyWith(query: 'alf').apply([a, b, c]).single.name, 'Alfa');
    expect(f.copyWith(query: 'bb00').apply([a, b, c]).single.name, 'Beta');
  });

  test('map: only valid positions and the filters', () {
    const a = Contact(publicKey: k1, name: 'A', type: NodeType.chat, lat: 52, lon: 21, onDevice: true);
    const b = Contact(publicKey: k2, name: 'B', type: NodeType.repeater, lat: 0, lon: 0);
    const c = Contact(publicKey: k3, name: 'C', type: NodeType.repeater, lat: 50, lon: 19, flags: 1);
    const f = ContactFilter();
    expect(mappable([a, b, c], f).map((x) => x.name), ['A', 'C']);
    expect(mappable([a, b, c], f.copyWith(type: NodeType.repeater)).single.name, 'C');
    expect(mappable([a, b, c], f.copyWith(favouritesOnly: true)).single.name, 'C');
    expect(mappable([a, b, c], f.copyWith(place: ContactPlace.radio)).single.name, 'A');
    expect(mappable([a, b, c], f.copyWith(query: 'c')).single.name, 'C');
    expect(f.active, isFalse);
    expect(f.copyWith(query: 'x').active, isFalse);
    expect(f.copyWith(place: ContactPlace.cache).active, isTrue);
    expect(tileUserAgent(), startsWith('mc-app/'));
  });

  test('map start: the focused contact, else contacts near the own radio (no world view for one far node)', () {
    const near = Contact(publicKey: k1, name: 'A', type: NodeType.chat, lat: 50.1, lon: 20.0);
    const far = Contact(publicKey: k2, name: 'B', type: NodeType.chat, lat: -23.5, lon: -46.6);
    const own = OwnRadio(lat: 50.15, lon: 19.98);
    final f = startCamera([near, far], own, focus: k2) as FitCoordinates;
    expect(f.coordinates.first.latitude, -23.5);
    expect(f.minZoom, 15);
    final n = startCamera([near, far], own) as FitCoordinates;
    expect(n.coordinates.map((p) => p.latitude), [50.15, 50.1]);
    final all = startCamera([near, far], null) as FitCoordinates;
    expect(all.coordinates.length, 2);
    expect(startCamera(const [], null), isNull);
  });

  test('last heard is the server clock; a node clock in the future is not "just now"', () {
    const c = Contact(publicKey: k1, name: 'A', type: NodeType.chat, lastSeen: 100, lastAdvert: 4174000000);
    expect(c.heardAt, 100);
  });

  test('auto-add result of device.autoadd', () {
    final p = autoAddOf({
      'manual': false,
      'supported': true,
      'types': {'chat': true, 'repeater': false},
      'overwrite_oldest': true,
      'hop_limit': 2,
    }, true);
    expect(p.manual, isFalse);
    expect(p.supported, isTrue);
    expect(p.types, {'chat': true, 'repeater': false});
    expect(p.hopLimit, 2);
    expect(p.autoIgnore, isTrue);
    expect(autoAddOf({'manual': true, 'supported': false}, false).supported, isFalse);
  });

  test('config: theme round trip, unknown values fall back to system', () {
    expect(AppConfig.fromJson(const AppConfig(theme: 'dark').toJson()).theme, 'dark');
    expect(AppConfig.fromJson({'theme': 'neon'}).theme, 'system');
    expect(AppConfig.fromJson({}).theme, 'system');
  });
}

/// GET /contacts with a page size of 1 (checks the paging loop).
class _Paged extends FakeSyncSource {
  _Paged(this.inner);
  final FakeSyncSource inner;
  @override
  Future<v1.ContactList> contacts({String? after, int limit = 1000}) => inner.contacts(after: after, limit: 1);
}

v1.Contact _c(Map<String, dynamic> j) => v1.Contact.fromJson(j);
