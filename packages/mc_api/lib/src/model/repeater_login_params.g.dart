// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_login_params.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterLoginParamsCWProxy {
  RepeaterLoginParams password(String? password);

  RepeaterLoginParams publicKey(String publicKey);

  RepeaterLoginParams save(bool? save);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterLoginParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterLoginParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterLoginParams call({String? password, String publicKey, bool? save});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterLoginParams.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterLoginParams.copyWith.fieldName(...)`
class _$RepeaterLoginParamsCWProxyImpl implements _$RepeaterLoginParamsCWProxy {
  const _$RepeaterLoginParamsCWProxyImpl(this._value);

  final RepeaterLoginParams _value;

  @override
  RepeaterLoginParams password(String? password) => this(password: password);

  @override
  RepeaterLoginParams publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  RepeaterLoginParams save(bool? save) => this(save: save);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterLoginParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterLoginParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterLoginParams call({
    Object? password = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? save = const $CopyWithPlaceholder(),
  }) {
    return RepeaterLoginParams(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
      save: save == const $CopyWithPlaceholder()
          ? _value.save
          // ignore: cast_nullable_to_non_nullable
          : save as bool?,
    );
  }
}

extension $RepeaterLoginParamsCopyWith on RepeaterLoginParams {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterLoginParams.copyWith(...)` or like so:`instanceOfRepeaterLoginParams.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterLoginParamsCWProxy get copyWith =>
      _$RepeaterLoginParamsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterLoginParams _$RepeaterLoginParamsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterLoginParams', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['public_key']);
      final val = RepeaterLoginParams(
        password: $checkedConvert('password', (v) => v as String?),
        publicKey: $checkedConvert('public_key', (v) => v as String),
        save: $checkedConvert('save', (v) => v as bool?),
      );
      return val;
    }, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$RepeaterLoginParamsToJson(
  RepeaterLoginParams instance,
) => <String, dynamic>{
  'password': ?instance.password,
  'public_key': instance.publicKey,
  'save': ?instance.save,
};
