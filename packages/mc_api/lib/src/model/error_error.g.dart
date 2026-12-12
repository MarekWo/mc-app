// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_error.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ErrorErrorCWProxy {
  ErrorError channel(String? channel);

  ErrorError code(String code);

  ErrorError field(String? field);

  ErrorError message(String message);

  ErrorError reason(String? reason);

  ErrorError requiredRole(ErrorErrorRequiredRoleEnum? requiredRole);

  ErrorError stored(bool? stored);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ErrorError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ErrorError(...).copyWith(id: 12, name: "My name")
  /// ````
  ErrorError call({
    String? channel,
    String code,
    String? field,
    String message,
    String? reason,
    ErrorErrorRequiredRoleEnum? requiredRole,
    bool? stored,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfErrorError.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfErrorError.copyWith.fieldName(...)`
class _$ErrorErrorCWProxyImpl implements _$ErrorErrorCWProxy {
  const _$ErrorErrorCWProxyImpl(this._value);

  final ErrorError _value;

  @override
  ErrorError channel(String? channel) => this(channel: channel);

  @override
  ErrorError code(String code) => this(code: code);

  @override
  ErrorError field(String? field) => this(field: field);

  @override
  ErrorError message(String message) => this(message: message);

  @override
  ErrorError reason(String? reason) => this(reason: reason);

  @override
  ErrorError requiredRole(ErrorErrorRequiredRoleEnum? requiredRole) =>
      this(requiredRole: requiredRole);

  @override
  ErrorError stored(bool? stored) => this(stored: stored);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ErrorError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ErrorError(...).copyWith(id: 12, name: "My name")
  /// ````
  ErrorError call({
    Object? channel = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? field = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? requiredRole = const $CopyWithPlaceholder(),
    Object? stored = const $CopyWithPlaceholder(),
  }) {
    return ErrorError(
      channel: channel == const $CopyWithPlaceholder()
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as String?,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      field: field == const $CopyWithPlaceholder()
          ? _value.field
          // ignore: cast_nullable_to_non_nullable
          : field as String?,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
      requiredRole: requiredRole == const $CopyWithPlaceholder()
          ? _value.requiredRole
          // ignore: cast_nullable_to_non_nullable
          : requiredRole as ErrorErrorRequiredRoleEnum?,
      stored: stored == const $CopyWithPlaceholder()
          ? _value.stored
          // ignore: cast_nullable_to_non_nullable
          : stored as bool?,
    );
  }
}

extension $ErrorErrorCopyWith on ErrorError {
  /// Returns a callable class that can be used as follows: `instanceOfErrorError.copyWith(...)` or like so:`instanceOfErrorError.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ErrorErrorCWProxy get copyWith => _$ErrorErrorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ErrorError _$ErrorErrorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ErrorError', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'message']);
      final val = ErrorError(
        channel: $checkedConvert('channel', (v) => v as String?),
        code: $checkedConvert('code', (v) => v as String),
        field: $checkedConvert('field', (v) => v as String?),
        message: $checkedConvert('message', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String?),
        requiredRole: $checkedConvert(
          'required_role',
          (v) => $enumDecodeNullable(
            _$ErrorErrorRequiredRoleEnumEnumMap,
            v,
            unknownValue: ErrorErrorRequiredRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        stored: $checkedConvert('stored', (v) => v as bool?),
      );
      return val;
    }, fieldKeyMap: const {'requiredRole': 'required_role'});

Map<String, dynamic> _$ErrorErrorToJson(
  ErrorError instance,
) => <String, dynamic>{
  'channel': ?instance.channel,
  'code': instance.code,
  'field': ?instance.field,
  'message': instance.message,
  'reason': ?instance.reason,
  'required_role': ?_$ErrorErrorRequiredRoleEnumEnumMap[instance.requiredRole],
  'stored': ?instance.stored,
};

const _$ErrorErrorRequiredRoleEnumEnumMap = {
  ErrorErrorRequiredRoleEnum.owner: 'owner',
  ErrorErrorRequiredRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
