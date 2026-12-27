import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Channel keys of a radio, passwords of nodes and of MQTT brokers, in the platform's
/// secure storage. Never in the database, the config or a log.
abstract interface class DeviceSecretStore {
  Future<void> writeChannelKey(String radio, String channelId, String keyHex);
  Future<String?> channelKey(String radio, String channelId);
  Future<void> deleteChannelKey(String radio, String channelId);

  /// The password [radio] logs in with to the node with key [node]. Null or
  /// empty: none.
  Future<void> writeNodePassword(String radio, String node, String? password);
  Future<String?> nodePassword(String radio, String node);

  /// The radio was removed from the app.
  Future<void> deleteRadio(String radio);

  /// [broker]: see `brokerPasswordKey`. They belong to the phone, not to a
  /// radio. Null or empty: none.
  Future<void> writeBrokerPassword(String broker, String? password);
  Future<String?> brokerPassword(String broker);

  /// Deletes the passwords of all other brokers.
  Future<void> keepBrokerPasswords(Set<String> brokers);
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
  static String _node(String radio, String node) => '${_prefix(radio)}node.$node';

  @override
  Future<void> writeNodePassword(String radio, String node, String? password) => password == null || password.isEmpty
      ? _s.delete(key: _node(radio, node))
      : _s.write(key: _node(radio, node), value: password);
  @override
  Future<String?> nodePassword(String radio, String node) => _s.read(key: _node(radio, node));
  @override
  Future<void> deleteRadio(String radio) async {
    for (final k in (await _s.readAll()).keys) {
      if (k.startsWith(_prefix(radio))) await _s.delete(key: k);
    }
  }

  static const _brokers = 'observer.broker.';

  @override
  Future<void> writeBrokerPassword(String broker, String? password) => password == null || password.isEmpty
      ? _s.delete(key: '$_brokers$broker')
      : _s.write(key: '$_brokers$broker', value: password);
  @override
  Future<String?> brokerPassword(String broker) => _s.read(key: '$_brokers$broker');
  @override
  Future<void> keepBrokerPasswords(Set<String> brokers) async {
    for (final k in (await _s.readAll()).keys) {
      if (k.startsWith(_brokers) && !brokers.contains(k.substring(_brokers.length))) await _s.delete(key: k);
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
  final nodes = <(String, String), String>{};
  @override
  Future<void> writeNodePassword(String radio, String node, String? password) async =>
      password == null || password.isEmpty ? nodes.remove((radio, node)) : nodes[(radio, node)] = password;
  @override
  Future<String?> nodePassword(String radio, String node) async => nodes[(radio, node)];
  @override
  Future<void> deleteRadio(String radio) async {
    keys.removeWhere((k, _) => k.$1 == radio);
    nodes.removeWhere((k, _) => k.$1 == radio);
  }

  final brokers = <String, String>{};

  @override
  Future<void> writeBrokerPassword(String broker, String? password) async =>
      password == null || password.isEmpty ? brokers.remove(broker) : brokers[broker] = password;
  @override
  Future<String?> brokerPassword(String broker) async => brokers[broker];
  @override
  Future<void> keepBrokerPasswords(Set<String> keep) async => brokers.removeWhere((k, _) => !keep.contains(k));
}
