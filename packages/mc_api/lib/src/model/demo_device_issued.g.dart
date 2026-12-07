// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'demo_device_issued.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DemoDeviceIssuedCWProxy {
  DemoDeviceIssued deviceId(int deviceId);

  DemoDeviceIssued idleExpirySeconds(int idleExpirySeconds);

  DemoDeviceIssued name(String name);

  DemoDeviceIssued role(DemoDeviceIssuedRoleEnum role);

  DemoDeviceIssued token(String token);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DemoDeviceIssued(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DemoDeviceIssued(...).copyWith(id: 12, name: "My name")
  /// ````
  DemoDeviceIssued call({
    int deviceId,
    int idleExpirySeconds,
    String name,
    DemoDeviceIssuedRoleEnum role,
    String token,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDemoDeviceIssued.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDemoDeviceIssued.copyWith.fieldName(...)`
class _$DemoDeviceIssuedCWProxyImpl implements _$DemoDeviceIssuedCWProxy {
  const _$DemoDeviceIssuedCWProxyImpl(this._value);

  final DemoDeviceIssued _value;

  @override
  DemoDeviceIssued deviceId(int deviceId) => this(deviceId: deviceId);

  @override
  DemoDeviceIssued idleExpirySeconds(int idleExpirySeconds) =>
      this(idleExpirySeconds: idleExpirySeconds);

  @override
  DemoDeviceIssued name(String name) => this(name: name);

  @override
  DemoDeviceIssued role(DemoDeviceIssuedRoleEnum role) => this(role: role);

  @override
  DemoDeviceIssued token(String token) => this(token: token);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DemoDeviceIssued(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DemoDeviceIssued(...).copyWith(id: 12, name: "My name")
  /// ````
  DemoDeviceIssued call({
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? idleExpirySeconds = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? token = const $CopyWithPlaceholder(),
  }) {
    return DemoDeviceIssued(
      deviceId: deviceId == const $CopyWithPlaceholder()
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as int,
      idleExpirySeconds: idleExpirySeconds == const $CopyWithPlaceholder()
          ? _value.idleExpirySeconds
          // ignore: cast_nullable_to_non_nullable
          : idleExpirySeconds as int,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as DemoDeviceIssuedRoleEnum,
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
    );
  }
}

extension $DemoDeviceIssuedCopyWith on DemoDeviceIssued {
  /// Returns a callable class that can be used as follows: `instanceOfDemoDeviceIssued.copyWith(...)` or like so:`instanceOfDemoDeviceIssued.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DemoDeviceIssuedCWProxy get copyWith => _$DemoDeviceIssuedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DemoDeviceIssued _$DemoDeviceIssuedFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'DemoDeviceIssued',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'device_id',
            'idle_expiry_seconds',
            'name',
            'role',
            'token',
          ],
        );
        final val = DemoDeviceIssued(
          deviceId: $checkedConvert('device_id', (v) => (v as num).toInt()),
          idleExpirySeconds: $checkedConvert(
            'idle_expiry_seconds',
            (v) => (v as num).toInt(),
          ),
          name: $checkedConvert('name', (v) => v as String),
          role: $checkedConvert(
            'role',
            (v) => $enumDecode(
              _$DemoDeviceIssuedRoleEnumEnumMap,
              v,
              unknownValue: DemoDeviceIssuedRoleEnum.unknownDefaultOpenApi,
            ),
          ),
          token: $checkedConvert('token', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'deviceId': 'device_id',
        'idleExpirySeconds': 'idle_expiry_seconds',
      },
    );

Map<String, dynamic> _$DemoDeviceIssuedToJson(DemoDeviceIssued instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'idle_expiry_seconds': instance.idleExpirySeconds,
      'name': instance.name,
      'role': _$DemoDeviceIssuedRoleEnumEnumMap[instance.role]!,
      'token': instance.token,
    };

const _$DemoDeviceIssuedRoleEnumEnumMap = {
  DemoDeviceIssuedRoleEnum.owner: 'owner',
  DemoDeviceIssuedRoleEnum.viewer: 'viewer',
  DemoDeviceIssuedRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
