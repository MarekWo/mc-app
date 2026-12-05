// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChannelCreateCWProxy {
  ChannelCreate key(String? key);

  ChannelCreate name(String name);

  ChannelCreate region(String? region);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelCreate call({String? key, String name, String? region});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChannelCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChannelCreate.copyWith.fieldName(...)`
class _$ChannelCreateCWProxyImpl implements _$ChannelCreateCWProxy {
  const _$ChannelCreateCWProxyImpl(this._value);

  final ChannelCreate _value;

  @override
  ChannelCreate key(String? key) => this(key: key);

  @override
  ChannelCreate name(String name) => this(name: name);

  @override
  ChannelCreate region(String? region) => this(region: region);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelCreate call({
    Object? key = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? region = const $CopyWithPlaceholder(),
  }) {
    return ChannelCreate(
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      region: region == const $CopyWithPlaceholder()
          ? _value.region
          // ignore: cast_nullable_to_non_nullable
          : region as String?,
    );
  }
}

extension $ChannelCreateCopyWith on ChannelCreate {
  /// Returns a callable class that can be used as follows: `instanceOfChannelCreate.copyWith(...)` or like so:`instanceOfChannelCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChannelCreateCWProxy get copyWith => _$ChannelCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChannelCreate _$ChannelCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChannelCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = ChannelCreate(
        key: $checkedConvert('key', (v) => v as String?),
        name: $checkedConvert('name', (v) => v as String),
        region: $checkedConvert('region', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ChannelCreateToJson(ChannelCreate instance) =>
    <String, dynamic>{
      'key': ?instance.key,
      'name': instance.name,
      'region': ?instance.region,
    };
