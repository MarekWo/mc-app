// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeviceCWProxy {
  Device createdAt(int createdAt);

  Device id(int id);

  Device lastSeenAt(int? lastSeenAt);

  Device lastSeenIp(String? lastSeenIp);

  Device name(String name);

  Device notifyEnabled(bool notifyEnabled);

  Device notifySound(bool notifySound);

  Device pairedVia(DevicePairedViaEnum pairedVia);

  Device role(DeviceRoleEnum role);

  Device userAgent(String? userAgent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Device(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Device(...).copyWith(id: 12, name: "My name")
  /// ````
  Device call({
    int createdAt,
    int id,
    int? lastSeenAt,
    String? lastSeenIp,
    String name,
    bool notifyEnabled,
    bool notifySound,
    DevicePairedViaEnum pairedVia,
    DeviceRoleEnum role,
    String? userAgent,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDevice.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDevice.copyWith.fieldName(...)`
class _$DeviceCWProxyImpl implements _$DeviceCWProxy {
  const _$DeviceCWProxyImpl(this._value);

  final Device _value;

  @override
  Device createdAt(int createdAt) => this(createdAt: createdAt);

  @override
  Device id(int id) => this(id: id);

  @override
  Device lastSeenAt(int? lastSeenAt) => this(lastSeenAt: lastSeenAt);

  @override
  Device lastSeenIp(String? lastSeenIp) => this(lastSeenIp: lastSeenIp);

  @override
  Device name(String name) => this(name: name);

  @override
  Device notifyEnabled(bool notifyEnabled) =>
      this(notifyEnabled: notifyEnabled);

  @override
  Device notifySound(bool notifySound) => this(notifySound: notifySound);

  @override
  Device pairedVia(DevicePairedViaEnum pairedVia) => this(pairedVia: pairedVia);

  @override
  Device role(DeviceRoleEnum role) => this(role: role);

  @override
  Device userAgent(String? userAgent) => this(userAgent: userAgent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Device(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Device(...).copyWith(id: 12, name: "My name")
  /// ````
  Device call({
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? lastSeenAt = const $CopyWithPlaceholder(),
    Object? lastSeenIp = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? notifyEnabled = const $CopyWithPlaceholder(),
    Object? notifySound = const $CopyWithPlaceholder(),
    Object? pairedVia = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? userAgent = const $CopyWithPlaceholder(),
  }) {
    return Device(
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as int,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
      lastSeenAt: lastSeenAt == const $CopyWithPlaceholder()
          ? _value.lastSeenAt
          // ignore: cast_nullable_to_non_nullable
          : lastSeenAt as int?,
      lastSeenIp: lastSeenIp == const $CopyWithPlaceholder()
          ? _value.lastSeenIp
          // ignore: cast_nullable_to_non_nullable
          : lastSeenIp as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      notifyEnabled: notifyEnabled == const $CopyWithPlaceholder()
          ? _value.notifyEnabled
          // ignore: cast_nullable_to_non_nullable
          : notifyEnabled as bool,
      notifySound: notifySound == const $CopyWithPlaceholder()
          ? _value.notifySound
          // ignore: cast_nullable_to_non_nullable
          : notifySound as bool,
      pairedVia: pairedVia == const $CopyWithPlaceholder()
          ? _value.pairedVia
          // ignore: cast_nullable_to_non_nullable
          : pairedVia as DevicePairedViaEnum,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as DeviceRoleEnum,
      userAgent: userAgent == const $CopyWithPlaceholder()
          ? _value.userAgent
          // ignore: cast_nullable_to_non_nullable
          : userAgent as String?,
    );
  }
}

extension $DeviceCopyWith on Device {
  /// Returns a callable class that can be used as follows: `instanceOfDevice.copyWith(...)` or like so:`instanceOfDevice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeviceCWProxy get copyWith => _$DeviceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Device _$DeviceFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Device',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'created_at',
        'id',
        'last_seen_at',
        'last_seen_ip',
        'name',
        'notify_enabled',
        'notify_sound',
        'paired_via',
        'role',
        'user_agent',
      ],
    );
    final val = Device(
      createdAt: $checkedConvert('created_at', (v) => (v as num).toInt()),
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      lastSeenAt: $checkedConvert('last_seen_at', (v) => (v as num?)?.toInt()),
      lastSeenIp: $checkedConvert('last_seen_ip', (v) => v as String?),
      name: $checkedConvert('name', (v) => v as String),
      notifyEnabled: $checkedConvert('notify_enabled', (v) => v as bool),
      notifySound: $checkedConvert('notify_sound', (v) => v as bool),
      pairedVia: $checkedConvert(
        'paired_via',
        (v) => $enumDecode(
          _$DevicePairedViaEnumEnumMap,
          v,
          unknownValue: DevicePairedViaEnum.unknownDefaultOpenApi,
        ),
      ),
      role: $checkedConvert(
        'role',
        (v) => $enumDecode(
          _$DeviceRoleEnumEnumMap,
          v,
          unknownValue: DeviceRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      userAgent: $checkedConvert('user_agent', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'createdAt': 'created_at',
    'lastSeenAt': 'last_seen_at',
    'lastSeenIp': 'last_seen_ip',
    'notifyEnabled': 'notify_enabled',
    'notifySound': 'notify_sound',
    'pairedVia': 'paired_via',
    'userAgent': 'user_agent',
  },
);

Map<String, dynamic> _$DeviceToJson(Device instance) => <String, dynamic>{
  'created_at': instance.createdAt,
  'id': instance.id,
  'last_seen_at': instance.lastSeenAt,
  'last_seen_ip': instance.lastSeenIp,
  'name': instance.name,
  'notify_enabled': instance.notifyEnabled,
  'notify_sound': instance.notifySound,
  'paired_via': _$DevicePairedViaEnumEnumMap[instance.pairedVia]!,
  'role': _$DeviceRoleEnumEnumMap[instance.role]!,
  'user_agent': instance.userAgent,
};

const _$DevicePairedViaEnumEnumMap = {
  DevicePairedViaEnum.code: 'code',
  DevicePairedViaEnum.password: 'password',
  DevicePairedViaEnum.demo: 'demo',
  DevicePairedViaEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$DeviceRoleEnumEnumMap = {
  DeviceRoleEnum.owner: 'owner',
  DeviceRoleEnum.viewer: 'viewer',
  DeviceRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
