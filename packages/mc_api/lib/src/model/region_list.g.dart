// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegionListCWProxy {
  RegionList regions(List<Region> regions);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionList(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionList call({List<Region> regions});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegionList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegionList.copyWith.fieldName(...)`
class _$RegionListCWProxyImpl implements _$RegionListCWProxy {
  const _$RegionListCWProxyImpl(this._value);

  final RegionList _value;

  @override
  RegionList regions(List<Region> regions) => this(regions: regions);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionList(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionList call({Object? regions = const $CopyWithPlaceholder()}) {
    return RegionList(
      regions: regions == const $CopyWithPlaceholder()
          ? _value.regions
          // ignore: cast_nullable_to_non_nullable
          : regions as List<Region>,
    );
  }
}

extension $RegionListCopyWith on RegionList {
  /// Returns a callable class that can be used as follows: `instanceOfRegionList.copyWith(...)` or like so:`instanceOfRegionList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegionListCWProxy get copyWith => _$RegionListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegionList _$RegionListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegionList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['regions']);
      final val = RegionList(
        regions: $checkedConvert(
          'regions',
          (v) => (v as List<dynamic>)
              .map((e) => Region.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RegionListToJson(RegionList instance) =>
    <String, dynamic>{
      'regions': instance.regions.map((e) => e.toJson()).toList(),
    };
