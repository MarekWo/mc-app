// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegionCWProxy {
  Region id(int id);

  Region isDefault(bool isDefault);

  Region name(String name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Region(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Region(...).copyWith(id: 12, name: "My name")
  /// ````
  Region call({int id, bool isDefault, String name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegion.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegion.copyWith.fieldName(...)`
class _$RegionCWProxyImpl implements _$RegionCWProxy {
  const _$RegionCWProxyImpl(this._value);

  final Region _value;

  @override
  Region id(int id) => this(id: id);

  @override
  Region isDefault(bool isDefault) => this(isDefault: isDefault);

  @override
  Region name(String name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Region(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Region(...).copyWith(id: 12, name: "My name")
  /// ````
  Region call({
    Object? id = const $CopyWithPlaceholder(),
    Object? isDefault = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return Region(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
      isDefault: isDefault == const $CopyWithPlaceholder()
          ? _value.isDefault
          // ignore: cast_nullable_to_non_nullable
          : isDefault as bool,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $RegionCopyWith on Region {
  /// Returns a callable class that can be used as follows: `instanceOfRegion.copyWith(...)` or like so:`instanceOfRegion.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegionCWProxy get copyWith => _$RegionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Region _$RegionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Region', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'is_default', 'name']);
      final val = Region(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        isDefault: $checkedConvert('is_default', (v) => v as bool),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'isDefault': 'is_default'});

Map<String, dynamic> _$RegionToJson(Region instance) => <String, dynamic>{
  'id': instance.id,
  'is_default': instance.isDefault,
  'name': instance.name,
};
