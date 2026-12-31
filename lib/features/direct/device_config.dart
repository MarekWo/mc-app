/// How a radio can be reached. A radio may have several.
sealed class RadioAddress {
  const RadioAddress();

  Map<String, Object?> toJson();

  /// Null for a kind this build does not know (a config of a newer one).
  static RadioAddress? fromJson(Map<String, Object?> j) => switch (j) {
        {'kind': 'ble', 'id': final String id} => BleAddress(id),
        {'kind': 'usb'} => UsbAddress(vendorId: j['vid'] as int?, productId: j['pid'] as int?),
        {'kind': 'tcp', 'host': final String host, 'port': final int port} => TcpAddress(host, port),
        _ => null,
      };
}

class BleAddress extends RadioAddress {
  const BleAddress(this.id);

  /// The device id of the platform (Android: the MAC address).
  final String id;

  @override
  Map<String, Object?> toJson() => {'kind': 'ble', 'id': id};
  @override
  bool operator ==(Object other) => other is BleAddress && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

/// Android gives a plugged-in radio a new device id each time, so this only
/// narrows the choice; the public key says whether it is the right one.
class UsbAddress extends RadioAddress {
  const UsbAddress({this.vendorId, this.productId});
  final int? vendorId, productId;

  @override
  Map<String, Object?> toJson() => {'kind': 'usb', 'vid': vendorId, 'pid': productId};
  @override
  bool operator ==(Object other) =>
      other is UsbAddress && other.vendorId == vendorId && other.productId == productId;
  @override
  int get hashCode => Object.hash(vendorId, productId);
}

class TcpAddress extends RadioAddress {
  const TcpAddress(this.host, this.port);
  final String host;
  final int port;

  @override
  Map<String, Object?> toJson() => {'kind': 'tcp', 'host': host, 'port': port};
  @override
  bool operator ==(Object other) => other is TcpAddress && other.host == host && other.port == port;
  @override
  int get hashCode => Object.hash(host, port);
}

/// A radio the app talks to directly. One entry per radio, however it is
/// reached: the public key is its identity and names its history.
class DeviceConfig {
  const DeviceConfig({
    required this.publicKey,
    required this.name,
    required this.addresses,
    this.connect = false,
    this.mapFromPhone = true,
    this.askNewNodes = false,
    this.widerHashes = false,
    this.muted = false,
  });

  /// 64 hex, lower case. Also the id of its session.
  final String publicKey;
  final String name;

  /// The first one is used.
  final List<RadioAddress> addresses;

  /// The user wants it connected; the service keeps the link. At most one
  /// device has it.
  final bool connect;

  /// The maps show the phone's position as the own one, not the one stored in
  /// the radio (B6). Off for a radio that stays in one place.
  final bool mapFromPhone;

  /// Just added: what to do with new nodes is to be asked once it is linked (B8).
  final bool askNewNodes;

  /// Just added: 2 bytes per hop are to be set once it is linked, if it still has
  /// the 1 byte of a new radio (B19). Later the choice is the user's.
  final bool widerHashes;

  /// No alerts of this radio (B15); the link stays.
  final bool muted;

  String get id => publicKey;

  /// The service holds a link for it.
  bool get active => connect && addresses.isNotEmpty;

  DeviceConfig copyWith({String? name, List<RadioAddress>? addresses, bool? connect, bool? mapFromPhone, bool? askNewNodes, bool? widerHashes, bool? muted}) =>
      DeviceConfig(
        publicKey: publicKey,
        name: name ?? this.name,
        addresses: addresses ?? this.addresses,
        connect: connect ?? this.connect,
        mapFromPhone: mapFromPhone ?? this.mapFromPhone,
        askNewNodes: askNewNodes ?? this.askNewNodes,
        widerHashes: widerHashes ?? this.widerHashes,
        muted: muted ?? this.muted,
      );

  Map<String, Object?> toJson() => {
        'publicKey': publicKey,
        'name': name,
        'addresses': [for (final a in addresses) a.toJson()],
        'connect': connect,
        'mapFromPhone': mapFromPhone,
        if (askNewNodes) 'askNewNodes': true,
        if (widerHashes) 'widerHashes': true,
        if (muted) 'muted': true,
      };

  /// Null for an entry that cannot be read: it must never cost the user
  /// the rest of the config.
  static DeviceConfig? fromJson(Object? j) {
    if (j is! Map) return null;
    final key = j['publicKey'];
    if (key is! String || !RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) return null;
    final addresses = j['addresses'];
    return DeviceConfig(
      publicKey: key,
      name: j['name'] is String ? j['name'] as String : key.substring(0, 8),
      addresses: [
        if (addresses is List)
          for (final a in addresses)
            if (a is Map) ?RadioAddress.fromJson(a.cast<String, Object?>()),
      ],
      connect: j['connect'] == true,
      mapFromPhone: j['mapFromPhone'] != false,
      askNewNodes: j['askNewNodes'] == true,
      widerHashes: j['widerHashes'] == true,
      muted: j['muted'] == true,
    );
  }

  /// [devices] with [device] added or, for a radio already there, merged: its
  /// addresses are joined, the one used now first. The name the user sees stays.
  static List<DeviceConfig> put(List<DeviceConfig> devices, DeviceConfig device) {
    final old = devices.where((d) => d.id == device.id).firstOrNull;
    final merged = device.copyWith(name: old?.name, mapFromPhone: old?.mapFromPhone, askNewNodes: old?.askNewNodes, widerHashes: old?.widerHashes, muted: old?.muted, connect: device.connect || (old?.connect ?? false), addresses: {...device.addresses, ...?old?.addresses}.toList());
    return only([for (final d in devices) d.id == device.id ? merged : d, if (old == null) merged],
        device.connect ? device.id : null);
  }

  /// Connects [id] and no other; null leaves them as they are.
  static List<DeviceConfig> only(List<DeviceConfig> devices, String? id) =>
      id == null ? devices : [for (final d in devices) d.copyWith(connect: d.id == id)];
}
