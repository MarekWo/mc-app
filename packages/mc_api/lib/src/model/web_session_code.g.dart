// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'web_session_code.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WebSessionCodeCWProxy {
  WebSessionCode code(String code);

  WebSessionCode expiresIn(int expiresIn);

  WebSessionCode signinPath(String signinPath);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WebSessionCode(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WebSessionCode(...).copyWith(id: 12, name: "My name")
  /// ````
  WebSessionCode call({String code, int expiresIn, String signinPath});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfWebSessionCode.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfWebSessionCode.copyWith.fieldName(...)`
class _$WebSessionCodeCWProxyImpl implements _$WebSessionCodeCWProxy {
  const _$WebSessionCodeCWProxyImpl(this._value);

  final WebSessionCode _value;

  @override
  WebSessionCode code(String code) => this(code: code);

  @override
  WebSessionCode expiresIn(int expiresIn) => this(expiresIn: expiresIn);

  @override
  WebSessionCode signinPath(String signinPath) => this(signinPath: signinPath);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WebSessionCode(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WebSessionCode(...).copyWith(id: 12, name: "My name")
  /// ````
  WebSessionCode call({
    Object? code = const $CopyWithPlaceholder(),
    Object? expiresIn = const $CopyWithPlaceholder(),
    Object? signinPath = const $CopyWithPlaceholder(),
  }) {
    return WebSessionCode(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      expiresIn: expiresIn == const $CopyWithPlaceholder()
          ? _value.expiresIn
          // ignore: cast_nullable_to_non_nullable
          : expiresIn as int,
      signinPath: signinPath == const $CopyWithPlaceholder()
          ? _value.signinPath
          // ignore: cast_nullable_to_non_nullable
          : signinPath as String,
    );
  }
}

extension $WebSessionCodeCopyWith on WebSessionCode {
  /// Returns a callable class that can be used as follows: `instanceOfWebSessionCode.copyWith(...)` or like so:`instanceOfWebSessionCode.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WebSessionCodeCWProxy get copyWith => _$WebSessionCodeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebSessionCode _$WebSessionCodeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'WebSessionCode',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['code', 'expires_in', 'signin_path']);
    final val = WebSessionCode(
      code: $checkedConvert('code', (v) => v as String),
      expiresIn: $checkedConvert('expires_in', (v) => (v as num).toInt()),
      signinPath: $checkedConvert('signin_path', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {'expiresIn': 'expires_in', 'signinPath': 'signin_path'},
);

Map<String, dynamic> _$WebSessionCodeToJson(WebSessionCode instance) =>
    <String, dynamic>{
      'code': instance.code,
      'expires_in': instance.expiresIn,
      'signin_path': instance.signinPath,
    };
