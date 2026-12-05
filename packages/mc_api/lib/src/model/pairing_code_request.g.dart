// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_code_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PairingCodeRequestCWProxy {
  PairingCodeRequest deviceName(String? deviceName);

  PairingCodeRequest role(PairingCodeRequestRoleEnum? role);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingCodeRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingCodeRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingCodeRequest call({
    String? deviceName,
    PairingCodeRequestRoleEnum? role,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPairingCodeRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPairingCodeRequest.copyWith.fieldName(...)`
class _$PairingCodeRequestCWProxyImpl implements _$PairingCodeRequestCWProxy {
  const _$PairingCodeRequestCWProxyImpl(this._value);

  final PairingCodeRequest _value;

  @override
  PairingCodeRequest deviceName(String? deviceName) =>
      this(deviceName: deviceName);

  @override
  PairingCodeRequest role(PairingCodeRequestRoleEnum? role) => this(role: role);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingCodeRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingCodeRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingCodeRequest call({
    Object? deviceName = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
  }) {
    return PairingCodeRequest(
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as PairingCodeRequestRoleEnum?,
    );
  }
}

extension $PairingCodeRequestCopyWith on PairingCodeRequest {
  /// Returns a callable class that can be used as follows: `instanceOfPairingCodeRequest.copyWith(...)` or like so:`instanceOfPairingCodeRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PairingCodeRequestCWProxy get copyWith =>
      _$PairingCodeRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PairingCodeRequest _$PairingCodeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PairingCodeRequest', json, ($checkedConvert) {
      final val = PairingCodeRequest(
        deviceName: $checkedConvert('device_name', (v) => v as String?),
        role: $checkedConvert(
          'role',
          (v) => $enumDecodeNullable(
            _$PairingCodeRequestRoleEnumEnumMap,
            v,
            unknownValue: PairingCodeRequestRoleEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'deviceName': 'device_name'});

Map<String, dynamic> _$PairingCodeRequestToJson(PairingCodeRequest instance) =>
    <String, dynamic>{
      'device_name': ?instance.deviceName,
      'role': ?_$PairingCodeRequestRoleEnumEnumMap[instance.role],
    };

const _$PairingCodeRequestRoleEnumEnumMap = {
  PairingCodeRequestRoleEnum.owner: 'owner',
  PairingCodeRequestRoleEnum.viewer: 'viewer',
  PairingCodeRequestRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
