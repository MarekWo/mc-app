// A chat reads the newest messages only, and more when the user goes back.
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/db/radio_db.dart';
import 'package:mc_app/features/direct/direct_backend.dart';
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  const page = DirectBackend.messagePage;

  setUp(() async {
    Log.sink = LogLines();
    phone = Phone(radio = newRadio());
    phone.startService();
    await phone.openApp();
    await phone.live();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
  });

  /// [count] messages, the oldest first: m0, m1, ...
  Future<void> fill(int count, {bool own = false}) async {
    final db = phone.backend.db;
    final start = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 100000;
    await db.batch((b) => b.insertAll(db.radioMessages, [
          for (var i = 0; i < count; i++)
            RadioMessagesCompanion.insert(
                conversation: testChannel, dedup: 'x$i', body: 'm$i', ts: start + i, senderTs: start + i, own: Value(own)),
        ]));
  }

  test('the newest page, in order; older ones on demand; then no more', () async {
    await fill(page * 2 + 10, own: true); // own: none of them is unread
    var m = await phone.messages(testChannel, (m) => m.isNotEmpty);
    expect((m.length, m.first.text, m.last.text), (page, 'm${page + 10}', 'm${page * 2 + 9}'));
    expect(await phone.app.loadOlder(testChannel), isTrue);
    m = await phone.messages(testChannel, (m) => m.length > page);
    expect((m.length, m.first.text), (page * 2, 'm10'));
    expect(await phone.app.loadOlder(testChannel), isFalse);
    m = await phone.messages(testChannel, (m) => m.length > page * 2);
    expect(m.first.text, 'm0');
    expect(await phone.app.loadOlder(testChannel), isFalse);
  });

  test('an open chat grows, and still gets what comes in', () async {
    await fill(page + 20, own: true);
    final sizes = <int>[];
    String? last;
    final sub = phone.app.watchMessages(testChannel).listen((m) {
      sizes.add(m.length);
      last = m.last.text;
    });
    await until(() => sizes.isNotEmpty);
    await phone.app.loadOlder(testChannel);
    await until(() => sizes.last == page + 20);
    radio.receiveChannel(0, 'Ala: new');
    await until(() => last == 'new');
    expect(sizes.last, page + 21);
    await sub.cancel();
  });

  test('every unread message is there, and one found by search', () async {
    await fill(page + 100);
    expect(await phone.messages(testChannel, (m) => m.isNotEmpty), hasLength(page + 100));
    await fill2(phone);
    expect(await phone.app.loadUntil('d:$alice', 'dm:${await firstOf(phone)}'), isTrue);
    final m = await phone.messages('d:$alice', (m) => m.any((x) => x.text == 'd0'));
    expect(m.length, page + 50);
    expect(await phone.app.loadUntil('d:$alice', 'dm:999999'), isFalse);
  });
}

Future<void> fill2(Phone phone) async {
  final db = phone.backend.db;
  await db.batch((b) => b.insertAll(db.radioMessages, [
        for (var i = 0; i < DirectBackend.messagePage + 50; i++)
          RadioMessagesCompanion.insert(
              conversation: 'd:$alice', dedup: 'd$i', body: 'd$i', ts: 1000 + i, senderTs: 1000 + i, own: const Value(true)),
      ]));
}

Future<int> firstOf(Phone phone) async {
  final db = phone.backend.db;
  return (await (db.select(db.radioMessages)..where((t) => t.dedup.equals('d0'))).getSingle()).n;
}
