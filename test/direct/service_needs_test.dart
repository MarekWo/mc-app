import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/notifications/service_control.dart';
import 'package:mc_app/features/notifications/service_link.dart';
import 'package:mc_app/features/servers/server_config.dart';

class _Slow implements ServiceLink {
  _Slow(this.id);
  @override
  final String id;
  final stopped = Completer<void>();
  bool started = false;
  @override
  void start() => started = true;
  @override
  Future<void> stop() => stopped.future;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  test('a link is held until it is closed, also when the service ends meanwhile', () async {
    final closed = <String>[];
    final links = ServiceLinks(onClosed: (l) => closed.add(l.id));
    final a = _Slow('a'), b = _Slow('b'), late_ = _Slow('late');
    links
      ..add(a)
      ..add(b);
    unawaited(links.close('a'));
    expect((links['a'], links.holds('a')), (null, true));
    // The service ends while "a" is still closing.
    var ended = false;
    unawaited(links.closeAll().then((_) => ended = true));
    b.stopped.complete();
    await pumpEventQueue();
    expect((closed, ended), (closed, false));
    expect(closed, ['b']);
    // A reload under way comes with one more: never started, closed as well.
    links.add(late_);
    a.stopped.complete();
    await pumpEventQueue();
    expect((ended, late_.started), (false, false));
    late_.stopped.complete();
    await pumpEventQueue();
    expect(ended, isTrue);
    expect(closed, ['b', 'a', 'late']);
    expect(links.holds('a'), isFalse);
    await links.close('unknown');
  });


  const server = ServerConfig(id: 's', name: 'S', baseUrl: 'https://x.example');
  final device = DeviceConfig(publicKey: 'ab' * 32, name: 'R', addresses: const [BleAddress('X')], connect: true);
  String needs(AppConfig c) => serviceNeedsOf(c).types;

  test('muting is kept, and lets no link go (B15)', () {
    final c = AppConfig(servers: [server.copyWith(muted: true)], devices: [device.copyWith(muted: true)], notificationsEnabled: true);
    final back = AppConfig.fromJson((jsonDecode(jsonEncode(c.toJson())) as Map).cast<String, Object?>());
    expect(back.mutedIds, {'s', device.id});
    expect(needs(back), 'device+servers');
    // A config of an older build, and other changes of the entry.
    expect(AppConfig.fromJson(AppConfig(servers: const [server], devices: [device]).toJson()).mutedIds, isEmpty);
    expect(back.servers.single.copyWith(name: 'X', authRevoked: true).muted, isTrue);
    expect(DeviceConfig.put(back.devices, device).single.muted, isTrue);
  });

  test('servers need the service only with notifications on', () {
    expect(needs(const AppConfig(servers: [server])), '');
    expect(needs(const AppConfig(servers: [server], notificationsEnabled: true)), 'servers');
    expect(needs(AppConfig(servers: [server.copyWith(authRevoked: true)], notificationsEnabled: true)), '');
  });
  test('a connected radio needs it always, next to the servers or alone', () {
    expect(needs(AppConfig(devices: [device])), 'device');
    expect(needs(AppConfig(servers: const [server], devices: [device], notificationsEnabled: true)), 'device+servers');
    expect(needs(AppConfig(devices: [device.copyWith(connect: false)])), '');
  });
}
