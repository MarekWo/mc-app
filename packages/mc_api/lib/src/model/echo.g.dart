// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'echo.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EchoCWProxy {
  Echo direction(EchoDirectionEnum direction);

  Echo hashSize(int? hashSize);

  Echo hops(int? hops);

  Echo path(String? path);

  Echo rssi(int? rssi);

  Echo snr(num? snr);

  Echo ts(int? ts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Echo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Echo(...).copyWith(id: 12, name: "My name")
  /// ````
  Echo call({
    EchoDirectionEnum direction,
    int? hashSize,
    int? hops,
    String? path,
    int? rssi,
    num? snr,
    int? ts,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEcho.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEcho.copyWith.fieldName(...)`
class _$EchoCWProxyImpl implements _$EchoCWProxy {
  const _$EchoCWProxyImpl(this._value);

  final Echo _value;

  @override
  Echo direction(EchoDirectionEnum direction) => this(direction: direction);

  @override
  Echo hashSize(int? hashSize) => this(hashSize: hashSize);

  @override
  Echo hops(int? hops) => this(hops: hops);

  @override
  Echo path(String? path) => this(path: path);

  @override
  Echo rssi(int? rssi) => this(rssi: rssi);

  @override
  Echo snr(num? snr) => this(snr: snr);

  @override
  Echo ts(int? ts) => this(ts: ts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Echo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Echo(...).copyWith(id: 12, name: "My name")
  /// ````
  Echo call({
    Object? direction = const $CopyWithPlaceholder(),
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? hops = const $CopyWithPlaceholder(),
    Object? path = const $CopyWithPlaceholder(),
    Object? rssi = const $CopyWithPlaceholder(),
    Object? snr = const $CopyWithPlaceholder(),
    Object? ts = const $CopyWithPlaceholder(),
  }) {
    return Echo(
      direction: direction == const $CopyWithPlaceholder()
          ? _value.direction
          // ignore: cast_nullable_to_non_nullable
          : direction as EchoDirectionEnum,
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as int?,
      hops: hops == const $CopyWithPlaceholder()
          ? _value.hops
          // ignore: cast_nullable_to_non_nullable
          : hops as int?,
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as String?,
      rssi: rssi == const $CopyWithPlaceholder()
          ? _value.rssi
          // ignore: cast_nullable_to_non_nullable
          : rssi as int?,
      snr: snr == const $CopyWithPlaceholder()
          ? _value.snr
          // ignore: cast_nullable_to_non_nullable
          : snr as num?,
      ts: ts == const $CopyWithPlaceholder()
          ? _value.ts
          // ignore: cast_nullable_to_non_nullable
          : ts as int?,
    );
  }
}

extension $EchoCopyWith on Echo {
  /// Returns a callable class that can be used as follows: `instanceOfEcho.copyWith(...)` or like so:`instanceOfEcho.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EchoCWProxy get copyWith => _$EchoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Echo _$EchoFromJson(Map<String, dynamic> json) => $checkedCreate('Echo', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['direction', 'hash_size', 'hops', 'path', 'snr', 'ts'],
  );
  final val = Echo(
    direction: $checkedConvert(
      'direction',
      (v) => $enumDecode(
        _$EchoDirectionEnumEnumMap,
        v,
        unknownValue: EchoDirectionEnum.unknownDefaultOpenApi,
      ),
    ),
    hashSize: $checkedConvert('hash_size', (v) => (v as num?)?.toInt()),
    hops: $checkedConvert('hops', (v) => (v as num?)?.toInt()),
    path: $checkedConvert('path', (v) => v as String?),
    rssi: $checkedConvert('rssi', (v) => (v as num?)?.toInt()),
    snr: $checkedConvert('snr', (v) => v as num?),
    ts: $checkedConvert('ts', (v) => (v as num?)?.toInt()),
  );
  return val;
}, fieldKeyMap: const {'hashSize': 'hash_size'});

Map<String, dynamic> _$EchoToJson(Echo instance) => <String, dynamic>{
  'direction': _$EchoDirectionEnumEnumMap[instance.direction]!,
  'hash_size': instance.hashSize,
  'hops': instance.hops,
  'path': instance.path,
  'rssi': ?instance.rssi,
  'snr': instance.snr,
  'ts': instance.ts,
};

const _$EchoDirectionEnumEnumMap = {
  EchoDirectionEnum.incoming: 'incoming',
  EchoDirectionEnum.sent: 'sent',
  EchoDirectionEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
