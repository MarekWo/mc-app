// The schema of a radio's database, as SQL steps: entry n leads to version
// n + 1. Released steps are never edited; a change is a new step at the end,
// together with the table classes in radio_db.dart (a test compares the two).
//
// drift does not migrate this file, because both isolates may open it at the
// same moment after an update: the step below runs in one exclusive
// transaction, so the second one waits and finds the work done.
import 'dart:io' show sleep;

import 'package:sqlite3/sqlite3.dart';

const radioSchema = <List<String>>[
  // 1: stage D1
  [
    '''
    CREATE TABLE meta (
      key TEXT NOT NULL,
      value TEXT NULL,
      PRIMARY KEY (key)
    )
    ''',
    '''
    CREATE TABLE channels (
      channel_id TEXT NOT NULL,
      name TEXT NOT NULL,
      slot INTEGER NULL,
      muted INTEGER NOT NULL DEFAULT 0 CHECK (muted IN (0, 1)),
      favourite INTEGER NOT NULL DEFAULT 0 CHECK (favourite IN (0, 1)),
      notify_profile TEXT NULL,
      region TEXT NULL,
      PRIMARY KEY (channel_id)
    )
    ''',
    '''
    CREATE TABLE contacts (
      public_key TEXT NOT NULL,
      name TEXT NOT NULL,
      type INTEGER NOT NULL,
      flags INTEGER NOT NULL DEFAULT 0,
      last_advert INTEGER NULL,
      last_seen INTEGER NULL,
      first_seen INTEGER NULL,
      lat REAL NULL,
      lon REAL NULL,
      path TEXT NULL,
      hops INTEGER NULL,
      hash_size INTEGER NULL,
      on_device INTEGER NOT NULL DEFAULT 1 CHECK (on_device IN (0, 1)),
      blocked INTEGER NOT NULL DEFAULT 0 CHECK (blocked IN (0, 1)),
      ignored INTEGER NOT NULL DEFAULT 0 CHECK (ignored IN (0, 1)),
      protected INTEGER NOT NULL DEFAULT 0 CHECK (protected IN (0, 1)),
      no_auto_flood INTEGER NOT NULL DEFAULT 0 CHECK (no_auto_flood IN (0, 1)),
      PRIMARY KEY (public_key)
    )
    ''',
    '''
    CREATE TABLE saved_paths (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      public_key TEXT NOT NULL,
      path TEXT NOT NULL,
      hash_size INTEGER NOT NULL,
      label TEXT NOT NULL DEFAULT '',
      is_primary INTEGER NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1)),
      sort INTEGER NOT NULL DEFAULT 0
    )
    ''',
    '''
    CREATE TABLE regions (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      is_default INTEGER NOT NULL DEFAULT 0 CHECK (is_default IN (0, 1))
    )
    ''',
    '''
    CREATE TABLE messages (
      n INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      conversation TEXT NOT NULL,
      dedup TEXT NOT NULL UNIQUE,
      body TEXT NOT NULL,
      ts INTEGER NOT NULL,
      sender_ts INTEGER NOT NULL,
      own INTEGER NOT NULL DEFAULT 0 CHECK (own IN (0, 1)),
      sender TEXT NULL,
      txt_type INTEGER NOT NULL DEFAULT 0,
      hops INTEGER NULL,
      hash_size INTEGER NULL,
      snr REAL NULL,
      rssi INTEGER NULL,
      cut INTEGER NOT NULL DEFAULT 0 CHECK (cut IN (0, 1)),
      region TEXT NULL,
      packet_hash TEXT NULL,
      raw_packet BLOB NULL,
      delivery_status TEXT NULL,
      delivery_attempt INTEGER NULL,
      delivery_max_attempts INTEGER NULL,
      delivery_path TEXT NULL,
      delivery_hash_size INTEGER NULL
    )
    ''',
    '''
    CREATE TABLE copies (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      message INTEGER NOT NULL REFERENCES messages (n) ON DELETE CASCADE,
      path TEXT NOT NULL,
      hash_size INTEGER NOT NULL,
      snr REAL NULL,
      rssi INTEGER NULL,
      heard_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE deliveries (
      message INTEGER NOT NULL REFERENCES messages (n) ON DELETE CASCADE,
      attempt INTEGER NOT NULL DEFAULT 0,
      due_at INTEGER NOT NULL,
      restore_path TEXT NULL,
      PRIMARY KEY (message)
    )
    ''',
    '''
    CREATE TABLE acks (
      code INTEGER NOT NULL,
      message INTEGER NOT NULL REFERENCES messages (n) ON DELETE CASCADE,
      attempt INTEGER NOT NULL,
      sent_at INTEGER NOT NULL,
      PRIMARY KEY (code)
    )
    ''',
    '''
    CREATE TABLE outbox (
      client_id TEXT NOT NULL,
      conversation TEXT NOT NULL,
      body TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      state TEXT NOT NULL,
      error TEXT NULL,
      PRIMARY KEY (client_id)
    )
    ''',
    '''
    CREATE TABLE read_markers (
      conversation TEXT NOT NULL,
      n INTEGER NOT NULL,
      ts INTEGER NOT NULL,
      PRIMARY KEY (conversation)
    )
    ''',
    '''
    CREATE TABLE drafts (
      conversation TEXT NOT NULL,
      body TEXT NOT NULL,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (conversation)
    )
    ''',
    'CREATE INDEX messages_by_time ON messages (conversation, ts, n)',
    'CREATE INDEX messages_by_n ON messages (conversation, n)',
    'CREATE INDEX messages_ts ON messages (ts)',
    'CREATE INDEX copies_by_message ON copies (message)',
  ],
  // 2: stage D2
  [
    'ALTER TABLE contacts ADD COLUMN last_mod INTEGER NULL',
    // Every contact is read once more, for the new column.
    "DELETE FROM meta WHERE key = 'contacts_since'",
    'ALTER TABLE contacts ADD COLUMN edited_mod INTEGER NULL',
    'ALTER TABLE contacts ADD COLUMN pending INTEGER NOT NULL DEFAULT 0 CHECK (pending IN (0, 1))',
    'ALTER TABLE contacts ADD COLUMN muted INTEGER NOT NULL DEFAULT 0 CHECK (muted IN (0, 1))',
    'ALTER TABLE deliveries ADD COLUMN flood_from INTEGER NULL',
    '''
    CREATE TABLE blocked_names (
      name TEXT NOT NULL,
      since INTEGER NOT NULL,
      PRIMARY KEY (name)
    )
    ''',
  ],
  // 3: stage D3
  [
    'CREATE INDEX messages_by_hash ON messages (packet_hash)',
  ],
  // 4: stage D3, regions and the resend in channels
  [
    'ALTER TABLE messages ADD COLUMN echo_state TEXT NULL',
    'ALTER TABLE messages ADD COLUMN auto_resent INTEGER NOT NULL DEFAULT 0 CHECK (auto_resent IN (0, 1))',
  ],
  // 5: stage D3, several paths and the full retry
  [
    // Never used: which path goes back is decided when it goes back.
    'ALTER TABLE deliveries DROP COLUMN restore_path',
    'ALTER TABLE deliveries ADD COLUMN legs TEXT NULL',
    'ALTER TABLE contacts ADD COLUMN path_tried INTEGER NOT NULL DEFAULT 0 CHECK (path_tried IN (0, 1))',
    'CREATE UNIQUE INDEX saved_paths_route ON saved_paths (public_key, path, hash_size)',
  ],
  // 6: stage D3, search. Kept by triggers, so no write can forget it; drift
  // does not know these. The index folds accents by itself, but not ł.
  [
    '''
    CREATE VIEW messages_text AS
      SELECT n, replace(replace(body, 'ł', 'l'), 'Ł', 'L') AS body FROM messages
    ''',
    '''
    CREATE VIRTUAL TABLE messages_fts USING fts5(
      body, content='messages_text', content_rowid='n', tokenize='unicode61 remove_diacritics 2'
    )
    ''',
    '''
    CREATE TRIGGER messages_fts_insert AFTER INSERT ON messages BEGIN
      INSERT INTO messages_fts (rowid, body)
        VALUES (new.n, replace(replace(new.body, 'ł', 'l'), 'Ł', 'L'));
    END
    ''',
    '''
    CREATE TRIGGER messages_fts_delete AFTER DELETE ON messages BEGIN
      INSERT INTO messages_fts (messages_fts, rowid, body)
        VALUES ('delete', old.n, replace(replace(old.body, 'ł', 'l'), 'Ł', 'L'));
    END
    ''',
    '''
    CREATE TRIGGER messages_fts_update AFTER UPDATE OF body ON messages BEGIN
      INSERT INTO messages_fts (messages_fts, rowid, body)
        VALUES ('delete', old.n, replace(replace(old.body, 'ł', 'l'), 'Ł', 'L'));
      INSERT INTO messages_fts (rowid, body)
        VALUES (new.n, replace(replace(new.body, 'ł', 'l'), 'Ł', 'L'));
    END
    ''',
    "INSERT INTO messages_fts (messages_fts) VALUES ('rebuild')",
  ],
  // 7: stage D5, logins to rooms
  [
    '''
    CREATE TABLE sessions (
      public_key TEXT NOT NULL,
      role TEXT NULL,
      login_at INTEGER NULL,
      server_ts INTEGER NULL,
      floor_ts INTEGER NULL,
      heard_at INTEGER NULL,
      stale INTEGER NOT NULL DEFAULT 0 CHECK (stale IN (0, 1)),
      auto_login INTEGER NOT NULL DEFAULT 0 CHECK (auto_login IN (0, 1)),
      PRIMARY KEY (public_key)
    )
    ''',
  ],
];

