import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/direct/db/radio_db.dart';
import 'package:mc_app/features/direct/db/radio_schema.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/device_secrets.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_protocol/mc_protocol.dart' show MeshPacket, channelTextPayload, hashtagChannelKey, regionKey;
import 'package:sqlite3/sqlite3.dart' show sqlite3;

final radio = 'ab' * 32;
final alice = 'a1' * 32;

RadioMessagesCompanion incoming(String conv, String text, int ts, {String? sender, bool cut = false}) =>
    RadioMessagesCompanion.insert(
        conversation: conv, dedup: dedupKey(conv, ts, 0, text), body: text, ts: ts, senderTs: ts, sender: Value(sender), cut: Value(cut));

/// Tables with their columns, and indexes with theirs. Without the search index,
/// which drift does not know.
Future<Map<String, Object?>> shape(RadioDb db) async {
  final out = <String, Object?>{};
  final names = await db.customSelect("SELECT name, type FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' AND name NOT LIKE 'messages_fts%' AND name <> 'messages_text'").get();
  for (final r in names) {
    final n = r.read<String>('name');
    final info = r.read<String>('type') == 'table' ? 'table_info' : 'index_info';
    out[n] = [for (final c in await db.customSelect('PRAGMA $info($n)').get()) c.data];
    if (info == 'table_info') {
      out['$n fk'] = [for (final c in await db.customSelect('PRAGMA foreign_key_list($n)').get()) c.data];
      out['$n unique'] = [for (final c in await db.customSelect('PRAGMA index_list($n)').get()) (c.data['name'], c.data['unique'])]
          .map((e) => '$e')
          .toList()
        ..sort();
    }
  }
  return out;
}

