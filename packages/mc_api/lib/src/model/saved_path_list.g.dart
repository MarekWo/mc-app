// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_path_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SavedPathListCWProxy {
  SavedPathList paths(List<SavedPath> paths);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathList(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathList call({List<SavedPath> paths});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSavedPathList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSavedPathList.copyWith.fieldName(...)`
class _$SavedPathListCWProxyImpl implements _$SavedPathListCWProxy {
  const _$SavedPathListCWProxyImpl(this._value);

  final SavedPathList _value;

  @override
  SavedPathList paths(List<SavedPath> paths) => this(paths: paths);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathList(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathList call({Object? paths = const $CopyWithPlaceholder()}) {
    return SavedPathList(
      paths: paths == const $CopyWithPlaceholder()
          ? _value.paths
          // ignore: cast_nullable_to_non_nullable
          : paths as List<SavedPath>,
    );
  }
}

extension $SavedPathListCopyWith on SavedPathList {
  /// Returns a callable class that can be used as follows: `instanceOfSavedPathList.copyWith(...)` or like so:`instanceOfSavedPathList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SavedPathListCWProxy get copyWith => _$SavedPathListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedPathList _$SavedPathListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SavedPathList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['paths']);
      final val = SavedPathList(
        paths: $checkedConvert(
          'paths',
          (v) => (v as List<dynamic>)
              .map((e) => SavedPath.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SavedPathListToJson(SavedPathList instance) =>
    <String, dynamic>{'paths': instance.paths.map((e) => e.toJson()).toList()};
