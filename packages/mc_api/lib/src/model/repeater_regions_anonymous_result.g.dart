// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_regions_anonymous_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterRegionsAnonymousResultCWProxy {
  RepeaterRegionsAnonymousResult regions(List<String> regions);

  RepeaterRegionsAnonymousResult repeaterTime(int repeaterTime);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionsAnonymousResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionsAnonymousResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionsAnonymousResult call({List<String> regions, int repeaterTime});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterRegionsAnonymousResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterRegionsAnonymousResult.copyWith.fieldName(...)`
class _$RepeaterRegionsAnonymousResultCWProxyImpl
    implements _$RepeaterRegionsAnonymousResultCWProxy {
  const _$RepeaterRegionsAnonymousResultCWProxyImpl(this._value);

  final RepeaterRegionsAnonymousResult _value;

  @override
  RepeaterRegionsAnonymousResult regions(List<String> regions) =>
      this(regions: regions);

  @override
  RepeaterRegionsAnonymousResult repeaterTime(int repeaterTime) =>
      this(repeaterTime: repeaterTime);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionsAnonymousResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionsAnonymousResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionsAnonymousResult call({
    Object? regions = const $CopyWithPlaceholder(),
    Object? repeaterTime = const $CopyWithPlaceholder(),
  }) {
    return RepeaterRegionsAnonymousResult(
      regions: regions == const $CopyWithPlaceholder()
          ? _value.regions
          // ignore: cast_nullable_to_non_nullable
          : regions as List<String>,
      repeaterTime: repeaterTime == const $CopyWithPlaceholder()
          ? _value.repeaterTime
          // ignore: cast_nullable_to_non_nullable
          : repeaterTime as int,
    );
  }
}

extension $RepeaterRegionsAnonymousResultCopyWith
    on RepeaterRegionsAnonymousResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterRegionsAnonymousResult.copyWith(...)` or like so:`instanceOfRepeaterRegionsAnonymousResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterRegionsAnonymousResultCWProxy get copyWith =>
      _$RepeaterRegionsAnonymousResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterRegionsAnonymousResult _$RepeaterRegionsAnonymousResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterRegionsAnonymousResult',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['regions', 'repeater_time']);
    final val = RepeaterRegionsAnonymousResult(
      regions: $checkedConvert(
        'regions',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      repeaterTime: $checkedConvert('repeater_time', (v) => (v as num).toInt()),
    );
    return val;
  },
  fieldKeyMap: const {'repeaterTime': 'repeater_time'},
);

Map<String, dynamic> _$RepeaterRegionsAnonymousResultToJson(
  RepeaterRegionsAnonymousResult instance,
) => <String, dynamic>{
  'regions': instance.regions,
  'repeater_time': instance.repeaterTime,
};
