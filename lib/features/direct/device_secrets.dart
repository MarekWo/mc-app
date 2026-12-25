import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Channel keys (and later passwords) of a radio, in the platform's secure
/// storage. Never in the database, the config or a log.
abstract interface class DeviceSecretStore {
  Future<void> writeChannelKey(String radio, String channelId, String keyHex);
  Future<String?> channelKey(String radio, String channelId);
  Future<void> deleteChannelKey(String radio, String channelId);

  /// The radio was removed from the app.
  Future<void> deleteRadio(String radio);
}

class SecureDeviceSecretStore implements DeviceSecretStore {
  SecureDeviceSecretStore([FlutterSecureStorage? storage]) : _s = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  static String _prefix(String radio) => 'device.$radio.';
  static String _key(String radio, String channelId) => '${_prefix(radio)}channel.$channelId';

  @override
  Future<void> writeChannelKey(String radio, String channelId, String keyHex) =>
      _s.write(key: _key(radio, channelId), value: keyHex);
  @override
  Future<String?> channelKey(String radio, String channelId) => _s.read(key: _key(radio, channelId));
  @override
  Future<void> deleteChannelKey(String radio, String channelId) => _s.delete(key: _key(radio, channelId));
  @override
  Future<void> deleteRadio(String radio) async {
    for (final k in (await _s.readAll()).keys) {
      if (k.startsWith(_prefix(radio))) await _s.delete(key: k);
    }
  }
}

/// For tests.
class MemoryDeviceSecretStore implements DeviceSecretStore {
  final keys = <(String, String), String>{};

  @override
  Future<void> writeChannelKey(String radio, String channelId, String keyHex) async =>
      keys[(radio, channelId)] = keyHex;
  @override
  Future<String?> channelKey(String radio, String channelId) async => keys[(radio, channelId)];
  @override
  Future<void> deleteChannelKey(String radio, String channelId) async => keys.remove((radio, channelId));
  @override
  Future<void> deleteRadio(String radio) async => keys.removeWhere((k, _) => k.$1 == radio);
}
