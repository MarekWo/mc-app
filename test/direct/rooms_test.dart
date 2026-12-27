// Rooms over a radio of the phone's own: login, posts, what the room sends
// again, and logins the app makes by itself, through the app's MeshBackend.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/db/radio_db.dart' show SessionRow;
import 'package:mc_app/features/direct/engine/radio_engine.dart' show EngineLink;
import 'package:mc_protocol/mc_protocol.dart' show Cmd, PathLen, Push, RadioContact, bytesEqual, regionKey;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';
import 'mesh_questions_test.dart' show failsWith;

final hill = 'c3' * 32, lake = 'd4' * 32;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late SimRoom room;
  late Phone phone;
  late LogLines log;

  RadioContact contact(String key, String name, {int lastMod = 100}) =>
      RadioContact(publicKey: key, name: name, type: 3, lastMod: lastMod, outPathLen: const PathLen(0, 1));

  setUp(() async {
    room = SimRoom(hill, password: 'adminpass', guestPassword: 'roompass');
    radio = newRadio()
      ..addContact(contact(hill, 'Hill'))
      ..addNode(room);
    phone = Phone(radio);
    Log.sink = log = LogLines();
    phone.startService();
    await phone.openApp();
    await phone.live();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
    expect(log.lines.join('\n'), isNot(contains('pass')));
  });

  final chat = 'd:$hill';
  Future<RoomInfo> info() => phone.app.room(hill);
  Future<SessionRow?> session() => phone.backend.db.session(hill);
  Future<void> pause([int ms = 80]) => Future<void>.delayed(Duration(milliseconds: ms));

  /// Until the engine has done something no stream tells.
  Future<void> eventually(Future<bool> Function() ok) async {
    for (var i = 0; i < 300; i++) {
      if (await ok()) return;
      await pause(10);
    }
    fail('did not happen in 3 s');
  }

  Future<void> logins(int n) => until(() => radio.logins.length == n);

  /// The room does not answer; the phone gives up.
  Future<void> silence(Future<Object?> login, int n) async {
    final failed = expectLater(login, failsWith('radio_timeout'));
    await logins(n);
    await pause();
    phone.later(const Duration(seconds: 17));
    await failed;
  }

  group('login', () {
    test('the role, the password only where it was asked for', () async {
      var r = (await phone.app.rooms()).single;
      expect((r.name, r.conversationId, r.loggedIn, r.canPost, r.hasPassword, r.autoLogin), ('Hill', chat, false, false, false, false));
      expect(await phone.app.loginRoom(hill, 'roompass'), isTrue);
      r = (await phone.app.rooms()).single;
      expect((r.loggedIn, r.role, r.canPost, r.stale, r.hasPassword), (true, 'read_write', true, false, false));
      expect(await phone.app.loginRoom(hill, 'adminpass', save: true), isTrue);
      r = await info();
      expect((r.role, r.hasPassword, r.autoLogin), ('admin', true, false));
      await phone.app.loginRoom(hill, null);
      expect([for (final l in radio.logins) l.$2], ['roompass', 'adminpass', 'adminpass']);
    });

    test('without a password the room looks for us on its list', () async {
      room.acl = 1;
      await phone.app.loginRoom(hill, null);
      expect(radio.logins.single.$2, '');
      expect((await info()).role, 'read_only');
    });

    test('a wrong password gets no answer: nothing is saved', () async {
      await silence(phone.app.loginRoom(hill, 'wrongpass', save: true), 1);
      final r = await info();
      expect((r.loggedIn, r.hasPassword), (false, false));
    });

    test('a room open to guests takes any password: it is not saved', () async {
      room.allowReadOnly = true;
      expect(await phone.app.loginRoom(hill, 'wrongpass', save: true), isFalse);
      final r = await info();
      expect((r.role, r.canPost, r.hasPassword), ('guest', false, false));
    });

    test('a late answer may be for the password before: the second is not saved', () async {
      room.silent = true;
      await silence(phone.app.loginRoom(hill, 'firstpass'), 1);
      final second = phone.app.loginRoom(hill, 'otherpass', save: true);
      await logins(2);
      await pause();
      radio.loggedIn(room..acl = 2);
      expect(await second, isFalse);
      expect((await info()).hasPassword, isFalse);
      // Long after, there is no doubt any more.
      phone.later(const Duration(minutes: 5));
      room.silent = false;
      expect(await phone.app.loginRoom(hill, 'roompass', save: true), isTrue);
      expect((await info()).hasPassword, isTrue);
    });

    test('an answer after the time was up lets us in all the same', () async {
      room.silent = true;
      await silence(phone.app.loginRoom(hill, 'roompass'), 1);
      radio.loggedIn(room..acl = 2);
      await eventually(() async => (await info()).loggedIn);
      // Not after a logout.
      await silence(phone.app.loginRoom(hill, 'roompass'), 2);
      await phone.app.logoutRoom(hill);
      radio.loggedIn(room);
      await pause();
      expect((await info()).loggedIn, isFalse);
    });

    test('refused, not on the radio, not a room, no link', () async {
      room.silent = true;
      final op = expectLater(phone.app.loginRoom(hill, 'x'), failsWith('login_refused'));
      await logins(1);
      await pause();
      radio.push([Push.loginFail, 0, for (var i = 0; i < 6; i++) 0xC3]);
      await op;
      await expectLater(phone.app.loginRoom(alice, 'x'), failsWith('not_known'));
      radio.contacts.remove(hill);
      await expectLater(phone.app.loginRoom(hill, 'x'), failsWith('not_on_device'));
      radio
        ..reachable = false
        ..dropLink();
      await expectLater(phone.app.loginRoom(hill, 'x'), failsWith('radio_offline'));
    });

    test('the radio\'s clock is behind the last post: it is set, or the room would drop the login', () async {
      await phone.app.loginRoom(hill, 'roompass');
      await phone.app.send(chat, 'hello');
      await phone.messages(chat, (m) => m.any((x) => x.deliveryStatus == 'delivered'));
      final now = radio.clock;
      radio.clock = () => now() - 20;
      await phone.app.loginRoom(hill, 'roompass');
      expect(radio.commands, contains(Cmd.setDeviceTime));
    });
  });

  test('two passwords without an answer: the second one is in doubt also when tried again', () async {
    room.silent = true;
    await silence(phone.app.loginRoom(hill, 'firstpass'), 1);
    await silence(phone.app.loginRoom(hill, 'otherpass'), 2);
    final again = phone.app.loginRoom(hill, 'otherpass', save: true);
    await logins(3);
    await pause();
    radio.loggedIn(room..acl = 2);
    expect(await again, isFalse);
    expect((await info()).hasPassword, isFalse);
  });

  group('logout', () {
    test('a password sent before it still casts doubt on the next', () async {
      room.silent = true;
      final first = expectLater(phone.app.loginRoom(hill, 'firstpass'), failsWith('cancelled'));
      await logins(1);
      await phone.app.logoutRoom(hill);
      await first;
      final second = phone.app.loginRoom(hill, 'otherpass', save: true);
      await logins(2);
      await pause();
      radio.loggedIn(room..acl = 2);
      expect(await second, isFalse);
    });

    test('at the same moment as a login: the logout wins', () async {
      final login = phone.app.loginRoom(hill, 'roompass').then((_) {}, onError: (_) {});
      await phone.app.logoutRoom(hill);
      await login;
      await pause();
      expect((await info()).loggedIn, isFalse);
    });

    test('ends the session and the logins by itself; the password stays', () async {
      await phone.app.loginRoom(hill, 'roompass', save: true);
      await phone.app.updateRoom(hill, autoLogin: true);
      await phone.app.logoutRoom(hill);
      final r = await info();
      expect((r.loggedIn, r.canPost, r.autoLogin, r.hasPassword), (false, false, false, true));
      expect(radio.logouts, [hill]);
    });

    test('ends a login under way; works without the radio', () async {
      room.silent = true;
      final login = expectLater(phone.app.loginRoom(hill, 'roompass'), failsWith('cancelled'));
      await logins(1);
      await phone.app.logoutRoom(hill);
      await login;
      radio.loggedIn(room..acl = 2);
      await pause();
      expect((await info()).loggedIn, isFalse);
      room.silent = false;
      await phone.app.loginRoom(hill, 'roompass');
      radio
        ..reachable = false
        ..dropLink();
      await phone.app.logoutRoom(hill);
      expect((await info()).loggedIn, isFalse);
    });
  });

  group('posts', () {
    Future<List<ChatMessage>> delivered(int n) =>
        phone.messages(chat, (m) => m.where((x) => x.deliveryStatus == 'delivered').length == n);

    test('need a login that may write', () async {
      await phone.app.send(chat, 'hello');
      expect((await phone.outgoing(chat, OutgoingState.failed)).error, 'login_required');
      room.allowReadOnly = true;
      await phone.app.loginRoom(hill, 'x');
      await phone.app.retryOutgoing((await phone.outgoing(chat, OutgoingState.failed)).clientId);
      await eventually(() async => (await phone.outgoing(chat, OutgoingState.failed)).error == 'read_only');
      expect(radio.sent, isEmpty);
    });

    test('never earlier than the login by a radio whose clock is ahead', () async {
      final now = radio.clock;
      radio.clock = () => now() + 500;
      await phone.app.loginRoom(hill, 'roompass');
      await phone.app.send(chat, 'hello 1');
      await phone.app.send(chat, 'hello 2');
      await delivered(2);
      expect(room.posts, ['hello 1', 'hello 2']);
      expect(radio.sent[0].timestamp, greaterThan(now() + 499));
      expect(radio.sent[1].timestamp, greaterThan(radio.sent[0].timestamp));
    });

    test('one after another: a later one would close the door on the one before', () async {
      await phone.app.loginRoom(hill, 'roompass');
      room.silent = true;
      await phone.app.send(chat, 'hello 1');
      await until(() => radio.sent.length == 1);
      await phone.app.send(chat, 'hello 2');
      await phone.app.send('d:$alice', 'hello Alice'); // others do not wait
      await until(() => radio.sent.any((s) => s.recipient == alice));
      await pause();
      expect(radio.sent.where((s) => s.recipient == hill), hasLength(1));
      room.silent = false;
      phone.later(const Duration(seconds: 40));
      phone.later(const Duration(seconds: 5));
      await delivered(2);
      expect(room.posts, ['hello 1', 'hello 2']);
    });

    test('a login whose answer was lost: posts after it are later, and a late answer leaves them alone', () async {
      await phone.app.loginRoom(hill, 'roompass');
      final now = radio.clock;
      radio.clock = () => now() + 500;
      radio.lose = (f) => f[0] == Push.loginSuccess;
      await silence(phone.app.loginRoom(hill, 'roompass'), 2);
      radio.lose = (f) => f[0] == Push.sendConfirmed;
      await phone.app.send(chat, 'hello');
      await until(() => room.posts.isNotEmpty);
      await phone.messages(chat, (m) => m.any((x) => x.deliveryStatus == 'pending'));
      radio.loggedIn(room);
      await pause();
      radio
        ..lose = null
        ..confirm(radio.sent.last.ack);
      await delivered(1);
      expect(log.lines.any((l) => l.contains('late_reply')), isFalse);
      expect(room.posts, ['hello']);
    });

    test('a login ends the tries of an earlier post, which the room would drop', () async {
      await phone.app.loginRoom(hill, 'roompass');
      room.silent = true;
      await phone.app.send(chat, 'hello');
      await phone.messages(chat, (m) => m.any((x) => x.deliveryStatus == 'pending'));
      room.silent = false;
      await phone.app.loginRoom(hill, 'roompass');
      await phone.messages(chat, (m) => m.any((x) => x.deliveryStatus == 'failed'));
    });
  });

  test('the room was restarted and forgot us: a post nobody answers says so, and login by itself mends it', () async {
    await phone.app.setDmRetry({DmRetryField.directMaxRetries: 0});
    await phone.app.loginRoom(hill, 'roompass', save: true);
    room.acl = null;
    await phone.app.send(chat, 'hello');
    await phone.messages(chat, (m) => m.any((x) => x.deliveryStatus == 'pending'));
    for (var i = 0; i < 10 && !(await info()).stale; i++) {
      phone.later(const Duration(seconds: 65));
      await pause();
    }
    expect((await info()).stale, isTrue);
    expect(radio.logins, hasLength(1));
    await phone.app.updateRoom(hill, autoLogin: true);
    phone.later(const Duration(seconds: 1));
    await eventually(() async => !(await info()).stale);
    expect(radio.logins, hasLength(2));
  });

  test('no answer says nothing of the login when the link was away, or the room was heard', () async {
    await phone.app.setDmRetry({DmRetryField.directMaxRetries: 0});
    Future<void> unanswered(Future<void> Function() meanwhile) async {
      final sent = radio.sent.length;
      radio.lose = (f) => f[0] == Push.sendConfirmed;
      await phone.app.send(chat, 'hello $sent');
      await until(() => radio.sent.length == sent + 1);
      await pause();
      phone.later(const Duration(seconds: 2));
      await meanwhile();
      Future<String?> status() async =>
          (await phone.messages(chat, (m) => m.isNotEmpty)).lastWhere((m) => m.own).deliveryStatus;
      for (var i = 0; i < 20 && await status() != 'failed'; i++) {
        phone.later(const Duration(seconds: 65));
        await pause();
      }
      expect(await status(), 'failed');
      phone.later(const Duration(seconds: 5)); // and the wait for a late answer
      await pause();
      expect((await info()).stale, isFalse);
    }

    await phone.app.loginRoom(hill, 'roompass');
    await unanswered(() async {
      radio.receiveDirect(hill, 'hello', author: alice);
      await pause();
    });
    radio.upFor = const Duration(days: 1);
    await unanswered(() async {
      radio.dropLink();
      await until(() => phone.service!.engine.link != EngineLink.live);
      await phone.serviceLive();
    });
  });

  group('what the room sends', () {
    test('one alert for all the old posts after a login, one for each new one', () async {
      final now = radio.clock();
      await phone.app.loginRoom(hill, 'roompass');
      for (var i = 0; i < 3; i++) {
        radio.receiveDirect(hill, 'hello old $i', author: alice, senderTs: now - 1000 + i);
      }
      await phone.messages(chat, (m) => m.length == 3);
      radio.receiveDirect(hill, 'hello new', author: alice, senderTs: now + 1);
      radio.receiveDirect(hill, 'hello newer', author: alice, senderTs: now + 2);
      await phone.messages(chat, (m) => m.length == 5);
      await until(() => phone.alerts.length >= 3);
      await pause();
      expect([for (final a in phone.alerts) a.$1.preview], ['hello old 0', 'hello new', 'hello newer']);
      // The next login may bring more.
      await phone.app.loginRoom(hill, 'roompass');
      radio.receiveDirect(hill, 'hello older', author: alice, senderTs: now - 2000);
      await until(() => phone.alerts.length == 4);
    });

    test('an old post is shown at the time it was written, by a room whose clock is off', () async {
      final now = radio.clock();
      room.clock = () => radio.clock() - 5000;
      await phone.app.loginRoom(hill, 'roompass');
      radio
        ..receiveDirect(hill, 'hello old', author: alice, senderTs: now - 5000 - 3600)
        ..receiveDirect(hill, 'hello new', author: alice, senderTs: now - 5000);
      final m = await phone.messages(chat, (m) => m.length == 2);
      expect(texts(m), ['hello old', 'hello new']);
      expect(m.first.ts, closeTo(now - 3600, 3));
      expect(m.last.ts, closeTo(now, 3));
    });

    test('long after the login an old date says nothing: every post alerts', () async {
      final now = radio.clock();
      await phone.app.loginRoom(hill, 'roompass');
      phone.later(const Duration(minutes: 20));
      for (var i = 0; i < 2; i++) {
        radio.receiveDirect(hill, 'hello $i', author: alice, senderTs: now - 100000 + i);
      }
      await until(() => phone.alerts.length == 2);
    });

    test('muted: no alert', () async {
      expect((await phone.app.updateRoom(hill, muted: true)).muted, isTrue);
      radio.receiveDirect(hill, 'hello', author: alice);
      await phone.messages(chat, (m) => m.length == 1);
      await pause();
      expect(phone.alerts, isEmpty);
    });
  });

  group('by itself', () {
    Future<void> auto() async {
      await phone.app.loginRoom(hill, 'roompass', save: true);
      await phone.app.updateRoom(hill, autoLogin: true);
    }

    test('a lost link of the phone is no reason; a restart of the radio is', () async {
      await auto();
      phone.later(const Duration(minutes: 11));
      radio
        ..upFor = const Duration(hours: 1)
        ..dropLink();
      await until(() => phone.service!.engine.link != EngineLink.live);
      await phone.serviceLive();
      await pause(150);
      expect(radio.logins, hasLength(1));
      expect((await info()).stale, isFalse);
      radio.reboot();
      await logins(2);
      await eventually(() async => !(await info()).stale);
    });

    test('without the switch it only says so; a post from the room clears it', () async {
      await phone.app.loginRoom(hill, 'roompass', save: true);
      phone.later(const Duration(minutes: 11));
      radio.reboot();
      await eventually(() async => (await info()).stale);
      expect((await info()).canPost, isTrue);
      radio.receiveDirect(hill, 'hello', author: alice);
      await eventually(() async => !(await info()).stale);
      expect(radio.logins, hasLength(1));
    });

    test('a room silent for half a day; not one that speaks', () async {
      await auto();
      radio.upFor = const Duration(days: 3);
      phone.later(const Duration(hours: 11));
      await pause();
      radio.receiveDirect(hill, 'hello', author: alice);
      await phone.messages(chat, (m) => m.length == 1);
      final heard = (await session())!.heardAt!;
      expect(heard - (await session())!.loginAt!, greaterThan(10 * 3600));
      phone.later(const Duration(hours: 11));
      await pause(150);
      expect(radio.logins, hasLength(1));
      phone.later(const Duration(hours: 2));
      await logins(2);
    });

    test('one room in ten minutes; one that does not answer waits longer and longer', () async {
      final other = SimRoom(lake, guestPassword: 'lakepass');
      radio
        ..addContact(contact(lake, 'Lake', lastMod: 200))
        ..addNode(other);
      await phone.app.refresh();
      for (final k in [hill, lake]) {
        await phone.app.updateRoom(k, password: 'lakepass', autoLogin: true);
      }
      phone.later(const Duration(seconds: 1));
      await logins(1);
      await pause();
      phone.later(const Duration(seconds: 17));
      await eventually(() async => log.lines.any((l) => l.contains('auto_login_failed')) || (await phone.app.room(lake)).loggedIn);
      phone.later(const Duration(minutes: 5));
      await pause();
      expect(radio.logins, hasLength(1));
      phone.later(const Duration(minutes: 6));
      await logins(2);
      await eventually(() async => (await phone.app.room(lake)).loggedIn);
      expect({for (final l in radio.logins) l.$1}, {hill, lake});
    });

    test('a new password or a login by hand ends the long wait', () async {
      await phone.app.updateRoom(hill, password: 'badpass', autoLogin: true);
      phone.later(const Duration(seconds: 1));
      await logins(1);
      await pause();
      phone.later(const Duration(seconds: 17));
      await until(() => log.lines.any((l) => l.contains('auto_login_failed')));
      phone.later(const Duration(minutes: 11)); // over the ten minutes, not the twenty
      await pause();
      expect(radio.logins, hasLength(1));
      await phone.app.updateRoom(hill, password: 'roompass');
      phone.later(const Duration(seconds: 1));
      await logins(2);
      await eventually(() async => (await info()).loggedIn);
    });

    test('no saved password, no login; forgetting it switches it off', () async {
      await phone.app.updateRoom(hill, autoLogin: true);
      phone.later(const Duration(seconds: 1));
      await pause();
      expect(radio.logins, isEmpty);
      await phone.app.updateRoom(hill, password: 'roompass');
      expect((await info()).autoLogin, isTrue);
      final r = await phone.app.updateRoom(hill, password: '');
      expect((r.hasPassword, r.autoLogin), (false, false));
    });
  });

  test('a login does not go out in the region of a channel', () async {
    await phone.app.addRegion('pl');
    await phone.app.setChannelRegion(testChannel, 'pl');
    await phone.app.send(testChannel, 'hello');
    await phone.app.loginRoom(hill, 'roompass');
    await until(() => radio.sent.isNotEmpty);
    expect(bytesEqual(radio.sent.single.scope!, regionKey('pl')), isTrue);
    expect(radio.logins.single.$3, isNull);
  });

  test('a deleted room takes its login and password with it', () async {
    await phone.app.loginRoom(hill, 'roompass', save: true);
    await phone.app.deleteContact(hill, 'all');
    expect(await session(), isNull);
    expect(phone.secrets.nodes, isEmpty);
    expect(await phone.app.rooms(), isEmpty);
  });
}
