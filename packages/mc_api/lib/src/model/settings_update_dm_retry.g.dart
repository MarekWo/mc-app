// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_update_dm_retry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsUpdateDmRetryCWProxy {
  SettingsUpdateDmRetry directFloodRetries(int? directFloodRetries);

  SettingsUpdateDmRetry directInterval(int? directInterval);

  SettingsUpdateDmRetry directMaxRetries(int? directMaxRetries);

  SettingsUpdateDmRetry floodInterval(int? floodInterval);

  SettingsUpdateDmRetry floodMaxRetries(int? floodMaxRetries);

  SettingsUpdateDmRetry gracePeriod(int? gracePeriod);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdateDmRetry(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdateDmRetry(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdateDmRetry call({
    int? directFloodRetries,
    int? directInterval,
    int? directMaxRetries,
    int? floodInterval,
    int? floodMaxRetries,
    int? gracePeriod,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsUpdateDmRetry.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsUpdateDmRetry.copyWith.fieldName(...)`
class _$SettingsUpdateDmRetryCWProxyImpl
    implements _$SettingsUpdateDmRetryCWProxy {
  const _$SettingsUpdateDmRetryCWProxyImpl(this._value);

  final SettingsUpdateDmRetry _value;

  @override
  SettingsUpdateDmRetry directFloodRetries(int? directFloodRetries) =>
      this(directFloodRetries: directFloodRetries);

  @override
  SettingsUpdateDmRetry directInterval(int? directInterval) =>
      this(directInterval: directInterval);

  @override
  SettingsUpdateDmRetry directMaxRetries(int? directMaxRetries) =>
      this(directMaxRetries: directMaxRetries);

  @override
  SettingsUpdateDmRetry floodInterval(int? floodInterval) =>
      this(floodInterval: floodInterval);

  @override
  SettingsUpdateDmRetry floodMaxRetries(int? floodMaxRetries) =>
      this(floodMaxRetries: floodMaxRetries);

  @override
  SettingsUpdateDmRetry gracePeriod(int? gracePeriod) =>
      this(gracePeriod: gracePeriod);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdateDmRetry(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdateDmRetry(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdateDmRetry call({
    Object? directFloodRetries = const $CopyWithPlaceholder(),
    Object? directInterval = const $CopyWithPlaceholder(),
    Object? directMaxRetries = const $CopyWithPlaceholder(),
    Object? floodInterval = const $CopyWithPlaceholder(),
    Object? floodMaxRetries = const $CopyWithPlaceholder(),
    Object? gracePeriod = const $CopyWithPlaceholder(),
  }) {
    return SettingsUpdateDmRetry(
      directFloodRetries: directFloodRetries == const $CopyWithPlaceholder()
          ? _value.directFloodRetries
          // ignore: cast_nullable_to_non_nullable
          : directFloodRetries as int?,
      directInterval: directInterval == const $CopyWithPlaceholder()
          ? _value.directInterval
          // ignore: cast_nullable_to_non_nullable
          : directInterval as int?,
      directMaxRetries: directMaxRetries == const $CopyWithPlaceholder()
          ? _value.directMaxRetries
          // ignore: cast_nullable_to_non_nullable
          : directMaxRetries as int?,
      floodInterval: floodInterval == const $CopyWithPlaceholder()
          ? _value.floodInterval
          // ignore: cast_nullable_to_non_nullable
          : floodInterval as int?,
      floodMaxRetries: floodMaxRetries == const $CopyWithPlaceholder()
          ? _value.floodMaxRetries
          // ignore: cast_nullable_to_non_nullable
          : floodMaxRetries as int?,
      gracePeriod: gracePeriod == const $CopyWithPlaceholder()
          ? _value.gracePeriod
          // ignore: cast_nullable_to_non_nullable
          : gracePeriod as int?,
    );
  }
}

extension $SettingsUpdateDmRetryCopyWith on SettingsUpdateDmRetry {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsUpdateDmRetry.copyWith(...)` or like so:`instanceOfSettingsUpdateDmRetry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsUpdateDmRetryCWProxy get copyWith =>
      _$SettingsUpdateDmRetryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsUpdateDmRetry _$SettingsUpdateDmRetryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SettingsUpdateDmRetry',
  json,
  ($checkedConvert) {
    final val = SettingsUpdateDmRetry(
      directFloodRetries: $checkedConvert(
        'direct_flood_retries',
        (v) => (v as num?)?.toInt(),
      ),
      directInterval: $checkedConvert(
        'direct_interval',
        (v) => (v as num?)?.toInt(),
      ),
      directMaxRetries: $checkedConvert(
        'direct_max_retries',
        (v) => (v as num?)?.toInt(),
      ),
      floodInterval: $checkedConvert(
        'flood_interval',
        (v) => (v as num?)?.toInt(),
      ),
      floodMaxRetries: $checkedConvert(
        'flood_max_retries',
        (v) => (v as num?)?.toInt(),
      ),
      gracePeriod: $checkedConvert('grace_period', (v) => (v as num?)?.toInt()),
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

Map<String, dynamic> _$SettingsUpdateDmRetryToJson(
  SettingsUpdateDmRetry instance,
) => <String, dynamic>{
  'direct_flood_retries': ?instance.directFloodRetries,
  'direct_interval': ?instance.directInterval,
  'direct_max_retries': ?instance.directMaxRetries,
  'flood_interval': ?instance.floodInterval,
  'flood_max_retries': ?instance.floodMaxRetries,
  'grace_period': ?instance.gracePeriod,
};
