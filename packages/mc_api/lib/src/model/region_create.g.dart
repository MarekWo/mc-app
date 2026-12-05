// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegionCreateCWProxy {
  RegionCreate name(String name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionCreate call({String name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegionCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegionCreate.copyWith.fieldName(...)`
class _$RegionCreateCWProxyImpl implements _$RegionCreateCWProxy {
  const _$RegionCreateCWProxyImpl(this._value);

  final RegionCreate _value;

  @override
  RegionCreate name(String name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionCreate call({Object? name = const $CopyWithPlaceholder()}) {
    return RegionCreate(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $RegionCreateCopyWith on RegionCreate {
  /// Returns a callable class that can be used as follows: `instanceOfRegionCreate.copyWith(...)` or like so:`instanceOfRegionCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegionCreateCWProxy get copyWith => _$RegionCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegionCreate _$RegionCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegionCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = RegionCreate(
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RegionCreateToJson(RegionCreate instance) =>
    <String, dynamic>{'name': instance.name};
