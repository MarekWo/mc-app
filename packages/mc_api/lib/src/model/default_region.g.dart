// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'default_region.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DefaultRegionCWProxy {
  DefaultRegion id(int id);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DefaultRegion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DefaultRegion(...).copyWith(id: 12, name: "My name")
  /// ````
  DefaultRegion call({int id});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDefaultRegion.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDefaultRegion.copyWith.fieldName(...)`
class _$DefaultRegionCWProxyImpl implements _$DefaultRegionCWProxy {
  const _$DefaultRegionCWProxyImpl(this._value);

  final DefaultRegion _value;

  @override
  DefaultRegion id(int id) => this(id: id);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DefaultRegion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DefaultRegion(...).copyWith(id: 12, name: "My name")
  /// ````
  DefaultRegion call({Object? id = const $CopyWithPlaceholder()}) {
    return DefaultRegion(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
    );
  }
}

extension $DefaultRegionCopyWith on DefaultRegion {
  /// Returns a callable class that can be used as follows: `instanceOfDefaultRegion.copyWith(...)` or like so:`instanceOfDefaultRegion.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DefaultRegionCWProxy get copyWith => _$DefaultRegionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DefaultRegion _$DefaultRegionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DefaultRegion', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id']);
      final val = DefaultRegion(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$DefaultRegionToJson(DefaultRegion instance) =>
    <String, dynamic>{'id': instance.id};
