import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/outbox.dart';
import 'package:mc_app/features/sync/sync_source.dart';

import 'support/fake_server.dart';

DioException _err(int? status, [String? code, Map<String, List<String>>? headers]) {
  final ro = RequestOptions(path: '/x');
  return DioException(
    requestOptions: ro,
    type: status == null ? DioExceptionType.connectionError : DioExceptionType.badResponse,
    response: status == null
        ? null
        : Response<Object?>(
            requestOptions: ro,
            statusCode: status,
            data: code == null ? '<html>bad gateway</html>' : {'error': {'code': code, 'message': 'x'}},
            headers: Headers.fromMap(headers ?? const {}),
          ),
  );
}

/// Scripted answers of POST /messages, in order; a Map is a stored message.
class FakeWrites implements WriteSource {
  final answers = <Object>[];
  final calls = <(String conv, String text, String clientId, String? radio)>[];
  final resendCalls = <(String id, String clientId)>[];

  @override
  Future<Message> send(String conversationId, String text, String clientId, String? radio) async {
    calls.add((conversationId, text, clientId, radio));
    final a = answers.isEmpty ? _err(null) : answers.removeAt(0);
    if (a is Map<String, dynamic>) return Message.fromJson(a);
    throw a;
  }

  @override
  Future<Message> resend(String messageId, String clientId, String? radio) async {
    resendCalls.add((messageId, clientId));
    final a = answers.isEmpty ? _err(null) : answers.removeAt(0);
    if (a is Map<String, dynamic>) return Message.fromJson(a);
    throw a;
  }

  @override
  Future<Conversation> markRead(String conversationId, String messageId, String? radio) =>
      throw UnimplementedError();

  @override
  Future<Conversation> markReadAt(String conversationId, int ts, String? radio) => throw UnimplementedError();

  @override
  Future<MessagePage> olderMessages(String conversationId, String before, {int limit = 50}) =>
      throw UnimplementedError();

