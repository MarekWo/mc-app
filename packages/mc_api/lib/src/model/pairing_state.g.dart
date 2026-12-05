// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_state.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PairingStateCWProxy {
  PairingState deviceId(int? deviceId);

  PairingState deviceName(String? deviceName);

  PairingState expiresAt(int expiresAt);

  PairingState role(PairingStateRoleEnum role);

  PairingState state(PairingStateStateEnum state);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingState(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingState(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingState call({
    int? deviceId,
    String? deviceName,
    int expiresAt,
    PairingStateRoleEnum role,
    PairingStateStateEnum state,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPairingState.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPairingState.copyWith.fieldName(...)`
class _$PairingStateCWProxyImpl implements _$PairingStateCWProxy {
  const _$PairingStateCWProxyImpl(this._value);

  final PairingState _value;

  @override
  PairingState deviceId(int? deviceId) => this(deviceId: deviceId);

  @override
  PairingState deviceName(String? deviceName) => this(deviceName: deviceName);

  @override
  PairingState expiresAt(int expiresAt) => this(expiresAt: expiresAt);

  @override
  PairingState role(PairingStateRoleEnum role) => this(role: role);

  @override
  PairingState state(PairingStateStateEnum state) => this(state: state);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingState(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingState(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingState call({
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? deviceName = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
  }) {
    return PairingState(
      deviceId: deviceId == const $CopyWithPlaceholder()
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as int?,
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as int,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as PairingStateRoleEnum,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as PairingStateStateEnum,
    );
  }
}

extension $PairingStateCopyWith on PairingState {
  /// Returns a callable class that can be used as follows: `instanceOfPairingState.copyWith(...)` or like so:`instanceOfPairingState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PairingStateCWProxy get copyWith => _$PairingStateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PairingState _$PairingStateFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'PairingState',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'device_id',
            'device_name',
            'expires_at',
            'role',
            'state',
          ],
        );
        final val = PairingState(
          deviceId: $checkedConvert('device_id', (v) => (v as num?)?.toInt()),
          deviceName: $checkedConvert('device_name', (v) => v as String?),
          expiresAt: $checkedConvert('expires_at', (v) => (v as num).toInt()),
          role: $checkedConvert(
            'role',
            (v) => $enumDecode(
              _$PairingStateRoleEnumEnumMap,
              v,
              unknownValue: PairingStateRoleEnum.unknownDefaultOpenApi,
            ),
          ),
          state: $checkedConvert(
            'state',
            (v) => $enumDecode(
              _$PairingStateStateEnumEnumMap,
              v,
              unknownValue: PairingStateStateEnum.unknownDefaultOpenApi,
            ),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'deviceId': 'device_id',
        'deviceName': 'device_name',
        'expiresAt': 'expires_at',
      },
    );

Map<String, dynamic> _$PairingStateToJson(PairingState instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'device_name': instance.deviceName,
      'expires_at': instance.expiresAt,
      'role': _$PairingStateRoleEnumEnumMap[instance.role]!,
      'state': _$PairingStateStateEnumEnumMap[instance.state]!,
    };

const _$PairingStateRoleEnumEnumMap = {
  PairingStateRoleEnum.owner: 'owner',
  PairingStateRoleEnum.viewer: 'viewer',
  PairingStateRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$PairingStateStateEnumEnumMap = {
  PairingStateStateEnum.pending: 'pending',
  PairingStateStateEnum.used: 'used',
  PairingStateStateEnum.expired: 'expired',
  PairingStateStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
