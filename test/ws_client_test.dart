import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/features/realtime/ws_client.dart';

/// A scripted socket.
class FakeConn implements WsConnection {
  final _in = StreamController<dynamic>();
  final sent = <Map<String, dynamic>>[];
  int? _code;
  bool closed = false;

  /// close() never completes (the peer never answers the close frame).
  bool hangOnClose = false;

  @override
  Stream<dynamic> get stream => _in.stream;

  @override
  void add(String data) => sent.add((jsonDecode(data) as Map).cast<String, dynamic>());

  @override
  Future<void> close([int? code, String? reason]) async {
    closed = true;
    _code ??= code;
    if (hangOnClose) return Completer<void>().future;
    await _in.close();
  }

  @override
  int? get closeCode => _code;
  @override
  String? get closeReason => null;

  void frame(Map<String, dynamic> f) => _in.add(jsonEncode(f));

  /// The server closes with [code].
  void serverClose(int? code) {
    _code = code;
    _in.close();
  }
}

class Recorder extends WsListener {
  final states = <WsState>[];
  final events = <String>[];
  final caughtUp = <String>[];
  final notifies = <Map<String, dynamic>>[];
  final lost = <int?>[];
  final catchUp = <int>[];
  final resyncs = <String>[];

  @override
  void onState(WsState state) => states.add(state);
  @override
  void onEvent(Map<String, dynamic> event, String cursor, {required bool replay}) =>
      events.add('$cursor${replay ? ' replay' : ''}');
  @override
  void onCaughtUp(String cursor) => caughtUp.add(cursor);
  @override
  void onNotify(Map<String, dynamic> notify) => notifies.add(notify);
  @override
  void onLinkLost({required int? code}) => lost.add(code);
  @override
  void onCatchUpNeeded(int code) => catchUp.add(code);
  @override
  void onResync(String cursor, String? reason, String? radio) => resyncs.add(cursor);
}

/// Random that always gives 0.5: no jitter (factor 1.0).
class _Mid implements Random {
  @override
  double nextDouble() => 0.5;
  @override
  int nextInt(int max) => max ~/ 2;
  @override
  bool nextBool() => true;
}

