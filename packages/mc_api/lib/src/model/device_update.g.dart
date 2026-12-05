// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeviceUpdateCWProxy {
  DeviceUpdate name(String? name);

  DeviceUpdate notifyEnabled(bool? notifyEnabled);

  DeviceUpdate notifySound(bool? notifySound);

  DeviceUpdate role(DeviceUpdateRoleEnum? role);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DeviceUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DeviceUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  DeviceUpdate call({
    String? name,
    bool? notifyEnabled,
    bool? notifySound,
    DeviceUpdateRoleEnum? role,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDeviceUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDeviceUpdate.copyWith.fieldName(...)`
class _$DeviceUpdateCWProxyImpl implements _$DeviceUpdateCWProxy {
  const _$DeviceUpdateCWProxyImpl(this._value);

  final DeviceUpdate _value;

  @override
  DeviceUpdate name(String? name) => this(name: name);

  @override
  DeviceUpdate notifyEnabled(bool? notifyEnabled) =>
      this(notifyEnabled: notifyEnabled);

  @override
  DeviceUpdate notifySound(bool? notifySound) => this(notifySound: notifySound);

  @override
  DeviceUpdate role(DeviceUpdateRoleEnum? role) => this(role: role);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DeviceUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DeviceUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  DeviceUpdate call({
    Object? name = const $CopyWithPlaceholder(),
    Object? notifyEnabled = const $CopyWithPlaceholder(),
    Object? notifySound = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
  }) {
    return DeviceUpdate(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      notifyEnabled: notifyEnabled == const $CopyWithPlaceholder()
          ? _value.notifyEnabled
          // ignore: cast_nullable_to_non_nullable
          : notifyEnabled as bool?,
      notifySound: notifySound == const $CopyWithPlaceholder()
          ? _value.notifySound
          // ignore: cast_nullable_to_non_nullable
          : notifySound as bool?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as DeviceUpdateRoleEnum?,
    );
  }
}

extension $DeviceUpdateCopyWith on DeviceUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfDeviceUpdate.copyWith(...)` or like so:`instanceOfDeviceUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeviceUpdateCWProxy get copyWith => _$DeviceUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceUpdate _$DeviceUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'DeviceUpdate',
      json,
      ($checkedConvert) {
        final val = DeviceUpdate(
          name: $checkedConvert('name', (v) => v as String?),
          notifyEnabled: $checkedConvert('notify_enabled', (v) => v as bool?),
          notifySound: $checkedConvert('notify_sound', (v) => v as bool?),
          role: $checkedConvert(
            'role',
            (v) => $enumDecodeNullable(
              _$DeviceUpdateRoleEnumEnumMap,
              v,
              unknownValue: DeviceUpdateRoleEnum.unknownDefaultOpenApi,
            ),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'notifyEnabled': 'notify_enabled',
        'notifySound': 'notify_sound',
      },
    );

Map<String, dynamic> _$DeviceUpdateToJson(DeviceUpdate instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'notify_enabled': ?instance.notifyEnabled,
      'notify_sound': ?instance.notifySound,
      'role': ?_$DeviceUpdateRoleEnumEnumMap[instance.role],
    };

const _$DeviceUpdateRoleEnumEnumMap = {
  DeviceUpdateRoleEnum.owner: 'owner',
  DeviceUpdateRoleEnum.viewer: 'viewer',
  DeviceUpdateRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
