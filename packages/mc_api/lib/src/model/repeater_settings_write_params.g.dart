// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_settings_write_params.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSettingsWriteParamsCWProxy {
  RepeaterSettingsWriteParams publicKey(String publicKey);

  RepeaterSettingsWriteParams values(Map<String, Object?> values);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsWriteParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsWriteParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsWriteParams call({
    String publicKey,
    Map<String, Object?> values,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSettingsWriteParams.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSettingsWriteParams.copyWith.fieldName(...)`
class _$RepeaterSettingsWriteParamsCWProxyImpl
    implements _$RepeaterSettingsWriteParamsCWProxy {
  const _$RepeaterSettingsWriteParamsCWProxyImpl(this._value);

  final RepeaterSettingsWriteParams _value;

  @override
  RepeaterSettingsWriteParams publicKey(String publicKey) =>
      this(publicKey: publicKey);

  @override
  RepeaterSettingsWriteParams values(Map<String, Object?> values) =>
      this(values: values);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsWriteParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsWriteParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsWriteParams call({
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? values = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSettingsWriteParams(
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
      values: values == const $CopyWithPlaceholder()
          ? _value.values
          // ignore: cast_nullable_to_non_nullable
          : values as Map<String, Object?>,
    );
  }
}

extension $RepeaterSettingsWriteParamsCopyWith on RepeaterSettingsWriteParams {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSettingsWriteParams.copyWith(...)` or like so:`instanceOfRepeaterSettingsWriteParams.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSettingsWriteParamsCWProxy get copyWith =>
      _$RepeaterSettingsWriteParamsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSettingsWriteParams _$RepeaterSettingsWriteParamsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterSettingsWriteParams', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['public_key', 'values']);
  final val = RepeaterSettingsWriteParams(
    publicKey: $checkedConvert('public_key', (v) => v as String),
    values: $checkedConvert('values', (v) => v as Map<String, dynamic>),
  );
  return val;
}, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$RepeaterSettingsWriteParamsToJson(
  RepeaterSettingsWriteParams instance,
) => <String, dynamic>{
  'public_key': instance.publicKey,
  'values': instance.values,
};