void main() {
  late List<FakeConn> conns;
  late List<Map<String, String>> handshakes;
  late Recorder rec;
  late bool failConnect;
  String? cursor;

  WsClient build(FakeAsync fa) {
    conns = [];
    handshakes = [];
    rec = Recorder();
    failConnect = false;
    cursor = 'r.5';
    return WsClient(
      uri: Uri.parse('wss://example.test/api/v1/ws'),
      headers: {'X-MC-Token': 'tok'},
      token: 'tok',
      cursor: () => cursor,
      listener: rec,
      random: _Mid(),
      wallClock: () => DateTime.fromMillisecondsSinceEpoch(0).add(fa.elapsed),
      monoMs: () => fa.elapsed.inMilliseconds,
      connector: (uri, headers) async {
        handshakes.add(headers);
        if (failConnect) throw StateError('refused');
        final c = FakeConn();
        conns.add(c);
        return c;
      },
    );
  }

  void goLive(FakeAsync fa, FakeConn c, {String cursor = 'r.6'}) {
    c.frame({'type': 'ready', 'role': 'owner', 'auth': 'on', 'ping_interval': 25, 'radio': 'aa'});
    fa.flushMicrotasks();
    c.frame({'type': 'caught_up', 'cursor': cursor});
    fa.flushMicrotasks();
  }

  test('stop() finishes even when the peer never answers the close (re-pair hang, 4.3)', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      goLive(fa, conns.single);
      conns.single.hangOnClose = true;
      var done = false;
      ws.stop().then((_) => done = true);
      fa.elapse(const Duration(seconds: 3));
      expect(done, isTrue);
    });
  });

  test('handshake: token header, auth frame, resume with the cursor, live', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      expect(handshakes.single['X-MC-Token'], 'tok');
      final c = conns.single;
      expect(c.sent.first, {'type': 'auth', 'token': 'tok'});
      c.frame({'type': 'ready', 'role': 'owner', 'radio': 'aa'});
      fa.flushMicrotasks();
      expect(c.sent[1], {'type': 'resume', 'cursor': 'r.5'});
      c.frame({'type': 'event', 'event': {'type': 'message.added', 'cursor': 'r.6'}});
      c.frame({'type': 'caught_up', 'cursor': 'r.6'});
      c.frame({'type': 'event', 'event': {'type': 'message.added', 'cursor': 'r.7'}});
      fa.flushMicrotasks();
      expect(ws.state, WsState.live);
      expect(rec.events, ['r.6 replay', 'r.7']);
      expect(rec.caughtUp, ['r.6']);
      expect(ws.lastCursor, 'r.7');
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('backoff 1, 2, 5, 10, 30, 60, 60 s while the server refuses', () {
    fakeAsync((fa) {
      final ws = build(fa);
      failConnect = true;
      ws.start();
      fa.flushMicrotasks();
      final times = <int>[];
      var last = handshakes.length;
      for (var s = 0; s < 400; s++) {
        fa.elapse(const Duration(seconds: 1));
        if (handshakes.length != last) {
          last = handshakes.length;
          times.add(fa.elapsed.inSeconds);
        }
      }
      // Attempt 1 at 0 s, then gaps of 1, 2, 5, 10, 30, 60, 60 ...
      final gaps = [for (var i = 1; i < times.length; i++) times[i] - times[i - 1]];
      expect(times.first, 1);
      expect(gaps.take(6), [2, 5, 10, 30, 60, 60]);
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('the network coming back connects at once, not after the backoff', () {
    fakeAsync((fa) {
      final ws = build(fa);
      failConnect = true;
      ws.start();
      fa.elapse(const Duration(seconds: 20)); // a few failures: next wait 10-30 s
      final before = handshakes.length;
      ws.setNetworkAvailable(false);
      fa.elapse(const Duration(seconds: 120));
      expect(handshakes.length, before, reason: 'no attempts without a network');
      failConnect = false;
      ws.setNetworkAvailable(true);
      fa.flushMicrotasks();
      expect(handshakes.length, before + 1);
      expect(ws.attempt, 1, reason: 'backoff reset');
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('silent link: no pong within 20 s after a ping -> dropped and reconnected', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      goLive(fa, conns.single);
      fa.elapse(const Duration(seconds: 61)); // ping sent at the tick after 60 s
      expect(conns.single.sent.last, {'type': 'ping'});
      fa.elapse(const Duration(seconds: 40)); // no pong
      expect(conns.first.closed, isTrue);
      expect(rec.lost, [null]);
      fa.elapse(const Duration(seconds: 2));
      expect(conns.length, 2, reason: 'reconnected after the first backoff step');
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('a pong keeps the link', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      final c = conns.single;
      goLive(fa, c);
      for (var i = 0; i < 5; i++) {
        fa.elapse(const Duration(seconds: 61));
        c.frame({'type': 'pong'});
        fa.flushMicrotasks();
      }
      expect(c.closed, isFalse);
      expect(conns.length, 1);
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('close 4001: revoked, no more attempts', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      goLive(fa, conns.single);
      conns.single.serverClose(4001);
      fa.flushMicrotasks();
      fa.elapse(const Duration(minutes: 10));
      expect(ws.state, WsState.authRevoked);
      expect(conns.length, 1);
    });
  });

  test('close 4008/4009: catch-up requested and an immediate-ish reconnect', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      goLive(fa, conns.single);
      conns.single.serverClose(4008);
      fa.flushMicrotasks();
      expect(rec.catchUp, [4008]);
      fa.elapse(const Duration(seconds: 1));
      expect(conns.length, 2);
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('1006 / no close code after being live: link lost, retry', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      goLive(fa, conns.single);
      conns.single.serverClose(null);
      fa.flushMicrotasks();
      expect(rec.lost, [null]);
      expect(ws.state, WsState.waiting);
      fa.elapse(const Duration(seconds: 1));
      expect(conns.length, 2);
      // the new socket resumes from the caller's cursor
      cursor = 'r.9';
      conns.last.frame({'type': 'ready'});
      fa.flushMicrotasks();
      expect(conns.last.sent[1], {'type': 'resume', 'cursor': 'r.9'});
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('a handshake that never completes is abandoned after 30 s', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      // connected, but the server never sends ready
      fa.elapse(const Duration(seconds: 47));
      expect(conns.first.closed, isTrue);
      expect(conns.length, 2);
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('notify frames and resync_required reach the listener', () {
    fakeAsync((fa) {
      final ws = build(fa)..start();
      fa.flushMicrotasks();
      final c = conns.single;
      c.frame({'type': 'ready'});
      c.frame({'type': 'resync_required', 'cursor': 'h.1', 'reason': 'expired'});
      c.frame({'type': 'caught_up', 'cursor': 'h.1'});
      c.frame({'type': 'notify', 'notify': {'message': 'dm:1'}});
      fa.flushMicrotasks();
      expect(rec.resyncs, ['h.1']);
      expect(rec.notifies.single['message'], 'dm:1');
      ws.stop();
      fa.flushMicrotasks();
    });
  });

  test('jitter stays within +-20 %', () {
    final ws = WsClient(
      uri: Uri.parse('ws://x'),
      headers: const {},
      token: 't',
      cursor: () => null,
      listener: Recorder(),
      random: Random(1),
    );
    for (var a = 1; a < 10; a++) {
      final base = const [1, 2, 5, 10, 30, 60][min(a - 1, 5)] * 1000;
      final d = ws.backoffFor(a).inMilliseconds;
      expect(d, inInclusiveRange(base * 0.8, base * 1.2));
    }
  });
}