/// Outside of any closure that holds the test's own objects.
Future<int> _openIn(String path) => Isolate.run(() {
      final d = sqlite3.open(path);
      prepareRadioDb(d);
      final v = d.userVersion;
      d.close();
      return v;
    });

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('mcapp_radio'));
  tearDown(() => dir.deleteSync(recursive: true));

  group('schema', () {
    test('the SQL steps build what the table classes say', () async {
      final sql = RadioDb.openHere(dir, radio);
      final classes = RadioDb(NativeDatabase.memory(setup: (d) => d.userVersion = radioSchema.length));
      await classes.createMigrator().createAll();
      expect(await shape(sql), await shape(classes));
      await sql.close();
      await classes.close();
    });

    test('released steps are unchanged', () {
      // A new step may be added; what a phone has already run may not change.
      final digest = radioSchema.first.join('\n').hashCodeStable;
      expect(digest, step1Digest);
      expect(radioSchema[1].join('\n').hashCodeStable, step2Digest);
      expect(radioSchema[2].join('\n').hashCodeStable, step3Digest);
      expect(radioSchema[3].join('\n').hashCodeStable, step4Digest);
      expect(radioSchema[4].join('\n').hashCodeStable, step5Digest);
      expect(radioSchema[5].join('\n').hashCodeStable, step6Digest);
      expect(radioSchema[6].join('\n').hashCodeStable, step7Digest);
    });

    test('several isolates open a new file at once', () async {
      for (var round = 0; round < 15; round++) {
        final path = '${dir.path}/r$round.sqlite';
        final versions = await Future.wait([for (var i = 0; i < 4; i++) _openIn(path)]);
        expect(versions, everyElement(radioSchema.length));
      }
    });

    test('a later step keeps the data; a failing one changes nothing', () {
      final d = sqlite3.open('${dir.path}/x.sqlite');
      migrateRadioDb(d, radioSchema);
      d.execute("INSERT INTO messages (conversation, dedup, body, ts, sender_ts) VALUES ('c:k', 'x', 'hej', 1, 1)");
      final next = [...radioSchema, ['ALTER TABLE messages ADD COLUMN extra TEXT NULL']];
      expect(() => migrateRadioDb(d, [...next, ['CREATE TABLE a (b)', 'broken']]), throwsA(anything));
      expect(d.userVersion, radioSchema.length);
      migrateRadioDb(d, next);
      expect(d.userVersion, next.length);
      expect(d.select('SELECT body, extra FROM messages').single.values, ['hej', null]);
      d.close();
    });

    test('a file of stage D1 gets the columns of D2 and keeps what it holds', () async {
      final d = sqlite3.open(RadioDb.fileOf(dir, radio).path);
      migrateRadioDb(d, radioSchema.sublist(0, 1));
      d
        ..execute("INSERT INTO contacts (public_key, name, type, blocked) VALUES ('$alice', 'Alice', 1, 1)")
        ..execute("INSERT INTO messages (conversation, dedup, body, ts, sender_ts, own, delivery_status) VALUES ('d:$alice', 'x', 'hej', 1, 1, 1, 'pending')")
        ..execute("INSERT INTO meta (key, value) VALUES ('contacts_since', '7')")
        ..execute('INSERT INTO deliveries (message, attempt, due_at) VALUES (1, 0, 5)')
        ..close();
      final db = RadioDb.openHere(dir, radio);
      final c = (await db.contact(alice))!;
      expect((c.blocked, c.pending, c.muted, c.lastMod), (true, false, false, null));
      expect((await db.openDeliveries()).single.floodFrom, isNull);
      expect(await db.getMeta('contacts_since'), isNull);
      expect(await db.blockedNameRows(), isEmpty);
      await db.close();
    });

    test('a message under way when the paths come goes on', () async {
      final d = sqlite3.open(RadioDb.fileOf(dir, radio).path);
      migrateRadioDb(d, radioSchema.sublist(0, 4));
      d
        ..execute("INSERT INTO contacts (public_key, name, type) VALUES ('$alice', 'Alice', 1)")
        ..execute("INSERT INTO messages (conversation, dedup, body, ts, sender_ts, own, delivery_status) VALUES ('d:$alice', 'x', 'hej', 1, 1, 1, 'pending')")
        ..execute('INSERT INTO deliveries (message, attempt, due_at, restore_path, flood_from) VALUES (1, 2, 5, NULL, 4)')
        ..close();
      final db = RadioDb.openHere(dir, radio);
      final o = (await db.openDeliveries()).single;
      expect((o.message, o.attempt, o.dueAt, o.floodFrom, o.legs), (1, 2, 5, 4, null));
      expect((await db.contact(alice))!.pathTried, isFalse);
      await db.setPathTried(alice, true);
      expect(await db.pathsToPutBack(), [alice]);
      await db.close();
    });

    test('messages stored before there was a search are found', () async {
      final d = sqlite3.open(RadioDb.fileOf(dir, radio).path);
      migrateRadioDb(d, radioSchema.sublist(0, 5));
      d
        ..execute("INSERT INTO messages (conversation, dedup, body, ts, sender_ts) VALUES ('c:k', 'x', 'Zażółć gęślą jaźń', 1, 1)")
        ..close();
      final db = RadioDb.openHere(dir, radio);
      expect(await db.searchMessages('"zazolc"', limit: 5, open: '[', close: ']'), hasLength(1));
      await db.close();
    });

    test('a file of a newer build is refused, not touched', () {
      final d = sqlite3.open('${dir.path}/x.sqlite')..userVersion = 99;
      expect(() => prepareRadioDb(d), throwsStateError);
      expect(d.userVersion, 99);
      d.close();
    });
  });

  group('regions', () {
    late RadioDb db;
    setUp(() => db = RadioDb.openHere(dir, radio));
    tearDown(() => db.close());

    test('one added later is named on what came from it before', () async {
      final key = regionKey('pl');
      Future<int> message(int ts, {List<int>? scope}) async {
        final m = (await db.storeMessage(incoming('c:k1', 'Ala: hej', ts)))!;
        final p = MeshPacket.channelText(channelTextPayload(hashtagChannelKey('#x'), ts, 'Ala: hej'), scopeKey: scope);
        await (db.update(db.radioMessages)..where((t) => t.n.equals(m.n))).write(RadioMessagesCompanion(packetHash: Value(p.hash)));
        expect((await db.storeCopies(p.hash, p.toBytes(), const []))?.n, m.n);
        return m.n;
      }

      final a = await message(1, scope: key), b = await message(2), c = await message(3, scope: regionKey('de'));
      Future<List<String?>> named() async => [for (final n in [a, b, c]) (await db.message(n))!.region];
      expect(await named(), [null, null, null]);
      expect(await db.addRegion('pl'), isNotNull);
      expect(await db.addRegion('pl'), isNull);
      expect(await named(), ['pl', null, null]);
      // From now on at once.
      expect((await db.message(await message(4, scope: key)))!.region, 'pl');
      await db.setDefaultRegion('de');
      expect(await named(), ['pl', null, 'de']);
      expect([for (final r in await db.regionRows()) (r.name, r.isDefault)], [('pl', false), ('de', true)]);
      await db.setDefaultRegion(null);
      expect((await db.regionRows()).any((r) => r.isDefault), isFalse);
    });
  });

  group('messages', () {
    late RadioDb db;
    setUp(() => db = RadioDb.openHere(dir, radio));
    tearDown(() => db.close());

    test('a repeat is stored once; ids are never used twice', () async {
      final a = await db.storeMessage(incoming('c:k1', 'Ala: hej', 100));
      expect(await db.storeMessage(incoming('c:k1', 'Ala: hej', 100)), isNull);
      expect(await db.storeMessage(incoming('c:k2', 'Ala: hej', 100)), isNotNull);
      await db.delete(db.radioMessages).go();
      final b = await db.storeMessage(incoming('c:k1', 'Ala: hej', 101));
      expect(b!.n, greaterThan(a!.n + 1));
    });

    test('a whole copy completes a cut one, not the other way round', () async {
      final whole = 'x' * 160;
      final m = (await db.storeMessage(incoming('d:$alice', whole.substring(0, 157), 1, cut: true)))!;
      expect(await db.storeMessage(incoming('d:$alice', whole, 1)), isNull);
      var r = (await db.message(m.n))!;
      expect((r.body, r.cut), (whole, false));
      await db.storeMessage(incoming('d:$alice', whole.substring(0, 157), 1, cut: true));
      r = (await db.message(m.n))!;
      expect((r.body, r.cut), (whole, false));
    });

    test('messages of an unknown sender move to the contact when it appears', () async {
      final prefix = 'd:${alice.substring(0, 12)}';
      final m = (await db.storeMessage(incoming(prefix, 'hej', 5)))!;
      await db.markRead(prefix, m.n, 5);
      await db.setDraft(prefix, 'szkic');
      await db.storeMessage(incoming(prefix, 'later', 6));
      await db.putContact(RadioContactsCompanion.insert(publicKey: alice, name: 'Alice', type: 1));
      final list = await db.conversationInfos().get();
      expect(list.map((c) => (c.id, c.name, c.unread)), [('d:$alice', 'Alice', 1)]);
      expect(await db.draft('d:$alice'), 'szkic');
      // A repeat now comes under the full key and is still known.
      expect(await db.storeMessage(incoming('d:$alice', 'hej', 5)), isNull);
    });

    test('and when it comes with the contacts of a server', () async {
      final prefix = 'd:${alice.substring(0, 12)}';
      await db.storeMessage(incoming(prefix, 'hej', 5));
      RadioContactsCompanion of(String key) =>
          RadioContactsCompanion.insert(publicKey: key, name: 'Alice', type: 1, onDevice: const Value(false), lat: const Value(null), lon: const Value(null), lastAdvert: const Value(null), lastSeen: const Value(null));
      expect(await db.takeContacts([of(alice), of('b2' * 32)]), (added: 2, updated: 0));
      expect((await db.conversationInfos().get()).map((c) => (c.id, c.name)), [('d:$alice', 'Alice')]);
    });

    test('conversations: unread by number, order by time, channels without messages', () async {
      await db.replaceChannelSlots({0: (id: 'k1', name: 'Public'), 1: (id: 'k2', name: '#test'), 3: (id: 'k1', name: 'Public')});
      await db.storeMessage(incoming('c:k2', 'one', 100, sender: 'Ala'));
      final two = await db.storeMessage(incoming('c:k2', 'two', 90, sender: 'Ola')); // an older time
      await db.markRead('c:k2', two!.n - 1, 100);
      var l = await db.conversationInfos().get();
      expect(l.map((c) => (c.id, c.unread, c.lastText)), [('c:k2', 1, 'one'), ('c:k1', 0, null)]);
      await db.markRead('c:k2', two.n, 100);
      await db.markRead('c:k2', 1, 1); // never back
      l = await db.conversationInfos().get();
      expect((l.first.unread, l.first.readTs), (0, 100));
      expect((await db.channelRows()).firstWhere((c) => c.channelId == 'k1').slot, 0);
      // Off the radio: kept while it has messages.
      await db.replaceChannelSlots({});
      expect((await db.conversationInfos().get()).map((c) => c.id), ['c:k2']);
    });

    test('a contact update keeps the marks of the app', () async {
      await db.putContact(RadioContactsCompanion.insert(publicKey: alice, name: 'Alice', type: 1, firstSeen: const Value(5)));
      await (db.update(db.radioContacts)).write(const RadioContactsCompanion(blocked: Value(true)));
      await db.putContact(RadioContactsCompanion.insert(publicKey: alice, name: 'Alicja', type: 1, firstSeen: const Value(9)));
      final c = (await db.contact(alice))!;
      expect((c.name, c.blocked, c.firstSeen), ('Alicja', true, 5));
    });

    test('delivery: a late answer beats "failed", an unknown code changes nothing', () async {
      final m = await db.confirmSent('x', incoming('d:$alice', 'hej', 1).copyWith(own: const Value(true), deliveryStatus: const Value('pending')),
          ack: 0xF1234567, dueAt: 5, now: 1);
      expect((await db.openDeliveries()).single.message, m.n);
      await db.failDelivery(m.n);
      expect((await db.message(m.n))!.deliveryStatus, 'failed');
      expect(await db.confirmDelivery(1), isNull);
      expect(await db.confirmDelivery(0xF1234567), m.n);
      expect((await db.message(m.n))!.deliveryStatus, 'delivered');
      await db.failDelivery(m.n);
      expect((await db.message(m.n))!.deliveryStatus, 'delivered');
      expect(await db.openDeliveries(), isEmpty);
    });
  });

  test('two connections: one takes an outbox row, a notice shows the change', () async {
    final a = RadioDb.openHere(dir, radio), b = RadioDb.openHere(dir, radio);
    await a.into(a.radioOutbox).insert(
        RadioOutboxCompanion.insert(clientId: 'c1', conversation: 'c:k', body: 'x', createdAt: 1, state: OutboxState.waiting));
    final seen = <String?>[];
    final sub = a.watchOutbox('c:k').listen((l) => seen.add(l.firstOrNull?.state));
    await pumpEventQueue();
    expect(await b.moveOutbox('c1', from: {OutboxState.waiting}, to: OutboxState.taken), isTrue);
    expect(await a.moveOutbox('c1', from: {OutboxState.waiting}, to: OutboxState.stalled), isFalse);
    await pumpEventQueue();
    a.changedElsewhere(['outbox']);
    await pumpEventQueue();
    expect(seen.last, OutboxState.taken);
    await sub.cancel();
    await a.close();
    await b.close();
  });

  group('device profiles', () {
    final d = DeviceConfig(publicKey: radio, name: 'Heltec', addresses: const [BleAddress('AA:BB')], connect: true);

    test('round trip; the servers are untouched', () async {
      final store = ConfigStore(dir);
      const s = ServerConfig(id: 's1', name: 'Home', baseUrl: 'https://x.example');
      await store.save(AppConfig(servers: const [s], devices: [
        d.copyWith(addresses: const [BleAddress('AA:BB'), UsbAddress(vendorId: 1, productId: 2), TcpAddress('10.0.0.9', 5000)]),
      ]));
      final c = await store.load();
      expect(c.servers.single.id, 's1');
      expect(c.device(radio)!.addresses, const [BleAddress('AA:BB'), UsbAddress(vendorId: 1, productId: 2), TcpAddress('10.0.0.9', 5000)]);
      expect(c.activeDevice?.id, radio);
    });

    test('a config without devices is written as before', () {
      expect(const AppConfig().toJson().keys, isNot(contains('devices')));
    });

    test('the hidden switch of older dev builds counts no more', () {
      final j = AppConfig(devices: [d]).toJson();
      for (final old in [j, {...j, 'directMode': false}, {...j, 'directMode': true}]) {
        final c = AppConfig.fromJson(old);
        expect(c.activeDevice?.id, radio);
        expect(c.toJson().keys, isNot(contains('directMode')));
      }
    });

    test('entries that cannot be read cost nothing else', () {
      final c = AppConfig.fromJson({
        'servers': const [],
        'theme': 'dark',
        'devices': [
          5,
          {'publicKey': 'short'},
          {...d.toJson(), 'addresses': [{'kind': 'lora'}, {'kind': 'ble', 'id': 'X'}]},
        ],
      });
      expect(c.theme, 'dark');
      expect(c.devices.single.addresses, const [BleAddress('X')]);
    });

    test('one entry per radio with every address, one connected at a time', () {
      final other = DeviceConfig(publicKey: 'cd' * 32, name: 'Xiao', addresses: const [UsbAddress()], connect: true);
      var l = DeviceConfig.put([d], other);
      expect(l.map((x) => x.connect), [false, true]);
      l = DeviceConfig.put(l, DeviceConfig(publicKey: radio, name: 'Heltec', addresses: const [TcpAddress('h', 1)], connect: true));
      expect(l.first.addresses, const [TcpAddress('h', 1), BleAddress('AA:BB')]);
      expect(l.map((x) => x.connect), [true, false]);
    });

    test('secrets of one radio go together', () async {
      final s = MemoryDeviceSecretStore();
      await s.writeChannelKey(radio, 'k1', 'aa');
      await s.writeChannelKey('cd' * 32, 'k1', 'bb');
      await s.deleteRadio(radio);
      expect((await s.channelKey(radio, 'k1'), await s.channelKey('cd' * 32, 'k1')), (null, 'bb'));
    });
  });
}

const step1Digest = 2020810842;
const step2Digest = 1639672889;
const step3Digest = 1483426325;
const step4Digest = 3900586485;
const step5Digest = 3904228670;
const step6Digest = 2447379348;
const step7Digest = 617912856;

extension on String {
  /// FNV-1a: the same in every run.
  int get hashCodeStable => codeUnits.fold(0x811c9dc5, (h, c) => ((h ^ c) * 0x01000193) & 0xffffffff);
}
