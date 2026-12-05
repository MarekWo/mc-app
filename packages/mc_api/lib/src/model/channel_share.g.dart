// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_share.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChannelShareCWProxy {
  ChannelShare key(String key);

  ChannelShare name(String name);

  ChannelShare region(String? region);

  ChannelShare uri(String uri);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelShare(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelShare(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelShare call({String key, String name, String? region, String uri});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChannelShare.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChannelShare.copyWith.fieldName(...)`
class _$ChannelShareCWProxyImpl implements _$ChannelShareCWProxy {
  const _$ChannelShareCWProxyImpl(this._value);

  final ChannelShare _value;

  @override
  ChannelShare key(String key) => this(key: key);

  @override
  ChannelShare name(String name) => this(name: name);

  @override
  ChannelShare region(String? region) => this(region: region);

  @override
  ChannelShare uri(String uri) => this(uri: uri);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelShare(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelShare(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelShare call({
    Object? key = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? region = const $CopyWithPlaceholder(),
    Object? uri = const $CopyWithPlaceholder(),
  }) {
    return ChannelShare(
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      region: region == const $CopyWithPlaceholder()
          ? _value.region
          // ignore: cast_nullable_to_non_nullable
          : region as String?,
      uri: uri == const $CopyWithPlaceholder()
          ? _value.uri
          // ignore: cast_nullable_to_non_nullable
          : uri as String,
    );
  }
}

extension $ChannelShareCopyWith on ChannelShare {
  /// Returns a callable class that can be used as follows: `instanceOfChannelShare.copyWith(...)` or like so:`instanceOfChannelShare.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChannelShareCWProxy get copyWith => _$ChannelShareCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChannelShare _$ChannelShareFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChannelShare', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['key', 'name', 'region', 'uri']);
      final val = ChannelShare(
        key: $checkedConvert('key', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        region: $checkedConvert('region', (v) => v as String?),
        uri: $checkedConvert('uri', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ChannelShareToJson(ChannelShare instance) =>
    <String, dynamic>{
      'key': instance.key,
      'name': instance.name,
      'region': instance.region,
      'uri': instance.uri,
    };