/// Brings [db] to the newest version. Runs before drift looks at the file.
/// A file of a newer build is refused, not touched.
void prepareRadioDb(Database db) => migrateRadioDb(db, radioSchema);

/// While another connection switches a file to WAL, or opens or closes it as
/// the only one, SQLite does not always apply the busy timeout: this one gets
/// "locked" right away.
T _patiently<T>(T Function() work) {
  for (var tries = 0;; tries++) {
    try {
      return work();
    } on SqliteException catch (e) {
      if (e.resultCode != SqlError.SQLITE_BUSY || tries >= 500) rethrow;
      sleep(const Duration(milliseconds: 20));
    }
  }
}

/// [prepareRadioDb] with other steps, for tests.
void migrateRadioDb(Database db, List<List<String>> steps) {
  // Readers do not wait for the writer; writers wait for each other.
  db.execute('PRAGMA busy_timeout = 10000');
  _patiently(() => db.execute('PRAGMA journal_mode = WAL'));
  db.execute('PRAGMA foreign_keys = ON');
  if (_patiently(() => db.userVersion) == steps.length) return;
  _patiently(() => db.execute('BEGIN IMMEDIATE'));
  try {
    final from = db.userVersion; // again: the other isolate may have done it
    if (from > steps.length) throw StateError('radio database of a newer app version ($from)');
    for (final step in steps.skip(from)) {
      step.forEach(db.execute);
    }
    db.userVersion = steps.length;
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
}
