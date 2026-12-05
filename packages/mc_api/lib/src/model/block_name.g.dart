// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_name.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BlockNameCWProxy {
  BlockName name(String name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockName(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockName(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockName call({String name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBlockName.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBlockName.copyWith.fieldName(...)`
class _$BlockNameCWProxyImpl implements _$BlockNameCWProxy {
  const _$BlockNameCWProxyImpl(this._value);

  final BlockName _value;

  @override
  BlockName name(String name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockName(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockName(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockName call({Object? name = const $CopyWithPlaceholder()}) {
    return BlockName(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $BlockNameCopyWith on BlockName {
  /// Returns a callable class that can be used as follows: `instanceOfBlockName.copyWith(...)` or like so:`instanceOfBlockName.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BlockNameCWProxy get copyWith => _$BlockNameCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockName _$BlockNameFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BlockName', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = BlockName(name: $checkedConvert('name', (v) => v as String));
      return val;
    });

Map<String, dynamic> _$BlockNameToJson(BlockName instance) => <String, dynamic>{
  'name': instance.name,
};
