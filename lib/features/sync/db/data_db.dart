// Local data of one server + radio (ADR-002 rule 2: the local data model is
// the contract; each database belongs to one radio). Filled only from /sync
// and the resources it points to.
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

part 'data_db.g.dart';

@DataClassName('ConversationRow')
class Conversations extends Table {
  /// `c:<channel id>` or `d:<public key>`
  TextColumn get id => text()();

  /// channel, direct, room (unknown values stored as they come)
  TextColumn get kind => text()();
  TextColumn get name => text()();
  IntColumn get unreadCount => integer().withDefault(const Constant(0))();
  IntColumn get attentionCount => integer().withDefault(const Constant(0))();
  BoolColumn get muted => boolean().withDefault(const Constant(false))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get lastMessageId => text().nullable()();
  TextColumn get lastText => text().nullable()();
  TextColumn get lastSender => text().nullable()();
  IntColumn get lastTs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MessageRow')
@TableIndex(name: 'messages_by_conversation', columns: {#conversationId, #ts, #seq})
class Messages extends Table {
  /// `cm:<n>` or `dm:<n>`
  TextColumn get id => text()();
  TextColumn get conversationId => text()();

  /// The numeric part of the id: orders messages with the same timestamp.
  IntColumn get seq => integer()();
  TextColumn get body => text()();
  IntColumn get ts => integer()();
  BoolColumn get own => boolean().withDefault(const Constant(false))();
  TextColumn get sender => text().nullable()();
  TextColumn get deliveryStatus => text().nullable()();
  IntColumn get hops => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key/value state of the sync: `cursor`, `radio`.
class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Conversations, Messages, SyncState])
class DataDb extends _$DataDb {
  DataDb(super.e);

  /// In-memory database for tests.
  factory DataDb.memory() => DataDb(NativeDatabase.memory());

  /// The file of one server + radio, under [dir].
  factory DataDb.open(Directory dir, String serverId, String? radio) {
    final file = File(p.join(dir.path, fileName(serverId, radio)));
    return DataDb(NativeDatabase.createInBackground(file));
  }

  /// `data_<server>_<first 16 hex of the radio key | none>.sqlite`.
  static String fileName(String serverId, String? radio) {
    final r = (radio == null || radio.isEmpty)
        ? 'none'
        : radio.toLowerCase().replaceAll(RegExp('[^0-9a-f]'), '');
    final short = r.length > 16 ? r.substring(0, 16) : r;
    return 'data_${serverId}_$short.sqlite';
  }

  @override
  int get schemaVersion => 1;

  Future<String?> getState(String key) async {
    final row = await (select(syncState)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setState(String key, String? value) => into(syncState)
      .insertOnConflictUpdate(SyncStateData(key: key, value: value));

  Stream<List<ConversationRow>> watchConversationRows() => (select(conversations)
        ..orderBy([
          (t) => OrderingTerm(expression: t.lastTs, mode: OrderingMode.desc, nulls: NullsOrder.last),
          (t) => OrderingTerm(expression: t.name),
        ]))
      .watch();

  Stream<List<MessageRow>> watchMessageRows(String conversationId) =>
      (select(messages)
            ..where((t) => t.conversationId.equals(conversationId))
            ..orderBy([
              (t) => OrderingTerm(expression: t.ts),
              (t) => OrderingTerm(expression: t.seq),
            ]))
          .watch();

  /// Replaces the whole conversation list (the API returns all of them).
  Future<void> replaceConversations(List<ConversationsCompanion> rows) async {
    await batch((b) {
      b.deleteAll(conversations);
      b.insertAll(conversations, rows);
    });
  }

  Future<void> upsertMessages(List<MessagesCompanion> rows) async {
    if (rows.isEmpty) return;
    await batch((b) => b.insertAllOnConflictUpdate(messages, rows));
  }

  Future<void> deleteMessagesOf(String conversationId) =>
      (delete(messages)..where((t) => t.conversationId.equals(conversationId))).go();

  Future<void> clearData() async {
    await batch((b) {
      b.deleteAll(conversations);
      b.deleteAll(messages);
    });
  }

  Future<int> messageCount(String conversationId) async {
    final c = messages.id.count();
    final q = selectOnly(messages)
      ..addColumns([c])
      ..where(messages.conversationId.equals(conversationId));
    return (await q.getSingle()).read(c) ?? 0;
  }
}
