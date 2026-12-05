// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TokenRequestCWProxy {
  TokenRequest deviceName(String? deviceName);

  TokenRequest password(String password);

  TokenRequest role(TokenRequestRoleEnum? role);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TokenRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TokenRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  TokenRequest call({
    String? deviceName,
    String password,
    TokenRequestRoleEnum? role,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTokenRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTokenRequest.copyWith.fieldName(...)`
class _$TokenRequestCWProxyImpl implements _$TokenRequestCWProxy {
  const _$TokenRequestCWProxyImpl(this._value);

  final TokenRequest _value;

  @override
  TokenRequest deviceName(String? deviceName) => this(deviceName: deviceName);

  @override
  TokenRequest password(String password) => this(password: password);

  @override
  TokenRequest role(TokenRequestRoleEnum? role) => this(role: role);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TokenRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TokenRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  TokenRequest call({
    Object? deviceName = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
  }) {
    return TokenRequest(
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as TokenRequestRoleEnum?,
    );
  }
}

extension $TokenRequestCopyWith on TokenRequest {
  /// Returns a callable class that can be used as follows: `instanceOfTokenRequest.copyWith(...)` or like so:`instanceOfTokenRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TokenRequestCWProxy get copyWith => _$TokenRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TokenRequest _$TokenRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TokenRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['password']);
      final val = TokenRequest(
        deviceName: $checkedConvert('device_name', (v) => v as String?),
        password: $checkedConvert('password', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecodeNullable(
            _$TokenRequestRoleEnumEnumMap,
            v,
            unknownValue: TokenRequestRoleEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'deviceName': 'device_name'});

Map<String, dynamic> _$TokenRequestToJson(TokenRequest instance) =>
    <String, dynamic>{
      'device_name': ?instance.deviceName,
      'password': instance.password,
      'role': ?_$TokenRequestRoleEnumEnumMap[instance.role],
    };

const _$TokenRequestRoleEnumEnumMap = {
  TokenRequestRoleEnum.owner: 'owner',
  TokenRequestRoleEnum.viewer: 'viewer',
  TokenRequestRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
