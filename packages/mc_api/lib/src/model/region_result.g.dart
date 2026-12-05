// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegionResultCWProxy {
  RegionResult regions(List<Region> regions);

  RegionResult warning(String? warning);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionResult call({List<Region> regions, String? warning});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegionResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegionResult.copyWith.fieldName(...)`
class _$RegionResultCWProxyImpl implements _$RegionResultCWProxy {
  const _$RegionResultCWProxyImpl(this._value);

  final RegionResult _value;

  @override
  RegionResult regions(List<Region> regions) => this(regions: regions);

  @override
  RegionResult warning(String? warning) => this(warning: warning);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionResult call({
    Object? regions = const $CopyWithPlaceholder(),
    Object? warning = const $CopyWithPlaceholder(),
  }) {
    return RegionResult(
      regions: regions == const $CopyWithPlaceholder()
          ? _value.regions
          // ignore: cast_nullable_to_non_nullable
          : regions as List<Region>,
      warning: warning == const $CopyWithPlaceholder()
          ? _value.warning
          // ignore: cast_nullable_to_non_nullable
          : warning as String?,
    );
  }
}

extension $RegionResultCopyWith on RegionResult {
  /// Returns a callable class that can be used as follows: `instanceOfRegionResult.copyWith(...)` or like so:`instanceOfRegionResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegionResultCWProxy get copyWith => _$RegionResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegionResult _$RegionResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegionResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['regions', 'warning']);
      final val = RegionResult(
        regions: $checkedConvert(
          'regions',
          (v) => (v as List<dynamic>)
              .map((e) => Region.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        warning: $checkedConvert('warning', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RegionResultToJson(RegionResult instance) =>
    <String, dynamic>{
      'regions': instance.regions.map((e) => e.toJson()).toList(),
      'warning': instance.warning,
    };
