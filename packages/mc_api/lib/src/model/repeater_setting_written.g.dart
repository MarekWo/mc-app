// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_setting_written.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSettingWrittenCWProxy {
  RepeaterSettingWritten error(String? error);

  RepeaterSettingWritten message(String? message);

  RepeaterSettingWritten status(RepeaterSettingWrittenStatusEnum status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingWritten(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingWritten(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingWritten call({
    String? error,
    String? message,
    RepeaterSettingWrittenStatusEnum status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSettingWritten.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSettingWritten.copyWith.fieldName(...)`
class _$RepeaterSettingWrittenCWProxyImpl
    implements _$RepeaterSettingWrittenCWProxy {
  const _$RepeaterSettingWrittenCWProxyImpl(this._value);

  final RepeaterSettingWritten _value;

  @override
  RepeaterSettingWritten error(String? error) => this(error: error);

  @override
  RepeaterSettingWritten message(String? message) => this(message: message);

  @override
  RepeaterSettingWritten status(RepeaterSettingWrittenStatusEnum status) =>
      this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingWritten(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingWritten(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingWritten call({
    Object? error = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSettingWritten(
      error: error == const $CopyWithPlaceholder()
          ? _value.error
          // ignore: cast_nullable_to_non_nullable
          : error as String?,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as RepeaterSettingWrittenStatusEnum,
    );
  }
}

extension $RepeaterSettingWrittenCopyWith on RepeaterSettingWritten {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSettingWritten.copyWith(...)` or like so:`instanceOfRepeaterSettingWritten.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSettingWrittenCWProxy get copyWith =>
      _$RepeaterSettingWrittenCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSettingWritten _$RepeaterSettingWrittenFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterSettingWritten', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['error', 'message', 'status']);
  final val = RepeaterSettingWritten(
    error: $checkedConvert('error', (v) => v as String?),
    message: $checkedConvert('message', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$RepeaterSettingWrittenStatusEnumEnumMap,
        v,
        unknownValue: RepeaterSettingWrittenStatusEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$RepeaterSettingWrittenToJson(
  RepeaterSettingWritten instance,
) => <String, dynamic>{
  'error': instance.error,
  'message': instance.message,
  'status': _$RepeaterSettingWrittenStatusEnumEnumMap[instance.status]!,
};

const _$RepeaterSettingWrittenStatusEnumEnumMap = {
  RepeaterSettingWrittenStatusEnum.applied: 'applied',
  RepeaterSettingWrittenStatusEnum.rebootRequired: 'reboot_required',
  RepeaterSettingWrittenStatusEnum.unsupported: 'unsupported',
  RepeaterSettingWrittenStatusEnum.failed: 'failed',
  RepeaterSettingWrittenStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
