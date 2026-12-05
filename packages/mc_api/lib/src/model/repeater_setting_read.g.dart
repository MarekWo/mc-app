// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_setting_read.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSettingReadCWProxy {
  RepeaterSettingRead error(String? error);

  RepeaterSettingRead status(RepeaterSettingReadStatusEnum status);

  RepeaterSettingRead value(String? value);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingRead(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingRead(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingRead call({
    String? error,
    RepeaterSettingReadStatusEnum status,
    String? value,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSettingRead.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSettingRead.copyWith.fieldName(...)`
class _$RepeaterSettingReadCWProxyImpl implements _$RepeaterSettingReadCWProxy {
  const _$RepeaterSettingReadCWProxyImpl(this._value);

  final RepeaterSettingRead _value;

  @override
  RepeaterSettingRead error(String? error) => this(error: error);

  @override
  RepeaterSettingRead status(RepeaterSettingReadStatusEnum status) =>
      this(status: status);

  @override
  RepeaterSettingRead value(String? value) => this(value: value);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingRead(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingRead(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingRead call({
    Object? error = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? value = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSettingRead(
      error: error == const $CopyWithPlaceholder()
          ? _value.error
          // ignore: cast_nullable_to_non_nullable
          : error as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as RepeaterSettingReadStatusEnum,
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as String?,
    );
  }
}

extension $RepeaterSettingReadCopyWith on RepeaterSettingRead {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSettingRead.copyWith(...)` or like so:`instanceOfRepeaterSettingRead.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSettingReadCWProxy get copyWith =>
      _$RepeaterSettingReadCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSettingRead _$RepeaterSettingReadFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterSettingRead', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['error', 'status', 'value']);
      final val = RepeaterSettingRead(
        error: $checkedConvert('error', (v) => v as String?),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$RepeaterSettingReadStatusEnumEnumMap,
            v,
            unknownValue: RepeaterSettingReadStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        value: $checkedConvert('value', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RepeaterSettingReadToJson(
  RepeaterSettingRead instance,
) => <String, dynamic>{
  'error': instance.error,
  'status': _$RepeaterSettingReadStatusEnumEnumMap[instance.status]!,
  'value': instance.value,
};

const _$RepeaterSettingReadStatusEnumEnumMap = {
  RepeaterSettingReadStatusEnum.valueRead: 'value',
  RepeaterSettingReadStatusEnum.unsupported: 'unsupported',
  RepeaterSettingReadStatusEnum.failed: 'failed',
  RepeaterSettingReadStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
