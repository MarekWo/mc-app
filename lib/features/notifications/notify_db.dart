// State of the background service, written by the service isolate (the UI only
// forgets what was removed):
// which alerts were shown (de-duplication across live frames and the
// /notifications catch-up) and the cursor each server was last live at.
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

part 'notify_db.g.dart';

@DataClassName('SeenRow')
class SeenNotifications extends Table {
  TextColumn get serverId => text()();

  /// `cm:<n>` or `dm:<n>` (NotifyFrame.message).
  TextColumn get messageId => text()();
  IntColumn get seenAt => integer()();

  @override
  Set<Column> get primaryKey => {serverId, messageId};
}

@DataClassName('LinkStateRow')
class LinkStates extends Table {
  TextColumn get serverId => text()();

  /// Last cursor received while the socket was live.
  TextColumn get liveCursor => text().nullable()();

  /// Cursor to fetch /notifications from; null when nothing is owed.
  TextColumn get pendingSince => text().nullable()();

  @override
  Set<Column> get primaryKey => {serverId};
}

/// The newest alerts of each conversation, shown together in its one
/// notification (Android MessagingStyle). Cleared when the conversation is
/// read anywhere (schema 2).
@DataClassName('RecentAlertRow')
class RecentAlerts extends Table {
  TextColumn get serverId => text()();
  TextColumn get conversation => text()();
  TextColumn get messageId => text()();
  TextColumn get sender => text()();
  TextColumn get body => text()();

  /// Unix milliseconds.
  IntColumn get ts => integer()();

  @override
  Set<Column> get primaryKey => {serverId, messageId};
}

@DriftDatabase(tables: [SeenNotifications, LinkStates, RecentAlerts])
class NotifyDb extends _$NotifyDb {
  NotifyDb(super.e);

  factory NotifyDb.memory() => NotifyDb(NativeDatabase.memory());

  factory NotifyDb.open(Directory dir) =>
      NotifyDb(NativeDatabase(File(p.join(dir.path, 'notify.sqlite')),
          // The UI opens it too, for a moment, when a server or a radio is removed.
          setup: (db) => db.execute('PRAGMA busy_timeout = 10000')));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(recentAlerts);
        },
      );

  /// Adds an alert and returns the newest [keep] of its conversation, oldest
  /// first (older ones are deleted).
  Future<List<RecentAlertRow>> addRecent(RecentAlertRow row, {int keep = 7}) =>
      transaction(() async {
        await into(recentAlerts).insertOnConflictUpdate(row);
        final all = await (select(recentAlerts)
              ..where((t) => t.serverId.equals(row.serverId) & t.conversation.equals(row.conversation))
              ..orderBy([(t) => OrderingTerm(expression: t.ts, mode: OrderingMode.desc)]))
            .get();
        for (final old in all.skip(keep)) {
          await (delete(recentAlerts)
                ..where((t) => t.serverId.equals(old.serverId) & t.messageId.equals(old.messageId)))
              .go();
        }
        return all.take(keep).toList().reversed.toList();
      });

  /// Forgets the alerts of a conversation up to [tsMs] (read up to there).
  /// Returns how many are left.
  Future<int> dropReadRecent(String serverId, String conversation, int tsMs) async {
    await (delete(recentAlerts)
          ..where((t) =>
              t.serverId.equals(serverId) & t.conversation.equals(conversation) & t.ts.isSmallerOrEqualValue(tsMs)))
        .go();
    final c = recentAlerts.messageId.count();
    final q = selectOnly(recentAlerts)
      ..addColumns([c])
      ..where(recentAlerts.serverId.equals(serverId) & recentAlerts.conversation.equals(conversation));
    return (await q.getSingle()).read(c) ?? 0;
  }

  /// Forgets the alerts of a conversation (it was read). Returns whether
  /// there were any.
  Future<bool> clearRecent(String serverId, String conversation) async {
    final n = await (delete(recentAlerts)
          ..where((t) => t.serverId.equals(serverId) & t.conversation.equals(conversation)))
        .go();
    return n > 0;
  }

  Future<void> clearRecentOfServer(String serverId) =>
      (delete(recentAlerts)..where((t) => t.serverId.equals(serverId))).go();
}

/// What [NotifyInbox] needs from storage.
abstract interface class NotifyStore {
  Future<({String? liveCursor, String? pendingSince})> load(String serverId);
  Future<void> save(String serverId, {String? liveCursor, String? pendingSince});

  /// Records [messageId] as shown. False when it already was (atomic).
  Future<bool> markSeen(String serverId, String messageId, int nowMs);

  /// Keeps the newest [keep] ids of a server.
  Future<void> prune(String serverId, int keep);

  /// Forgets every seen id of a server except [except].
  Future<void> forgetSeen(String serverId, {required String except});

  /// Whether [messageId] was recorded as shown.
  Future<bool> isSeen(String serverId, String messageId);

  /// The `radio:<key>` marker of a server, if any.
  Future<String?> radioMarker(String serverId);
}

class DbNotifyStore implements NotifyStore {
  DbNotifyStore(this.db);
  final NotifyDb db;

  @override
  Future<({String? liveCursor, String? pendingSince})> load(String serverId) async {
    final row = await (db.select(db.linkStates)..where((t) => t.serverId.equals(serverId)))
        .getSingleOrNull();
    return (liveCursor: row?.liveCursor, pendingSince: row?.pendingSince);
  }

  @override
  Future<void> save(String serverId, {String? liveCursor, String? pendingSince}) =>
      db.into(db.linkStates).insertOnConflictUpdate(LinkStatesCompanion.insert(
            serverId: serverId,
            liveCursor: Value(liveCursor),
            pendingSince: Value(pendingSince),
          ));

  @override
  Future<bool> markSeen(String serverId, String messageId, int nowMs) =>
      db.transaction(() async {
        final existing = await (db.select(db.seenNotifications)
              ..where((t) => t.serverId.equals(serverId) & t.messageId.equals(messageId)))
            .getSingleOrNull();
        if (existing != null) return false;
        await db.into(db.seenNotifications).insert(SeenNotificationsCompanion.insert(
            serverId: serverId, messageId: messageId, seenAt: nowMs));
        return true;
      });

  @override
  Future<bool> isSeen(String serverId, String messageId) async =>
      await (db.select(db.seenNotifications)
            ..where((t) => t.serverId.equals(serverId) & t.messageId.equals(messageId)))
          .getSingleOrNull() !=
      null;

  @override
  Future<String?> radioMarker(String serverId) async => (await (db.select(db.seenNotifications)
            ..where((t) => t.serverId.equals(serverId) & t.messageId.like('radio:%'))
            ..limit(1))
          .getSingleOrNull())
      ?.messageId;

  @override
  Future<void> forgetSeen(String serverId, {required String except}) => db.customStatement(
        'DELETE FROM seen_notifications WHERE server_id = ? AND message_id != ?',
        [serverId, except],
      );

  @override
  Future<void> prune(String serverId, int keep) => db.customStatement(
        'DELETE FROM seen_notifications WHERE server_id = ? AND message_id NOT IN '
        '(SELECT message_id FROM seen_notifications WHERE server_id = ? '
        'ORDER BY seen_at DESC LIMIT ?)',
        [serverId, serverId, keep],
      );
}
