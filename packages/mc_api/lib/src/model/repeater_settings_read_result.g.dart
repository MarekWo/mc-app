// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_settings_read_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSettingsReadResultCWProxy {
  RepeaterSettingsReadResult fields(Map<String, RepeaterSettingRead> fields);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsReadResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsReadResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsReadResult call({Map<String, RepeaterSettingRead> fields});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSettingsReadResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSettingsReadResult.copyWith.fieldName(...)`
class _$RepeaterSettingsReadResultCWProxyImpl
    implements _$RepeaterSettingsReadResultCWProxy {
  const _$RepeaterSettingsReadResultCWProxyImpl(this._value);

  final RepeaterSettingsReadResult _value;

  @override
  RepeaterSettingsReadResult fields(Map<String, RepeaterSettingRead> fields) =>
      this(fields: fields);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsReadResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsReadResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsReadResult call({
    Object? fields = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSettingsReadResult(
      fields: fields == const $CopyWithPlaceholder()
          ? _value.fields
          // ignore: cast_nullable_to_non_nullable
          : fields as Map<String, RepeaterSettingRead>,
    );
  }
}

extension $RepeaterSettingsReadResultCopyWith on RepeaterSettingsReadResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSettingsReadResult.copyWith(...)` or like so:`instanceOfRepeaterSettingsReadResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSettingsReadResultCWProxy get copyWith =>
      _$RepeaterSettingsReadResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSettingsReadResult _$RepeaterSettingsReadResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterSettingsReadResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fields']);
  final val = RepeaterSettingsReadResult(
    fields: $checkedConvert(
      'fields',
      (v) => (v as Map<String, dynamic>).map(
        (k, e) => MapEntry(
          k,
          RepeaterSettingRead.fromJson(e as Map<String, dynamic>),
        ),
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$RepeaterSettingsReadResultToJson(
  RepeaterSettingsReadResult instance,
) => <String, dynamic>{
  'fields': instance.fields.map((k, e) => MapEntry(k, e.toJson())),
};
