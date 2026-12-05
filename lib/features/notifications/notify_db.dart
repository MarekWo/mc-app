// State of the background service, written only by the service isolate:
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

@DriftDatabase(tables: [SeenNotifications, LinkStates])
class NotifyDb extends _$NotifyDb {
  NotifyDb(super.e);

  factory NotifyDb.memory() => NotifyDb(NativeDatabase.memory());

  factory NotifyDb.open(Directory dir) =>
      NotifyDb(NativeDatabase(File(p.join(dir.path, 'notify.sqlite'))));

  @override
  int get schemaVersion => 1;
}

/// What [NotifyInbox] needs from storage.
abstract interface class NotifyStore {
  Future<({String? liveCursor, String? pendingSince})> load(String serverId);
  Future<void> save(String serverId, {String? liveCursor, String? pendingSince});

  /// Records [messageId] as shown. False when it already was (atomic).
  Future<bool> markSeen(String serverId, String messageId, int nowMs);

  /// Keeps the newest [keep] ids of a server.
  Future<void> prune(String serverId, int keep);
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
  Future<void> prune(String serverId, int keep) => db.customStatement(
        'DELETE FROM seen_notifications WHERE server_id = ? AND message_id NOT IN '
        '(SELECT message_id FROM seen_notifications WHERE server_id = ? '
        'ORDER BY seen_at DESC LIMIT ?)',
        [serverId, serverId, keep],
      );
}
