// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_path.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SavedPathCWProxy {
  SavedPath hashSize(int hashSize);

  SavedPath id(int id);

  SavedPath label(String label);

  SavedPath order(int order);

  SavedPath path(String path);

  SavedPath primary(bool primary);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPath(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPath(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPath call({
    int hashSize,
    int id,
    String label,
    int order,
    String path,
    bool primary,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSavedPath.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSavedPath.copyWith.fieldName(...)`
class _$SavedPathCWProxyImpl implements _$SavedPathCWProxy {
  const _$SavedPathCWProxyImpl(this._value);

  final SavedPath _value;

  @override
  SavedPath hashSize(int hashSize) => this(hashSize: hashSize);

  @override
  SavedPath id(int id) => this(id: id);

  @override
  SavedPath label(String label) => this(label: label);

  @override
  SavedPath order(int order) => this(order: order);

  @override
  SavedPath path(String path) => this(path: path);

  @override
  SavedPath primary(bool primary) => this(primary: primary);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPath(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPath(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPath call({
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? order = const $CopyWithPlaceholder(),
    Object? path = const $CopyWithPlaceholder(),
    Object? primary = const $CopyWithPlaceholder(),
  }) {
    return SavedPath(
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as int,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      order: order == const $CopyWithPlaceholder()
          ? _value.order
          // ignore: cast_nullable_to_non_nullable
          : order as int,
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as String,
      primary: primary == const $CopyWithPlaceholder()
          ? _value.primary
          // ignore: cast_nullable_to_non_nullable
          : primary as bool,
    );
  }
}

extension $SavedPathCopyWith on SavedPath {
  /// Returns a callable class that can be used as follows: `instanceOfSavedPath.copyWith(...)` or like so:`instanceOfSavedPath.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SavedPathCWProxy get copyWith => _$SavedPathCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedPath _$SavedPathFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SavedPath', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'hash_size',
          'id',
          'label',
          'order',
          'path',
          'primary',
        ],
      );
      final val = SavedPath(
        hashSize: $checkedConvert('hash_size', (v) => (v as num).toInt()),
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        label: $checkedConvert('label', (v) => v as String),
        order: $checkedConvert('order', (v) => (v as num).toInt()),
        path: $checkedConvert('path', (v) => v as String),
        primary: $checkedConvert('primary', (v) => v as bool),
      );
      return val;
    }, fieldKeyMap: const {'hashSize': 'hash_size'});

Map<String, dynamic> _$SavedPathToJson(SavedPath instance) => <String, dynamic>{
  'hash_size': instance.hashSize,
  'id': instance.id,
  'label': instance.label,
  'order': instance.order,
  'path': instance.path,
  'primary': instance.primary,
};
