// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_clock_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterClockResultCWProxy {
  RepeaterClockResult offset(int offset);

  RepeaterClockResult repeaterTime(int repeaterTime);

  RepeaterClockResult serverTime(int serverTime);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterClockResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterClockResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterClockResult call({int offset, int repeaterTime, int serverTime});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterClockResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterClockResult.copyWith.fieldName(...)`
class _$RepeaterClockResultCWProxyImpl implements _$RepeaterClockResultCWProxy {
  const _$RepeaterClockResultCWProxyImpl(this._value);

  final RepeaterClockResult _value;

  @override
  RepeaterClockResult offset(int offset) => this(offset: offset);

  @override
  RepeaterClockResult repeaterTime(int repeaterTime) =>
      this(repeaterTime: repeaterTime);

  @override
  RepeaterClockResult serverTime(int serverTime) =>
      this(serverTime: serverTime);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterClockResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterClockResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterClockResult call({
    Object? offset = const $CopyWithPlaceholder(),
    Object? repeaterTime = const $CopyWithPlaceholder(),
    Object? serverTime = const $CopyWithPlaceholder(),
  }) {
    return RepeaterClockResult(
      offset: offset == const $CopyWithPlaceholder()
          ? _value.offset
          // ignore: cast_nullable_to_non_nullable
          : offset as int,
      repeaterTime: repeaterTime == const $CopyWithPlaceholder()
          ? _value.repeaterTime
          // ignore: cast_nullable_to_non_nullable
          : repeaterTime as int,
      serverTime: serverTime == const $CopyWithPlaceholder()
          ? _value.serverTime
          // ignore: cast_nullable_to_non_nullable
          : serverTime as int,
    );
  }
}

extension $RepeaterClockResultCopyWith on RepeaterClockResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterClockResult.copyWith(...)` or like so:`instanceOfRepeaterClockResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterClockResultCWProxy get copyWith =>
      _$RepeaterClockResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterClockResult _$RepeaterClockResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RepeaterClockResult',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['offset', 'repeater_time', 'server_time'],
        );
        final val = RepeaterClockResult(
          offset: $checkedConvert('offset', (v) => (v as num).toInt()),
          repeaterTime: $checkedConvert(
            'repeater_time',
            (v) => (v as num).toInt(),
          ),
          serverTime: $checkedConvert('server_time', (v) => (v as num).toInt()),
        );
        return val;
      },
      fieldKeyMap: const {
        'repeaterTime': 'repeater_time',
        'serverTime': 'server_time',
      },
    );

Map<String, dynamic> _$RepeaterClockResultToJson(
  RepeaterClockResult instance,
) => <String, dynamic>{
  'offset': instance.offset,
  'repeater_time': instance.repeaterTime,
  'server_time': instance.serverTime,
};
