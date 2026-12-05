// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_stats_radio.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioStatsRadioCWProxy {
  RadioStatsRadio lastRssi(num? lastRssi);

  RadioStatsRadio lastSnr(num? lastSnr);

  RadioStatsRadio noiseFloor(num? noiseFloor);

  RadioStatsRadio rxAirSecs(num? rxAirSecs);

  RadioStatsRadio txAirSecs(num? txAirSecs);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsRadio(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsRadio(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsRadio call({
    num? lastRssi,
    num? lastSnr,
    num? noiseFloor,
    num? rxAirSecs,
    num? txAirSecs,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioStatsRadio.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioStatsRadio.copyWith.fieldName(...)`
class _$RadioStatsRadioCWProxyImpl implements _$RadioStatsRadioCWProxy {
  const _$RadioStatsRadioCWProxyImpl(this._value);

  final RadioStatsRadio _value;

  @override
  RadioStatsRadio lastRssi(num? lastRssi) => this(lastRssi: lastRssi);

  @override
  RadioStatsRadio lastSnr(num? lastSnr) => this(lastSnr: lastSnr);

  @override
  RadioStatsRadio noiseFloor(num? noiseFloor) => this(noiseFloor: noiseFloor);

  @override
  RadioStatsRadio rxAirSecs(num? rxAirSecs) => this(rxAirSecs: rxAirSecs);

  @override
  RadioStatsRadio txAirSecs(num? txAirSecs) => this(txAirSecs: txAirSecs);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsRadio(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsRadio(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsRadio call({
    Object? lastRssi = const $CopyWithPlaceholder(),
    Object? lastSnr = const $CopyWithPlaceholder(),
    Object? noiseFloor = const $CopyWithPlaceholder(),
    Object? rxAirSecs = const $CopyWithPlaceholder(),
    Object? txAirSecs = const $CopyWithPlaceholder(),
  }) {
    return RadioStatsRadio(
      lastRssi: lastRssi == const $CopyWithPlaceholder()
          ? _value.lastRssi
          // ignore: cast_nullable_to_non_nullable
          : lastRssi as num?,
      lastSnr: lastSnr == const $CopyWithPlaceholder()
          ? _value.lastSnr
          // ignore: cast_nullable_to_non_nullable
          : lastSnr as num?,
      noiseFloor: noiseFloor == const $CopyWithPlaceholder()
          ? _value.noiseFloor
          // ignore: cast_nullable_to_non_nullable
          : noiseFloor as num?,
      rxAirSecs: rxAirSecs == const $CopyWithPlaceholder()
          ? _value.rxAirSecs
          // ignore: cast_nullable_to_non_nullable
          : rxAirSecs as num?,
      txAirSecs: txAirSecs == const $CopyWithPlaceholder()
          ? _value.txAirSecs
          // ignore: cast_nullable_to_non_nullable
          : txAirSecs as num?,
    );
  }
}

extension $RadioStatsRadioCopyWith on RadioStatsRadio {
  /// Returns a callable class that can be used as follows: `instanceOfRadioStatsRadio.copyWith(...)` or like so:`instanceOfRadioStatsRadio.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioStatsRadioCWProxy get copyWith => _$RadioStatsRadioCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioStatsRadio _$RadioStatsRadioFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RadioStatsRadio',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'last_rssi',
            'last_snr',
            'noise_floor',
            'rx_air_secs',
            'tx_air_secs',
          ],
        );
        final val = RadioStatsRadio(
          lastRssi: $checkedConvert('last_rssi', (v) => v as num?),
          lastSnr: $checkedConvert('last_snr', (v) => v as num?),
          noiseFloor: $checkedConvert('noise_floor', (v) => v as num?),
          rxAirSecs: $checkedConvert('rx_air_secs', (v) => v as num?),
          txAirSecs: $checkedConvert('tx_air_secs', (v) => v as num?),
        );
        return val;
      },
      fieldKeyMap: const {
        'lastRssi': 'last_rssi',
        'lastSnr': 'last_snr',
        'noiseFloor': 'noise_floor',
        'rxAirSecs': 'rx_air_secs',
        'txAirSecs': 'tx_air_secs',
      },
    );

Map<String, dynamic> _$RadioStatsRadioToJson(RadioStatsRadio instance) =>
    <String, dynamic>{
      'last_rssi': instance.lastRssi,
      'last_snr': instance.lastSnr,
      'noise_floor': instance.noiseFloor,
      'rx_air_secs': instance.rxAirSecs,
      'tx_air_secs': instance.txAirSecs,
    };
