import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/conversation_title.dart';
import 'package:mc_app/features/notifications/alert_poster.dart';
import 'package:mc_app/features/notifications/notify_db.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_app/features/servers/wrapper_import.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('data DB schema 1 -> 2 keeps messages, adds resend columns and the outbox', () async {
    // Schema 1 as the 4.2 build created it.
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
          '"hops" INTEGER NULL, PRIMARY KEY ("id"))');
      raw.execute('CREATE TABLE "sync_state" ("key" TEXT NOT NULL, "value" TEXT NULL, PRIMARY KEY ("key"))');
      raw.execute('CREATE INDEX messages_by_conversation ON messages (conversation_id, ts, seq)');
      raw.execute("INSERT INTO messages (id, conversation_id, seq, body, ts) VALUES ('cm:1', 'c:pub', 1, 'old', 100)");
      raw.execute("INSERT INTO sync_state (key, value) VALUES ('cursor', 'r.5')");
      raw.execute('PRAGMA user_version = 1');
    }));
    final m = (await db.watchMessageRows('c:pub').first).single;
    expect(m.body, 'old');
    expect(m.canResend, isFalse);
    expect(m.echoes, isNull);
    expect(await db.getState('cursor'), 'r.5');
    await db.putOutbox(const OutboxRow(
        clientId: 'a', conversationId: 'c:pub', body: 'x', createdAt: 1, state: 'sending', error: null));
    expect((await db.outboxRows()).single.clientId, 'a');
    await db.close();
  });

  test('notify DB schema 1 -> 2 adds the recent alerts', () async {
    final db = NotifyDb(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE "seen_notifications" ("server_id" TEXT NOT NULL, '
          '"message_id" TEXT NOT NULL, "seen_at" INTEGER NOT NULL, PRIMARY KEY ("server_id", "message_id"))');
      raw.execute('CREATE TABLE "link_states" ("server_id" TEXT NOT NULL, "live_cursor" TEXT NULL, '
          '"pending_since" TEXT NULL, PRIMARY KEY ("server_id"))');
      raw.execute("INSERT INTO link_states (server_id, live_cursor) VALUES ('s1', 'r.9')");
      raw.execute('PRAGMA user_version = 1');
    }));
    final store = DbNotifyStore(db);
    expect((await store.load('s1')).liveCursor, 'r.9');
    final lines = await db.addRecent(const RecentAlertRow(
        serverId: 's1', conversation: 'c:pub', messageId: 'cm:1', sender: 'a', body: 'x', ts: 1));
    expect(lines.length, 1);
    await db.close();
  });

  test('recent alerts keep the newest per conversation and clear on read', () async {
    final db = NotifyDb.memory();
    for (var i = 1; i <= 9; i++) {
      await db.addRecent(RecentAlertRow(
          serverId: 's', conversation: 'c:a', messageId: 'cm:$i', sender: 'x', body: '$i', ts: i));
    }
    await db.addRecent(const RecentAlertRow(
        serverId: 's', conversation: 'c:b', messageId: 'cm:99', sender: 'x', body: 'b', ts: 5));
    final lines = await db.addRecent(const RecentAlertRow(
        serverId: 's', conversation: 'c:a', messageId: 'cm:10', sender: 'x', body: '10', ts: 10));
    expect(lines.map((l) => l.body), ['4', '5', '6', '7', '8', '9', '10']);
    expect(await db.clearRecent('s', 'c:a'), isTrue);
    expect(await db.clearRecent('s', 'c:a'), isFalse);
    expect(await db.clearRecent('s', 'c:b'), isTrue);
    await db.close();
  });

  test('notification ids are stable, distinct and away from the service notice', () {
    final a = notificationIdFor('srv-1', 'c:pub');
    expect(a, notificationIdFor('srv-1', 'c:pub'));
    // Pinned value: must not change between releases (cancel by id).
    expect(a, 214917152);
    expect(notificationIdFor('srv-1', 'd:ab'), isNot(a));
    expect(notificationIdFor('srv-2', 'c:pub'), isNot(a));
    expect(a, greaterThan(0xffff));
    expect(a, lessThanOrEqualTo(0x7fffffff));
  });

  test('notification payload round trip', () {
    expect(parseNotificationPayload(notificationPayload('s1', 'd:ab|cd')), ('s1', 'd:ab|cd'));
    expect(parseNotificationPayload(notificationPayload('s1', null)), ('s1', null));
    expect(parseNotificationPayload(null), isNull);
    expect(parseNotificationPayload('nopipe'), isNull);
  });

  test('wrapper import: current address first, history, proxy login per host, no duplicates', () {
    final out = WrapperImport.parse({
      'url': 'https://mc.example.org/',
      'history': ['https://mc.example.org', 'http://192.168.1.5:5000', 'not a url ::', 'https://demo.example.net'],
      'users': {'mc.example.org': 'marek', 'demo.example.net': ''},
      'passwords': {'mc.example.org': 'pw'},
    }, known: ['https://demo.example.net']);
    expect(out.map((o) => o.baseUrl), ['https://mc.example.org', 'http://192.168.1.5:5000']);
    expect(out.first.proxyUser, 'marek');
    expect(out.first.proxyPassword, 'pw');
    expect(out[1].proxyUser, isNull);
    expect(WrapperImport.parse(const {}), isEmpty);
    // Paired under another path or scheme: same host and port = known.
    expect(
        WrapperImport.parse({'url': 'https://mc.example.org/mc-webui/'},
            known: ['https://MC.example.org']),
        isEmpty);
    expect(
        WrapperImport.parse({'url': 'http://mc.example.org:5000'}, known: ['https://mc.example.org']),
        hasLength(1));
    expect(WrapperImport.parse({'history': 'garbage', 'users': 3}), isEmpty);
  });

  test('a web-only (2.x) server is not active and survives a config round trip', () {
    const s = ServerConfig(id: 'x', name: 'old', baseUrl: 'https://a', webOnly: true, legacyVersion: '2.20.0');
    expect(s.active, isFalse);
    final back = ServerConfig.fromJson(s.toJson());
    expect(back.webOnly, isTrue);
    expect(back.legacyVersion, '2.20.0');
    expect(const ServerConfig(id: 'y', name: 'n', baseUrl: 'https://b').active, isTrue);
  });

  test('a DM of a contact without a name is shown as an unknown contact', () {
    final l10n = AppLocalizationsEn();
    const key = 'ab12cd34ef567890ab12cd34ef567890ab12cd34ef567890ab12cd34ef567890';
    ConversationSummary c(String id, String name) => ConversationSummary(
        id: id, kind: ConversationKind.direct, name: name, unreadCount: 0,
        attentionCount: 0, muted: false, favorite: false);
    expect(conversationTitle(l10n, c('d:$key', key.substring(0, 12))), 'Unknown contact ab12cd34');
    expect(conversationTitle(l10n, c('d:$key', 'Bob')), 'Bob');
    expect(conversationTitle(l10n, c('c:pub', 'Public')), 'Public');
  });
}
