// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_issued.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TokenIssuedCWProxy {
  TokenIssued deviceId(int deviceId);

  TokenIssued name(String name);

  TokenIssued role(TokenIssuedRoleEnum role);

  TokenIssued token(String token);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TokenIssued(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TokenIssued(...).copyWith(id: 12, name: "My name")
  /// ````
  TokenIssued call({
    int deviceId,
    String name,
    TokenIssuedRoleEnum role,
    String token,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTokenIssued.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTokenIssued.copyWith.fieldName(...)`
class _$TokenIssuedCWProxyImpl implements _$TokenIssuedCWProxy {
  const _$TokenIssuedCWProxyImpl(this._value);

  final TokenIssued _value;

  @override
  TokenIssued deviceId(int deviceId) => this(deviceId: deviceId);

  @override
  TokenIssued name(String name) => this(name: name);

  @override
  TokenIssued role(TokenIssuedRoleEnum role) => this(role: role);

  @override
  TokenIssued token(String token) => this(token: token);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TokenIssued(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TokenIssued(...).copyWith(id: 12, name: "My name")
  /// ````
  TokenIssued call({
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? token = const $CopyWithPlaceholder(),
  }) {
    return TokenIssued(
      deviceId: deviceId == const $CopyWithPlaceholder()
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as int,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as TokenIssuedRoleEnum,
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
    );
  }
}

extension $TokenIssuedCopyWith on TokenIssued {
  /// Returns a callable class that can be used as follows: `instanceOfTokenIssued.copyWith(...)` or like so:`instanceOfTokenIssued.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TokenIssuedCWProxy get copyWith => _$TokenIssuedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TokenIssued _$TokenIssuedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TokenIssued', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['device_id', 'name', 'role', 'token'],
      );
      final val = TokenIssued(
        deviceId: $checkedConvert('device_id', (v) => (v as num).toInt()),
        name: $checkedConvert('name', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$TokenIssuedRoleEnumEnumMap,
            v,
            unknownValue: TokenIssuedRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        token: $checkedConvert('token', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'deviceId': 'device_id'});

Map<String, dynamic> _$TokenIssuedToJson(TokenIssued instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'name': instance.name,
      'role': _$TokenIssuedRoleEnumEnumMap[instance.role]!,
      'token': instance.token,
    };

const _$TokenIssuedRoleEnumEnumMap = {
  TokenIssuedRoleEnum.owner: 'owner',
  TokenIssuedRoleEnum.viewer: 'viewer',
  TokenIssuedRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
