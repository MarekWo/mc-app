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

  /// Read up to (unix seconds), 0 = never (schema 4).
  IntColumn get readTs => integer().withDefault(const Constant(0))();

  /// The channel's notification profile id (schema 6).
  TextColumn get notifyProfile => text().nullable()();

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

  /// Own channel message whose packet the server can send again (schema 2).
  BoolColumn get canResend => boolean().withDefault(const Constant(false))();

  /// Copies heard of a channel message (schema 2).
  IntColumn get echoes => integer().nullable()();

  // Schema 4: what the web UI shows under a message.
  RealColumn get snr => real().nullable()();

  /// Bytes per hop of the path, 1 to 3.
  IntColumn get hashSize => integer().nullable()();
  TextColumn get region => text().nullable()();
  TextColumn get packetHash => text().nullable()();

  /// 0 plain, 2 room post, 3 a remote CLI command (shown verbatim).
  IntColumn get txtType => integer().nullable()();

  /// Own direct messages: the attempt that was delivered, of how many, and
  /// the route it took.
  IntColumn get deliveryAttempt => integer().nullable()();
  IntColumn get deliveryMaxAttempts => integer().nullable()();
  TextColumn get deliveryPath => text().nullable()();
  IntColumn get deliveryHashSize => integer().nullable()();

  // Schema 7 (revision 13, T23/T25).
  TextColumn get echoState => text().nullable()();
  BoolColumn get autoResent => boolean().withDefault(const Constant(false))();
  IntColumn get rssi => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Own messages not yet confirmed by the server (schema 2). A row leaves when
/// the server answers with the stored message (which then is in [Messages]).
@DataClassName('OutboxRow')
class OutboxItems extends Table {
  @override
  String get tableName => 'outbox';

  /// The send's client_id (a random UUID): repeating it never transmits twice.
  TextColumn get clientId => text()();
  TextColumn get conversationId => text()();
  TextColumn get body => text()();

  /// Unix milliseconds of the first attempt.
  IntColumn get createdAt => integer()();

  /// sending: being tried with this id (safe to repeat); unknown: the radio
  /// did not answer or refused, it may be on air (only the user decides to
  /// send again, with a new id); failed: surely not sent ([error] says why).
  TextColumn get state => text()();
  TextColumn get error => text().nullable()();

  @override
  Set<Column> get primaryKey => {clientId};
}

/// Contacts of the radio and the server's cache (schema 3). Loaded in full
/// the first time they are needed (state `contacts_loaded`), then kept
/// current from contact.* events.
@DataClassName('ContactRow')
class Contacts extends Table {
  TextColumn get publicKey => text()();
  TextColumn get name => text()();
  IntColumn get type => integer()();
  IntColumn get flags => integer().withDefault(const Constant(0))();
  IntColumn get lastSeen => integer().nullable()();
  IntColumn get lastAdvert => integer().nullable()();
  IntColumn get firstSeen => integer().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();
  TextColumn get path => text().nullable()();
  IntColumn get outPathLen => integer().nullable()();
  IntColumn get hashSize => integer().nullable()();
  BoolColumn get onDevice => boolean().withDefault(const Constant(false))();
  BoolColumn get pending => boolean().withDefault(const Constant(false))();
  BoolColumn get blocked => boolean().withDefault(const Constant(false))();
  BoolColumn get ignored => boolean().withDefault(const Constant(false))();
  BoolColumn get isProtected => boolean().named('protected').withDefault(const Constant(false))();
  BoolColumn get noAutoFlood => boolean().withDefault(const Constant(false))();
  TextColumn get source => text().nullable()();
  TextColumn get conversation => text().nullable()();

  @override
  Set<Column> get primaryKey => {publicKey};
}

/// Unsent text of a conversation (schema 5). Local only: no sync, no
/// resync touches it; a row leaves when the text is sent or emptied.
@DataClassName('DraftRow')
class Drafts extends Table {
  TextColumn get conversationId => text()();
  TextColumn get body => text()();

  /// Unix milliseconds of the last change.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {conversationId};
}

/// The last telemetry a contact answered (schema 5), shown on the next
/// visit with its time. Local only.
@DataClassName('TelemetryRow')
class ContactTelemetry extends Table {
  @override
  String get tableName => 'contact_telemetry';

  TextColumn get publicKey => text()();

  /// The LPP values as JSON ([{channel, type, value}]).
  TextColumn get lpp => text()();

  /// Unix milliseconds the answer came.
  IntColumn get receivedAt => integer()();

