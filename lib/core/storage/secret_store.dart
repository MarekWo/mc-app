import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/servers/server_config.dart';

/// Tokens and proxy passwords, in the platform's secure storage (Android
/// Keystore). Readable from the background service isolate too.
abstract interface class SecretStore {
  Future<ServerSecrets> read(String serverId);
  Future<void> write(String serverId, ServerSecrets secrets);
  Future<void> delete(String serverId);
}

class SecureSecretStore implements SecretStore {
  SecureSecretStore([FlutterSecureStorage? storage])
      : _s = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _s;

  static String _tokenKey(String id) => 'server.$id.token';
  static String _proxyKey(String id) => 'server.$id.proxyPassword';

  @override
  Future<ServerSecrets> read(String serverId) async => ServerSecrets(
        token: await _s.read(key: _tokenKey(serverId)),
        proxyPassword: await _s.read(key: _proxyKey(serverId)),
      );

  @override
  Future<void> write(String serverId, ServerSecrets secrets) async {
    Future<void> put(String key, String? v) async =>
        v == null || v.isEmpty ? _s.delete(key: key) : _s.write(key: key, value: v);
    await put(_tokenKey(serverId), secrets.token);
    await put(_proxyKey(serverId), secrets.proxyPassword);
  }

  @override
  Future<void> delete(String serverId) async {
    await _s.delete(key: _tokenKey(serverId));
    await _s.delete(key: _proxyKey(serverId));
  }
}

/// For tests.
class MemorySecretStore implements SecretStore {
  final Map<String, ServerSecrets> _m = {};

  @override
  Future<ServerSecrets> read(String serverId) async =>
      _m[serverId] ?? const ServerSecrets();

  @override
  Future<void> write(String serverId, ServerSecrets secrets) async =>
      _m[serverId] = secrets;

  @override
  Future<void> delete(String serverId) async => _m.remove(serverId);
}
