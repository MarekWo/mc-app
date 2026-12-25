import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/notifications/service_control.dart';
import 'package:mc_app/features/servers/server_config.dart';

void main() {
  const server = ServerConfig(id: 's', name: 'S', baseUrl: 'https://x.example');
  final device = DeviceConfig(publicKey: 'ab' * 32, name: 'R', addresses: const [BleAddress('X')], connect: true);
  String needs(AppConfig c, {bool built = true}) => serviceNeedsOf(c, directBuilt: built).types;

  test('servers need the service only with notifications on', () {
    expect(needs(const AppConfig(servers: [server])), '');
    expect(needs(const AppConfig(servers: [server], notificationsEnabled: true)), 'servers');
    expect(needs(AppConfig(servers: [server.copyWith(authRevoked: true)], notificationsEnabled: true)), '');
  });
  test('a connected radio needs it always, next to the servers or alone', () {
    expect(needs(AppConfig(devices: [device], directMode: true)), 'device');
    expect(needs(AppConfig(servers: const [server], devices: [device], directMode: true, notificationsEnabled: true)), 'device+servers');
    expect(needs(AppConfig(devices: [device.copyWith(connect: false)], directMode: true)), '');
  });
  test('never in the published build, nor with the hidden switch off', () {
    expect(needs(AppConfig(devices: [device], directMode: true), built: false), '');
    expect(needs(AppConfig(devices: [device])), '');
  });
}
