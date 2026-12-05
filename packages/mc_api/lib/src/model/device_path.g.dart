// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_path.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DevicePathCWProxy {
  DevicePath hashSize(DevicePathHashSizeEnum? hashSize);

  DevicePath path(String path);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DevicePath(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DevicePath(...).copyWith(id: 12, name: "My name")
  /// ````
  DevicePath call({DevicePathHashSizeEnum? hashSize, String path});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDevicePath.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDevicePath.copyWith.fieldName(...)`
class _$DevicePathCWProxyImpl implements _$DevicePathCWProxy {
  const _$DevicePathCWProxyImpl(this._value);

  final DevicePath _value;

  @override
  DevicePath hashSize(DevicePathHashSizeEnum? hashSize) =>
      this(hashSize: hashSize);

  @override
  DevicePath path(String path) => this(path: path);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DevicePath(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DevicePath(...).copyWith(id: 12, name: "My name")
  /// ````
  DevicePath call({
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? path = const $CopyWithPlaceholder(),
  }) {
    return DevicePath(
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as DevicePathHashSizeEnum?,
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as String,
    );
  }
}

extension $DevicePathCopyWith on DevicePath {
  /// Returns a callable class that can be used as follows: `instanceOfDevicePath.copyWith(...)` or like so:`instanceOfDevicePath.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DevicePathCWProxy get copyWith => _$DevicePathCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevicePath _$DevicePathFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DevicePath', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['path']);
      final val = DevicePath(
        hashSize: $checkedConvert(
          'hash_size',
          (v) => $enumDecodeNullable(
            _$DevicePathHashSizeEnumEnumMap,
            v,
            unknownValue: DevicePathHashSizeEnum.unknownDefaultOpenApi,
          ),
        ),
        path: $checkedConvert('path', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'hashSize': 'hash_size'});

Map<String, dynamic> _$DevicePathToJson(DevicePath instance) =>
    <String, dynamic>{
      'hash_size': ?_$DevicePathHashSizeEnumEnumMap[instance.hashSize],
      'path': instance.path,
    };

const _$DevicePathHashSizeEnumEnumMap = {
  DevicePathHashSizeEnum.number1: 1,
  DevicePathHashSizeEnum.number2: 2,
  DevicePathHashSizeEnum.number3: 3,
  DevicePathHashSizeEnum.unknownDefaultOpenApi: 11184809,
};
