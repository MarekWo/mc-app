import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart';
import 'package:mc_app/features/notifications/notify_db.dart';
import 'package:mc_app/features/notifications/notify_inbox.dart';

Map<String, dynamic> frame(String id, {String conv = 'd:bb'}) => {
      'conversation': conv,
      'message': id,
      'preview': 'p',
      'profile': null,
      'reason': 'dm',
      'sender': 'Bob',
      'sound': true,
      'title': 'Bob',
      'ts': 1,
      'txt_type': 0,
    };

NotificationPage page(List<String> ids,
        {required String cursor, bool more = false, bool resync = false}) =>
    NotificationPage.fromJson({
      'cursor': cursor,
      'more': more,
      'notifications': [for (final i in ids) frame(i)],
      'radio': 'aa',
      'resync_reason': resync ? 'expired' : null,
      'resync_required': resync,
    });

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late NotifyDb db;
  late DbNotifyStore store;
  late List<String> posted;
  late List<String?> fetches;
  late Map<String, NotificationPage> pages;
  late bool failFetch;

  final made = <NotifyInbox>[];
  NotifyInbox track(NotifyInbox i) {
    made.add(i);
    return i;
  }

  NotifyInbox inbox() => track(NotifyInbox(
        serverId: 's1',
        store: store,
        saveDelay: Duration.zero,
        fetch: (since) async {
          fetches.add(since);
          if (failFetch) throw StateError('offline');
          return pages[since] ?? page(const [], cursor: since);
        },
        post: (f, {required live}) async => posted.add('${f.message}${live ? '' : ' backlog'}'),
      ));

  setUp(() {
    db = NotifyDb.memory();
    store = DbNotifyStore(db);
    posted = [];
    fetches = [];
    pages = {};
    failFetch = false;
  });
  tearDown(() async {
    for (final i in made) {
      await i.dispose();
    }
    made.clear();
    await db.close();
  });

  test('first start with no cursor owes nothing: no flood of old alerts', () async {
    final i = inbox();
    await i.init();
    await i.onLive('r.100');
    expect(fetches, isEmpty);
    expect(posted, isEmpty);
  });

  test('a message delivered live and again by the catch-up is shown once', () async {
    final i = inbox();
    await i.init();
    await i.onLive('r.1');
    await i.handle(NotifyFrame.fromJson(frame('dm:5')), live: true);
    i.onCursor('r.2');
    await i.onLinkLost();
    pages['r.2'] = page(['dm:5', 'dm:6'], cursor: 'r.4');
    await i.onLive('r.4');
    expect(posted, ['dm:5', 'dm:6 backlog']);
    expect(i.duplicates, 1);
    expect(fetches, ['r.2']);
    expect(i.pendingSince, isNull);
  });

  test('catch-up follows pages while more', () async {
    final i = inbox();
    await i.init();
    await i.onLive('r.1');
    await i.onLinkLost();
    pages['r.1'] = page(['dm:1', 'dm:2'], cursor: 'n.1', more: true);
    pages['n.1'] = page(['dm:3'], cursor: 'n.2');
    await i.onLive('r.9');
    expect(fetches, ['r.1', 'n.1']);
    expect(posted, ['dm:1 backlog', 'dm:2 backlog', 'dm:3 backlog']);
  });

  test('a failed catch-up is kept and retried (the spike lost it)', () async {
    final i = inbox();
    await i.init();
    await i.onLive('r.1');
    await i.onLinkLost();
    failFetch = true;
    await i.onLive('r.5');
    expect(i.pendingSince, 'r.1');
    expect(posted, isEmpty);
    failFetch = false;
    pages['r.1'] = page(['dm:7'], cursor: 'r.5');
    await i.catchUp();
    expect(posted, ['dm:7 backlog']);
    expect(i.pendingSince, isNull);
  });

  test('a service restart owes what came after the stored live cursor', () async {
    final a = inbox();
    await a.init();
    await a.onLive('r.1');
    a.onCursor('r.3');
    await a.dispose(); // service stopped (or killed after the last save)

    final b = inbox();
    await b.init();
    expect(b.resumeCursor, 'r.3');
    pages['r.3'] = page(['dm:9'], cursor: 'r.4');
    await b.onLive('r.6');
    expect(posted, ['dm:9 backlog']);
  });

  test('switched back on by the user: the off period is not caught up', () async {
    final a = inbox();
    await a.init();
    await a.onLive('r.1');
    await a.dispose();
    final b = inbox();
    await b.init(owesNothing: true);
    expect(b.pendingSince, isNull);
    expect(b.resumeCursor, 'r.1');
    await b.onLive('r.9');
    expect(fetches, isEmpty);
  });

  test('seen ids survive a restart', () async {
    final a = inbox();
    await a.init();
    await a.handle(NotifyFrame.fromJson(frame('dm:1')), live: true);
    await a.dispose();
    final b = inbox();
    await b.init();
    expect(await b.handle(NotifyFrame.fromJson(frame('dm:1')), live: true), isFalse);
    expect(posted, ['dm:1']);
  });

  test('resync_required in /notifications ends the catch-up without alerts', () async {
    final i = inbox();
    await i.init();
    await i.onLive('r.1');
    await i.onLinkLost();
    pages['r.1'] = page(const [], cursor: 'h.1', resync: true);
    await i.onLive('h.1');
    expect(posted, isEmpty);
    expect(i.pendingSince, isNull);
  });

  test('a link lost during a catch-up leaves the new gap owed', () async {
    final i = inbox();
    await i.init();
    await i.onLive('r.1');
    await i.onLinkLost();
    // the catch-up of r.1 runs; while it runs the link goes live and drops again
    var lostOnce = false;
    final slow = track(NotifyInbox(
      serverId: 's1',
      store: store,
      saveDelay: Duration.zero,
      fetch: (since) async {
        fetches.add(since);
        return page(const [], cursor: 'r.3');
      },
      post: (f, {required live}) async {},
    ));
    await slow.init(); // owes r.1 (stored)
    final run = slow.onLive('r.3');
    slow.onCursor('r.4');
    if (!lostOnce) {
      lostOnce = true;
      await slow.onLinkLost();
    }
    await run;
    expect(slow.pendingSince, 'r.4');
  });

  test('prune keeps the newest ids', () async {
    final i = track(NotifyInbox(
      serverId: 's1',
      store: store,
      keepSeen: 3,
      fetch: (_) async => page(const [], cursor: 'x'),
      post: (f, {required live}) async {},
    ));
    await i.init();
    for (var n = 0; n < 100; n++) {
      await i.handle(NotifyFrame.fromJson(frame('dm:$n')), live: true);
    }
    final rows = await db.select(db.seenNotifications).get();
    expect(rows.length, 3);
  });
}
