// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_path_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SavedPathUpdateCWProxy {
  SavedPathUpdate hashSize(SavedPathUpdateHashSizeEnum? hashSize);

  SavedPathUpdate label(String? label);

  SavedPathUpdate path(String? path);

  SavedPathUpdate primary(bool? primary);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathUpdate call({
    SavedPathUpdateHashSizeEnum? hashSize,
    String? label,
    String? path,
    bool? primary,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSavedPathUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSavedPathUpdate.copyWith.fieldName(...)`
class _$SavedPathUpdateCWProxyImpl implements _$SavedPathUpdateCWProxy {
  const _$SavedPathUpdateCWProxyImpl(this._value);

  final SavedPathUpdate _value;

  @override
  SavedPathUpdate hashSize(SavedPathUpdateHashSizeEnum? hashSize) =>
      this(hashSize: hashSize);

  @override
  SavedPathUpdate label(String? label) => this(label: label);

  @override
  SavedPathUpdate path(String? path) => this(path: path);

  @override
  SavedPathUpdate primary(bool? primary) => this(primary: primary);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathUpdate call({
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? path = const $CopyWithPlaceholder(),
    Object? primary = const $CopyWithPlaceholder(),
  }) {
    return SavedPathUpdate(
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as SavedPathUpdateHashSizeEnum?,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String?,
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as String?,
      primary: primary == const $CopyWithPlaceholder()
          ? _value.primary
          // ignore: cast_nullable_to_non_nullable
          : primary as bool?,
    );
  }
}

extension $SavedPathUpdateCopyWith on SavedPathUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfSavedPathUpdate.copyWith(...)` or like so:`instanceOfSavedPathUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SavedPathUpdateCWProxy get copyWith => _$SavedPathUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedPathUpdate _$SavedPathUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SavedPathUpdate', json, ($checkedConvert) {
      final val = SavedPathUpdate(
        hashSize: $checkedConvert(
          'hash_size',
          (v) => $enumDecodeNullable(
            _$SavedPathUpdateHashSizeEnumEnumMap,
            v,
            unknownValue: SavedPathUpdateHashSizeEnum.unknownDefaultOpenApi,
          ),
        ),
        label: $checkedConvert('label', (v) => v as String?),
        path: $checkedConvert('path', (v) => v as String?),
        primary: $checkedConvert('primary', (v) => v as bool?),
      );
      return val;
    }, fieldKeyMap: const {'hashSize': 'hash_size'});

Map<String, dynamic> _$SavedPathUpdateToJson(SavedPathUpdate instance) =>
    <String, dynamic>{
      'hash_size': ?_$SavedPathUpdateHashSizeEnumEnumMap[instance.hashSize],
      'label': ?instance.label,
      'path': ?instance.path,
      'primary': ?instance.primary,
    };

const _$SavedPathUpdateHashSizeEnumEnumMap = {
  SavedPathUpdateHashSizeEnum.number1: 1,
  SavedPathUpdateHashSizeEnum.number2: 2,
  SavedPathUpdateHashSizeEnum.number3: 3,
  SavedPathUpdateHashSizeEnum.unknownDefaultOpenApi: 11184809,
};
