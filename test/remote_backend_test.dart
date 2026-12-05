import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/remote_backend.dart';

import 'outbox_test.dart' show FakeWrites;
import 'support/fake_server.dart';

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('dispose finishes while a screen\'s subscription is paused (re-pair hang, 4.3)', () async {
    final backend = RemoteBackend(
      serverId: 's1',
      dataDir: Directory.systemTemp,
      source: FakeSyncSource(),
      writes: FakeWrites(),
      sink: _Sink(),
      lastRadio: 'aa11',
      openDb: (_, _, _) => DataDb.memory(),
    );
    await backend.start();
    final status = backend.watchStatus().listen((_) {});
    final convs = backend.watchConversations().listen((_) {});
    await Future<void>.delayed(Duration.zero);
    // Riverpod 3 pauses providers of screens that are not visible.
    status.pause();
    convs.pause();
    await backend.dispose().timeout(const Duration(seconds: 2));
  });
}
