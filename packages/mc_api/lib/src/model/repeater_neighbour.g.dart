// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_neighbour.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterNeighbourCWProxy {
  RepeaterNeighbour lat(num? lat);

  RepeaterNeighbour lon(num? lon);

  RepeaterNeighbour name(String? name);

  RepeaterNeighbour prefix(String prefix);

  RepeaterNeighbour secsAgo(num? secsAgo);

  RepeaterNeighbour snr(num? snr);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighbour(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighbour(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighbour call({
    num? lat,
    num? lon,
    String? name,
    String prefix,
    num? secsAgo,
    num? snr,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterNeighbour.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterNeighbour.copyWith.fieldName(...)`
class _$RepeaterNeighbourCWProxyImpl implements _$RepeaterNeighbourCWProxy {
  const _$RepeaterNeighbourCWProxyImpl(this._value);

  final RepeaterNeighbour _value;

  @override
  RepeaterNeighbour lat(num? lat) => this(lat: lat);

  @override
  RepeaterNeighbour lon(num? lon) => this(lon: lon);

  @override
  RepeaterNeighbour name(String? name) => this(name: name);

  @override
  RepeaterNeighbour prefix(String prefix) => this(prefix: prefix);

  @override
  RepeaterNeighbour secsAgo(num? secsAgo) => this(secsAgo: secsAgo);

  @override
  RepeaterNeighbour snr(num? snr) => this(snr: snr);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighbour(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighbour(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighbour call({
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? prefix = const $CopyWithPlaceholder(),
    Object? secsAgo = const $CopyWithPlaceholder(),
    Object? snr = const $CopyWithPlaceholder(),
  }) {
    return RepeaterNeighbour(
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num?,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      prefix: prefix == const $CopyWithPlaceholder()
          ? _value.prefix
          // ignore: cast_nullable_to_non_nullable
          : prefix as String,
      secsAgo: secsAgo == const $CopyWithPlaceholder()
          ? _value.secsAgo
          // ignore: cast_nullable_to_non_nullable
          : secsAgo as num?,
      snr: snr == const $CopyWithPlaceholder()
          ? _value.snr
          // ignore: cast_nullable_to_non_nullable
          : snr as num?,
    );
  }
}

extension $RepeaterNeighbourCopyWith on RepeaterNeighbour {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterNeighbour.copyWith(...)` or like so:`instanceOfRepeaterNeighbour.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterNeighbourCWProxy get copyWith =>
      _$RepeaterNeighbourCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterNeighbour _$RepeaterNeighbourFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterNeighbour', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['lat', 'lon', 'name', 'prefix', 'secs_ago', 'snr'],
      );
      final val = RepeaterNeighbour(
        lat: $checkedConvert('lat', (v) => v as num?),
        lon: $checkedConvert('lon', (v) => v as num?),
        name: $checkedConvert('name', (v) => v as String?),
        prefix: $checkedConvert('prefix', (v) => v as String),
        secsAgo: $checkedConvert('secs_ago', (v) => v as num?),
        snr: $checkedConvert('snr', (v) => v as num?),
      );
      return val;
    }, fieldKeyMap: const {'secsAgo': 'secs_ago'});

Map<String, dynamic> _$RepeaterNeighbourToJson(RepeaterNeighbour instance) =>
    <String, dynamic>{
      'lat': instance.lat,
      'lon': instance.lon,
      'name': instance.name,
      'prefix': instance.prefix,
      'secs_ago': instance.secsAgo,
      'snr': instance.snr,
    };
