// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_dm_retry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsDmRetryCWProxy {
  SettingsDmRetry directFloodRetries(int directFloodRetries);

  SettingsDmRetry directInterval(int directInterval);

  SettingsDmRetry directMaxRetries(int directMaxRetries);

  SettingsDmRetry floodInterval(int floodInterval);

  SettingsDmRetry floodMaxRetries(int floodMaxRetries);

  SettingsDmRetry gracePeriod(int gracePeriod);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsDmRetry(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsDmRetry(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsDmRetry call({
    int directFloodRetries,
    int directInterval,
    int directMaxRetries,
    int floodInterval,
    int floodMaxRetries,
    int gracePeriod,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsDmRetry.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsDmRetry.copyWith.fieldName(...)`
class _$SettingsDmRetryCWProxyImpl implements _$SettingsDmRetryCWProxy {
  const _$SettingsDmRetryCWProxyImpl(this._value);

  final SettingsDmRetry _value;

  @override
  SettingsDmRetry directFloodRetries(int directFloodRetries) =>
      this(directFloodRetries: directFloodRetries);

  @override
  SettingsDmRetry directInterval(int directInterval) =>
      this(directInterval: directInterval);

  @override
  SettingsDmRetry directMaxRetries(int directMaxRetries) =>
      this(directMaxRetries: directMaxRetries);

  @override
  SettingsDmRetry floodInterval(int floodInterval) =>
      this(floodInterval: floodInterval);

  @override
  SettingsDmRetry floodMaxRetries(int floodMaxRetries) =>
      this(floodMaxRetries: floodMaxRetries);

  @override
  SettingsDmRetry gracePeriod(int gracePeriod) =>
      this(gracePeriod: gracePeriod);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsDmRetry(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsDmRetry(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsDmRetry call({
    Object? directFloodRetries = const $CopyWithPlaceholder(),
    Object? directInterval = const $CopyWithPlaceholder(),
    Object? directMaxRetries = const $CopyWithPlaceholder(),
    Object? floodInterval = const $CopyWithPlaceholder(),
    Object? floodMaxRetries = const $CopyWithPlaceholder(),
    Object? gracePeriod = const $CopyWithPlaceholder(),
  }) {
    return SettingsDmRetry(
      directFloodRetries: directFloodRetries == const $CopyWithPlaceholder()
          ? _value.directFloodRetries
          // ignore: cast_nullable_to_non_nullable
          : directFloodRetries as int,
      directInterval: directInterval == const $CopyWithPlaceholder()
          ? _value.directInterval
          // ignore: cast_nullable_to_non_nullable
          : directInterval as int,
      directMaxRetries: directMaxRetries == const $CopyWithPlaceholder()
          ? _value.directMaxRetries
          // ignore: cast_nullable_to_non_nullable
          : directMaxRetries as int,
      floodInterval: floodInterval == const $CopyWithPlaceholder()
          ? _value.floodInterval
          // ignore: cast_nullable_to_non_nullable
          : floodInterval as int,
      floodMaxRetries: floodMaxRetries == const $CopyWithPlaceholder()
          ? _value.floodMaxRetries
          // ignore: cast_nullable_to_non_nullable
          : floodMaxRetries as int,
      gracePeriod: gracePeriod == const $CopyWithPlaceholder()
          ? _value.gracePeriod
          // ignore: cast_nullable_to_non_nullable
          : gracePeriod as int,
    );
  }
}

extension $SettingsDmRetryCopyWith on SettingsDmRetry {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsDmRetry.copyWith(...)` or like so:`instanceOfSettingsDmRetry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsDmRetryCWProxy get copyWith => _$SettingsDmRetryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsDmRetry _$SettingsDmRetryFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'SettingsDmRetry',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'direct_flood_retries',
            'direct_interval',
            'direct_max_retries',
            'flood_interval',
            'flood_max_retries',
            'grace_period',
          ],
        );
        final val = SettingsDmRetry(
          directFloodRetries: $checkedConvert(
            'direct_flood_retries',
            (v) => (v as num).toInt(),
          ),
          directInterval: $checkedConvert(
            'direct_interval',
            (v) => (v as num).toInt(),
          ),
          directMaxRetries: $checkedConvert(
            'direct_max_retries',
            (v) => (v as num).toInt(),
          ),
          floodInterval: $checkedConvert(
            'flood_interval',
            (v) => (v as num).toInt(),
          ),
          floodMaxRetries: $checkedConvert(
            'flood_max_retries',
            (v) => (v as num).toInt(),
          ),
          gracePeriod: $checkedConvert(
            'grace_period',
            (v) => (v as num).toInt(),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'directFloodRetries': 'direct_flood_retries',
        'directInterval': 'direct_interval',
        'directMaxRetries': 'direct_max_retries',
        'floodInterval': 'flood_interval',
        'floodMaxRetries': 'flood_max_retries',
        'gracePeriod': 'grace_period',
      },
    );

Map<String, dynamic> _$SettingsDmRetryToJson(SettingsDmRetry instance) =>
    <String, dynamic>{
      'direct_flood_retries': instance.directFloodRetries,
      'direct_interval': instance.directInterval,
      'direct_max_retries': instance.directMaxRetries,
      'flood_interval': instance.floodInterval,
      'flood_max_retries': instance.floodMaxRetries,
      'grace_period': instance.gracePeriod,
    };