  @override
  Set<Column> get primaryKey => {publicKey};
}

/// Key/value state of the sync: `cursor`, `radio`.
class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Conversations, Messages, SyncState, OutboxItems, Contacts, Drafts, ContactTelemetry])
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
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(messages, messages.canResend);
            await m.addColumn(messages, messages.echoes);
            await m.createTable(outboxItems);
          }
          if (from < 3) {
            await m.createTable(contacts);
          }
          if (from < 4) {
            for (final c in [
              messages.snr,
              messages.hashSize,
              messages.region,
              messages.packetHash,
              messages.txtType,
              messages.deliveryAttempt,
              messages.deliveryMaxAttempts,
              messages.deliveryPath,
              messages.deliveryHashSize,
            ]) {
              await m.addColumn(messages, c);
            }
            await m.addColumn(conversations, conversations.readTs);
            // Stored messages lack the new fields: read them again once.
            await customStatement(
                "INSERT OR REPLACE INTO sync_state (key, value) VALUES ('meta_backfill', '1')");
          }
          if (from < 5) {
            await m.createTable(drafts);
            await m.createTable(contactTelemetry);
          }
          if (from < 6) {
            await m.addColumn(conversations, conversations.notifyProfile);
            // Stored conversations lack it: the next sync reads them again.
            await customStatement(
                "INSERT OR REPLACE INTO sync_state (key, value) VALUES ('conversations_reload', '1')");
          }
          if (from < 7) {
            // Null on stored rows: the server has none for them either
            // (before revision 13), and events bring the new ones.
            for (final c in [messages.echoState, messages.autoResent, messages.rssi]) {
              await m.addColumn(messages, c);
            }
          }
        },
      );

  Future<String?> getState(String key) async {
    final row = await (select(syncState)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  /// Stores [value] under [key]; null clears it. (A data class would drop
  /// the null on upsert and keep the old value.)
  Future<void> setState(String key, String? value) => into(syncState)
      .insertOnConflictUpdate(SyncStateCompanion(key: Value(key), value: Value(value)));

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

  Future<void> upsertConversation(ConversationsCompanion row) =>
      into(conversations).insertOnConflictUpdate(row);

  Future<void> upsertMessages(List<MessagesCompanion> rows) async {
    if (rows.isEmpty) return;
    await batch((b) => b.insertAllOnConflictUpdate(messages, rows));
  }

  Future<void> deleteMessagesOf(String conversationId) =>
      (delete(messages)..where((t) => t.conversationId.equals(conversationId))).go();

  /// Messages older than the server's retention cutoffs (unix seconds; null:
  /// that kind was not pruned). Own messages still waiting to be sent are in
  /// the outbox, not here.
  Future<int> deleteMessagesBefore({int? channelBefore, int? dmBefore}) async {
    var n = 0;
    if (channelBefore != null) {
      n += await (delete(messages)
            ..where((t) => t.conversationId.like('c:%') & t.ts.isSmallerThanValue(channelBefore)))
          .go();
    }
    if (dmBefore != null) {
      n += await (delete(messages)
            ..where((t) => t.conversationId.like('d:%') & t.ts.isSmallerThanValue(dmBefore)))
          .go();
    }
    return n;
  }

  /// Wiped on a resync; drafts, the outbox and cached telemetry are local
  /// and stay.
  Future<void> clearData() async {
    await batch((b) {
      b.deleteAll(conversations);
      b.deleteAll(messages);
      b.deleteAll(contacts);
    });
    // Contacts are re-read in full the next time they are needed.
    await setState('contacts_loaded', null);
  }

  // ---- contacts

  Stream<List<ContactRow>> watchContactRows() =>
      (select(contacts)..orderBy([(t) => OrderingTerm(expression: t.name.collate(Collate.noCase))]))
          .watch();

  Stream<ContactRow?> watchContactRow(String publicKey) =>
      (select(contacts)..where((t) => t.publicKey.equals(publicKey))).watchSingleOrNull();

  Future<ContactRow?> contactRow(String publicKey) =>
      (select(contacts)..where((t) => t.publicKey.equals(publicKey))).getSingleOrNull();

  Future<bool> contactsLoaded() async => await getState('contacts_loaded') == '1';

  /// Replaces every contact (a full read) and marks them loaded.
  Future<void> replaceContacts(List<ContactsCompanion> rows) => transaction(() async {
        await delete(contacts).go();
        await batch((b) => b.insertAll(contacts, rows));
        await setState('contacts_loaded', '1');
      });

  Future<void> upsertContacts(List<ContactsCompanion> rows) async {
    if (rows.isEmpty) return;
    await batch((b) => b.insertAllOnConflictUpdate(contacts, rows));
  }

  Future<void> deleteContacts(Iterable<String> keys) async {
    if (keys.isEmpty) return;
    await (delete(contacts)..where((t) => t.publicKey.isIn(keys))).go();
  }

  Stream<List<OutboxRow>> watchOutbox(String conversationId) => (select(outboxItems)
        ..where((t) => t.conversationId.equals(conversationId))
        ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
      .watch();

  Future<List<OutboxRow>> outboxRows() => select(outboxItems).get();

  Future<OutboxRow?> outboxRow(String clientId) =>
      (select(outboxItems)..where((t) => t.clientId.equals(clientId))).getSingleOrNull();

  Future<void> putOutbox(OutboxRow row) => into(outboxItems).insertOnConflictUpdate(row);

  Future<void> setOutboxState(String clientId, String state, {String? error}) =>
      (update(outboxItems)..where((t) => t.clientId.equals(clientId)))
          .write(OutboxItemsCompanion(state: Value(state), error: Value(error)));

  Future<void> deleteOutbox(String clientId) =>
      (delete(outboxItems)..where((t) => t.clientId.equals(clientId))).go();

  /// The server stored the send: the message replaces its outbox row.
  Future<void> confirmSend(String clientId, MessagesCompanion? message) =>
      transaction(() async {
        if (message != null) await upsertMessages([message]);
        await deleteOutbox(clientId);
      });

  /// One stored message; null when it is not stored.
  Future<MessageRow?> messageById(String id) =>
      (select(messages)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The oldest stored message of a conversation (for paging back).
  Future<MessageRow?> oldestMessage(String conversationId) => (select(messages)
        ..where((t) => t.conversationId.equals(conversationId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.ts),
          (t) => OrderingTerm(expression: t.seq),
        ])
        ..limit(1))
      .getSingleOrNull();

  /// Ids of every stored message, oldest first (the schema 4 backfill).
  Future<List<String>> allMessageIds() async {
    final q = selectOnly(messages)
      ..addColumns([messages.id])
      ..orderBy([OrderingTerm(expression: messages.ts)]);
    return [for (final r in await q.get()) r.read(messages.id)!];
  }

  /// Drops channel messages of blocked senders and the messages of blocked
  /// contacts' conversations (the server leaves them out of every list).
  Future<int> deleteBlocked(Set<String> names, Set<String> contactConversations) async {
    var n = 0;
    if (names.isNotEmpty) {
      n += await (delete(messages)
            ..where((t) => t.own.equals(false) & t.conversationId.like('c:%') & t.sender.isIn(names)))
          .go();
    }
    if (contactConversations.isNotEmpty) {
      n += await (delete(messages)..where((t) => t.conversationId.isIn(contactConversations))).go();
    }
    return n;
  }

  Future<int> messageCount(String conversationId) async {
    final c = messages.id.count();
    final q = selectOnly(messages)
      ..addColumns([c])
      ..where(messages.conversationId.equals(conversationId));
    return (await q.getSingle()).read(c) ?? 0;
  }

  // ---- drafts (schema 5)

  Future<String?> draft(String conversationId) async =>
      (await (select(drafts)..where((t) => t.conversationId.equals(conversationId))).getSingleOrNull())?.body;

  /// Stores [body]; blank text removes the draft.
  Future<void> setDraft(String conversationId, String body, {int? now}) async {
    if (body.trim().isEmpty) {
      await (delete(drafts)..where((t) => t.conversationId.equals(conversationId))).go();
      return;
    }
    await into(drafts).insertOnConflictUpdate(DraftsCompanion.insert(
      conversationId: conversationId,
      body: body,
      updatedAt: now ?? DateTime.now().millisecondsSinceEpoch,
    ));
  }

  Stream<Map<String, String>> watchDrafts() =>
      select(drafts).watch().map((rows) => {for (final r in rows) r.conversationId: r.body});

  // ---- contact telemetry (schema 5)

  Future<TelemetryRow?> telemetry(String publicKey) =>
      (select(contactTelemetry)..where((t) => t.publicKey.equals(publicKey.toLowerCase()))).getSingleOrNull();

  Future<void> putTelemetry(String publicKey, String lppJson, int receivedAt) =>
      into(contactTelemetry).insertOnConflictUpdate(TelemetryRow(
        publicKey: publicKey.toLowerCase(),
        lpp: lppJson,
        receivedAt: receivedAt,
      ));
}
