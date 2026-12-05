// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_path_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SavedPathCreateCWProxy {
  SavedPathCreate hashSize(SavedPathCreateHashSizeEnum? hashSize);

  SavedPathCreate label(String? label);

  SavedPathCreate path(String path);

  SavedPathCreate primary(bool? primary);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathCreate call({
    SavedPathCreateHashSizeEnum? hashSize,
    String? label,
    String path,
    bool? primary,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSavedPathCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSavedPathCreate.copyWith.fieldName(...)`
class _$SavedPathCreateCWProxyImpl implements _$SavedPathCreateCWProxy {
  const _$SavedPathCreateCWProxyImpl(this._value);

  final SavedPathCreate _value;

  @override
  SavedPathCreate hashSize(SavedPathCreateHashSizeEnum? hashSize) =>
      this(hashSize: hashSize);

  @override
  SavedPathCreate label(String? label) => this(label: label);

  @override
  SavedPathCreate path(String path) => this(path: path);

  @override
  SavedPathCreate primary(bool? primary) => this(primary: primary);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathCreate call({
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? path = const $CopyWithPlaceholder(),
    Object? primary = const $CopyWithPlaceholder(),
  }) {
    return SavedPathCreate(
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as SavedPathCreateHashSizeEnum?,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String?,
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as String,
      primary: primary == const $CopyWithPlaceholder()
          ? _value.primary
          // ignore: cast_nullable_to_non_nullable
          : primary as bool?,
    );
  }
}

extension $SavedPathCreateCopyWith on SavedPathCreate {
  /// Returns a callable class that can be used as follows: `instanceOfSavedPathCreate.copyWith(...)` or like so:`instanceOfSavedPathCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SavedPathCreateCWProxy get copyWith => _$SavedPathCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedPathCreate _$SavedPathCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SavedPathCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['path']);
      final val = SavedPathCreate(
        hashSize: $checkedConvert(
          'hash_size',
          (v) => $enumDecodeNullable(
            _$SavedPathCreateHashSizeEnumEnumMap,
            v,
            unknownValue: SavedPathCreateHashSizeEnum.unknownDefaultOpenApi,
          ),
        ),
        label: $checkedConvert('label', (v) => v as String?),
        path: $checkedConvert('path', (v) => v as String),
        primary: $checkedConvert('primary', (v) => v as bool?),
      );
      return val;
    }, fieldKeyMap: const {'hashSize': 'hash_size'});

Map<String, dynamic> _$SavedPathCreateToJson(SavedPathCreate instance) =>
    <String, dynamic>{
      'hash_size': ?_$SavedPathCreateHashSizeEnumEnumMap[instance.hashSize],
      'label': ?instance.label,
      'path': instance.path,
      'primary': ?instance.primary,
    };

const _$SavedPathCreateHashSizeEnumEnumMap = {
  SavedPathCreateHashSizeEnum.number1: 1,
  SavedPathCreateHashSizeEnum.number2: 2,
  SavedPathCreateHashSizeEnum.number3: 3,
  SavedPathCreateHashSizeEnum.unknownDefaultOpenApi: 11184809,
};