  @override
  Future<RadioLimits> limits() => throw UnimplementedError();
}

Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('classifySendError', () {
    test('no answer and proxy errors are repeated with the same id', () {
      expect(classifySendError(_err(null)), SendVerdict.repeat);
      expect(classifySendError(_err(502)), SendVerdict.repeat); // proxy, no v1 body
      expect(classifySendError(_err(504)), SendVerdict.repeat);
      expect(classifySendError(_err(409, 'send_in_progress')), SendVerdict.repeat);
      expect(classifySendError(_err(503, 'starting')), SendVerdict.repeat);
      expect(classifySendError(_err(409)), SendVerdict.repeat); // proxy-rewritten body
    });

    test('an answer that is OK but undecodable, or an unknown code after the radio, may be on air', () {
      expect(classifySendError(_err(201)), SendVerdict.unknown);
      expect(classifySendError(_err(500, 'internal_error')), SendVerdict.unknown);
      expect(classifySendError(_err(409, 'some_new_code')), SendVerdict.failed);
    });

    test('the radio not answering or refusing may be on air', () {
      expect(classifySendError(_err(504, 'radio_timeout')), SendVerdict.unknown);
      expect(classifySendError(_err(502, 'radio_rejected')), SendVerdict.unknown);
    });

    test('errors before the radio got it are surely not sent', () {
      for (final (s, c) in [
        (504, 'scope_timeout'),
        (409, 'radio_changed'),
        (409, 'login_required'),
        (409, 'read_only'),
        (409, 'client_id_reused'),
        (400, 'invalid_request'),
        (403, 'forbidden'),
        (404, 'not_found'),
        (503, 'not_connected'),
      ]) {
        expect(classifySendError(_err(s, c)), SendVerdict.failed, reason: c);
      }
    });

    test('410 is gone, 401 with a v1 code is a revoked token, a proxy 401 is not', () {
      expect(classifySendError(_err(410, 'message_deleted')), SendVerdict.gone);
      expect(classifySendError(_err(401, 'unauthorized')), SendVerdict.revoked);
      expect(classifySendError(_err(401)), SendVerdict.failed);
    });
  });

  group('Outbox', () {
    late DataDb db;
    late FakeWrites api;
    late Outbox outbox;
    var now = DateTime.utc(2026, 12, 5, 12);
    var ids = 0;

    setUp(() {
      db = DataDb.memory();
      api = FakeWrites();
      ids = 0;
      now = DateTime.utc(2026, 12, 5, 12);
      outbox = Outbox(
        db: db,
        api: api,
        radio: 'aa11',
        clock: () => now,
        newId: () => 'id${++ids}',
      );
    });
    tearDown(() async {
      outbox.dispose();
      await db.close();
    });

    Future<List<OutboxRow>> rows() async {
      // send() returns once the row is stored; let its first attempt finish.
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      return db.outboxRows();
    }

    test('a confirmed send replaces its outbox row with the stored message', () async {
      api.answers.add(msgJson('dm:5', 'd:bb22', 'hi', own: true, delivery: {
        'status': 'pending', 'attempt': 1, 'max_attempts': 4, 'path': null,
        'hash_size': 1, 'snr': null, 'route': null,
      }));
      await outbox.send('d:bb22', 'hi');
      await settle();
      expect(api.calls.single, ('d:bb22', 'hi', 'id1', 'aa11'));
      expect(await rows(), isEmpty);
      final m = await db.watchMessageRows('d:bb22').first;
      expect(m.single.id, 'dm:5');
      expect(m.single.deliveryStatus, 'pending');
    });

    test('a lost answer is repeated with the same id until it goes through', () {
      fakeAsync((fa) {
        api.answers.addAll([_err(null), _err(502), msgJson('cm:9', 'c:pub', 'x', own: true)]);
        outbox.send('c:pub', 'x');
        fa.flushMicrotasks();
        expect(api.calls.length, 1);
        fa.elapse(const Duration(seconds: 2));
        expect(api.calls.length, 2);
        fa.elapse(const Duration(seconds: 5));
        expect(api.calls.length, 3);
        expect(api.calls.map((c) => c.$3).toSet(), {'id1'});
        late List<OutboxRow> left;
        db.outboxRows().then((r) => left = r);
        fa.flushMicrotasks();
        expect(left, isEmpty);
      });
    });

    test('a send that gets no answer for a while stalls; retry keeps the id', () {
      fakeAsync((fa) {
        outbox.send('c:pub', 'x');
        fa.flushMicrotasks();
        now = now.add(const Duration(minutes: 3));
        fa.elapse(const Duration(seconds: 2));
        late List<OutboxRow> r;
        db.outboxRows().then((x) => r = x);
        fa.flushMicrotasks();
        expect(r.single.state, OutgoingState.stalled.name);
        final before = api.calls.length;
        fa.elapse(const Duration(minutes: 5));
        expect(api.calls.length, before, reason: 'no more tries by itself');

        api.answers.add(msgJson('cm:9', 'c:pub', 'x', own: true));
        outbox.retry('id1');
        fa.flushMicrotasks();
        expect(api.calls.last.$3, 'id1');
        db.outboxRows().then((x) => r = x);
        fa.flushMicrotasks();
        expect(r, isEmpty);
      });
    });

    test('radio_timeout waits for the user; sending again uses a new id', () async {
      api.answers.add(_err(504, 'radio_timeout'));
      await outbox.send('c:pub', 'x');
      await settle();
      var r = await rows();
      expect(r.single.state, OutgoingState.unknown.name);
      expect(r.single.error, 'radio_timeout');
      expect(api.calls.length, 1);

      api.answers.add(msgJson('cm:9', 'c:pub', 'x', own: true));
      await outbox.retry('id1');
      expect(api.calls.last.$3, 'id2');
      expect(await rows(), isEmpty);
    });

    test('surely not sent: failed with the reason, no repeat', () async {
      api.answers.add(_err(409, 'radio_changed'));
      await outbox.send('c:pub', 'x');
      await settle();
      final r = await rows();
      expect(r.single.state, OutgoingState.failed.name);
      expect(r.single.error, 'radio_changed');
    });

    test('410: the message was sent and is gone; the row goes', () async {
      api.answers.add(_err(410, 'message_deleted'));
      await outbox.send('c:pub', 'x');
      await settle();
      expect(await rows(), isEmpty);
    });

    test('revoked token stops the send and reports it', () async {
      var revoked = 0;
      final o = Outbox(db: db, api: api, radio: null, onRevoked: () => revoked++, newId: () => 'r1');
      api.answers.add(_err(401, 'unauthorized'));
      await o.send('c:pub', 'x');
      await settle();
      expect(revoked, 1);
      expect((await rows()).single.state, OutgoingState.stalled.name);
      o.dispose();
    });

    test('resume: fresh sends go on, old ones stall', () async {
      await db.putOutbox(OutboxRow(
          clientId: 'old', conversationId: 'c:pub', body: 'a',
          createdAt: now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
          state: 'sending', error: null));
      await db.putOutbox(OutboxRow(
          clientId: 'new', conversationId: 'c:pub', body: 'b',
          createdAt: now.subtract(const Duration(seconds: 30)).millisecondsSinceEpoch,
          state: 'sending', error: null));
      api.answers.add(msgJson('cm:9', 'c:pub', 'b', own: true));
      await outbox.resume();
      await Future<void>.delayed(Duration.zero);
      expect(api.calls.map((c) => c.$3), ['new']);
      final r = await rows();
      expect(r.single.clientId, 'old');
      expect(r.single.state, OutgoingState.stalled.name);
    });

    test('resend: one id, repeated only on a lost answer', () async {
      final o = Outbox(db: db, api: api, radio: 'aa11', newId: () => 'rs', backoff: const [Duration.zero]);
      api.answers.addAll([_err(null), msgJson('cm:9', 'c:pub', 'x', own: true)]);
      expect(await o.resend('cm:9'), isNull);
      expect(api.resendCalls, [('cm:9', 'rs'), ('cm:9', 'rs')]);
      api.answers.add(_err(409, 'not_resendable'));
      expect(await o.resend('cm:9'), 'not_resendable');
      o.dispose();
    });
  });

  test('SendLimits: the kind limit, capped by what the server accepts', () {
    const l = SendLimits(channelMax: 140, dmMax: 158, hardMax: 150);
    expect(l.forKind(ConversationKind.channel), 140);
    expect(l.forKind(ConversationKind.direct), 150);
    expect(l.forKind(ConversationKind.room), 150);
    expect(const SendLimits(hardMax: 200).forKind(ConversationKind.channel), 200);
    expect(const SendLimits().forKind(ConversationKind.direct), isNull);
    expect(SendLimits.fromJson(l.toJson()).channelMax, 140);
  });

  test('unawaited sends do not leak timers after dispose', () {
    fakeAsync((fa) {
      final db = DataDb.memory();
      final api = FakeWrites();
      final o = Outbox(db: db, api: api, radio: null);
      unawaited(o.send('c:pub', 'x'));
      fa.flushMicrotasks();
      o.dispose();
      fa.elapse(const Duration(minutes: 1));
      expect(api.calls.length, 1);
      db.close();
      fa.flushMicrotasks();
    });
  });
}
