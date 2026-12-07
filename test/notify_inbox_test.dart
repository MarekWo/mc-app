import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart';
import 'package:mc_app/features/notifications/notify_db.dart';
import 'package:mc_app/features/notifications/notify_inbox.dart';

Map<String, dynamic> frame(String id, {String conv = 'd:bb', String? radio}) => {
      'radio': ?radio,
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
    // From the head: a notify-mode resume would replay the off period.
    expect(b.resumeCursor, isNull);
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

  group('notify mode', () {
    test('the socket replay pays the debt: no /notifications fetch', () async {
      final i = inbox();
      await i.init();
      await i.onLiveNotify('n.1', null);
      i.onCursor('n.2');
      await i.onLinkLost();
      expect(i.pendingSince, 'n.2');
      expect(i.resumeCursor, 'n.2');
      // reconnect resumes from n.2; replayed alerts come as frames
      await i.handle(NotifyFrame.fromJson(frame('dm:7')), live: false);
      i.onCursor('n.3');
      await i.onLiveNotify('n.3', 'n.2');
      expect(i.pendingSince, isNull);
      expect(fetches, isEmpty);
      expect(posted, ['dm:7 backlog']);
    });

    test('an older debt (failed catch-up before) is still fetched', () async {
      final i = inbox();
      await i.init();
      await i.onLive('r.1');
      await i.onLinkLost();
      failFetch = true;
      await i.onLive('r.5'); // full mode, catch-up fails: r.1 stays owed
      expect(i.pendingSince, 'r.1');
      failFetch = false;
      pages['r.1'] = page(['dm:3'], cursor: 'r.5');
      await i.onLiveNotify('n.6', 'r.5');
      await i.catchUp();
      expect(fetches.last, 'r.1');
      expect(posted, ['dm:3 backlog']);
      expect(i.pendingSince, isNull);
    });

    test('switched back on by the user: resume from the head (no replay of the off period)', () async {
      final a = inbox();
      await a.init();
      await a.onLiveNotify('n.1', null);
      await a.dispose();
      final b = inbox();
      await b.init(owesNothing: true);
      expect(b.resumeCursor, isNull);
      expect(b.pendingSince, isNull);
    });
  });

  test('alerts from another radio: ids seen before are forgotten (ids are per radio)', () async {
    final i = inbox();
    await i.init();
    await i.onLive('r.1');
    expect(await i.handle(NotifyFrame.fromJson(frame('dm:5', radio: 'aa')), live: true), isTrue);
    expect(await i.handle(NotifyFrame.fromJson(frame('dm:5', radio: 'aa')), live: true), isFalse);
    // a null radio (full-mode live frame) does not count as a change
    expect(await i.handle(NotifyFrame.fromJson(frame('dm:5')), live: true), isFalse);
    expect(await i.handle(NotifyFrame.fromJson(frame('dm:5', radio: 'bb')), live: true), isTrue);
    // back to the first radio, after a restart of the service
    final j = inbox();
    await j.init();
    expect(await j.handle(NotifyFrame.fromJson(frame('dm:5', radio: 'aa')), live: true), isTrue);
    expect(await j.handle(NotifyFrame.fromJson(frame('dm:6', radio: 'aa')), live: true), isTrue);
    await store.prune('s1', 1);
    expect(await j.handle(NotifyFrame.fromJson(frame('dm:7', radio: 'aa')), live: true), isTrue);
  });

  test('an alert is recorded only after it was posted: a failed post shows it again later', () async {
    var fail = true;
    final i = track(NotifyInbox(
      serverId: 's1',
      store: store,
      saveDelay: Duration.zero,
      fetch: (since) async => page(const [], cursor: since),
      post: (f, {required live}) async {
        if (fail) throw StateError('killed');
        posted.add(f.message);
      },
    ));
    await i.init();
    await expectLater(i.handle(NotifyFrame.fromJson(frame('dm:1')), live: true), throwsStateError);
    fail = false;
    expect(await i.handle(NotifyFrame.fromJson(frame('dm:1')), live: false), isTrue);
    expect(posted, ['dm:1']);
  });

  test('the same alert from the socket and a catch-up at once is shown once', () async {
    final i = inbox();
    await i.init();
    final r = await Future.wait([
      i.handle(NotifyFrame.fromJson(frame('dm:2')), live: true),
      i.handle(NotifyFrame.fromJson(frame('dm:2')), live: false),
    ]);
    expect(r, [true, false]);
    expect(posted, ['dm:2']);
  });

  test('the first radio marker (upgrade from beta.2) forgets nothing', () async {
    final i = inbox();
    await i.init();
    expect(await i.handle(NotifyFrame.fromJson(frame('dm:3')), live: true), isTrue);
    // the same alert replayed, now with the radio key
    expect(await i.handle(NotifyFrame.fromJson(frame('dm:3', radio: 'aa')), live: false), isFalse);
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
