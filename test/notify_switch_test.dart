import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/features/notifications/notify_switch.dart';

void main() {
  test('off then on quickly: one write at a time, the last position is stored (4.4 race)', () async {
    final server = <bool>[];
    final pending = <Completer<void>>[];
    final w = LatestValueWriter((v) {
      final c = Completer<void>();
      pending.add(c);
      return c.future.then((_) => server.add(v));
    }, retryDelays: const []);
    final a = w.set(false);
    final b = w.set(true); // while "false" is still in flight
    await Future<void>.delayed(Duration.zero);
    expect(pending.length, 1); // never two at once
    pending.first.complete();
    await Future<void>.delayed(Duration.zero);
    expect(pending.length, 2);
    pending.last.complete();
    await Future.wait([a, b]);
    expect(server, [false, true]);
    expect(server.last, w.wanted);
  });

  test('a burst writes only the first and the last value', () async {
    final server = <bool>[];
    final gate = Completer<void>();
    var first = true;
    final w = LatestValueWriter((v) async {
      if (first) {
        first = false;
        await gate.future;
      }
      server.add(v);
    }, retryDelays: const []);
    final f = w.set(true);
    w.set(false);
    w.set(true);
    w.set(false);
    gate.complete();
    await f;
    await Future<void>.delayed(Duration.zero);
    expect(server, [true, false]);
  });

  test('a failed write is retried, then given up (a later set writes again)', () async {
    var calls = 0;
    final w = LatestValueWriter((v) async {
      calls++;
      throw StateError('offline');
    }, retryDelays: const [Duration(milliseconds: 1)]);
    await w.set(true);
    expect(calls, 2);
    await w.set(true);
    expect(calls, 4);
  });

  test('the service turns the server switch on when it finds it off', () async {
    final writes = <bool>[];
    expect(await ensureServerSwitchOn(read: () async => false, write: (v) async => writes.add(v)), isTrue);
    expect(writes, [true]);
    expect(await ensureServerSwitchOn(read: () async => true, write: (v) async => writes.add(v)), isFalse);
    expect(writes, [true]);
  });

  test('a re-paired server is written to its new endpoint (the writer takes the newest write)', () async {
    final to = <String>[];
    await NotifySwitches.of('server-x-1234', (v) async => to.add('old')).set(true);
    await NotifySwitches.of('server-x-1234', (v) async => to.add('new')).set(false);
    expect(to, ['old', 'new']);
  });
}
