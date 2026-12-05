// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_stats_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioStatsEnvelopeCWProxy {
  RadioStatsEnvelope stats(RadioStats stats);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsEnvelope call({RadioStats stats});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioStatsEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioStatsEnvelope.copyWith.fieldName(...)`
class _$RadioStatsEnvelopeCWProxyImpl implements _$RadioStatsEnvelopeCWProxy {
  const _$RadioStatsEnvelopeCWProxyImpl(this._value);

  final RadioStatsEnvelope _value;

  @override
  RadioStatsEnvelope stats(RadioStats stats) => this(stats: stats);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsEnvelope call({Object? stats = const $CopyWithPlaceholder()}) {
    return RadioStatsEnvelope(
      stats: stats == const $CopyWithPlaceholder()
          ? _value.stats
          // ignore: cast_nullable_to_non_nullable
          : stats as RadioStats,
    );
  }
}

extension $RadioStatsEnvelopeCopyWith on RadioStatsEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfRadioStatsEnvelope.copyWith(...)` or like so:`instanceOfRadioStatsEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioStatsEnvelopeCWProxy get copyWith =>
      _$RadioStatsEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioStatsEnvelope _$RadioStatsEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RadioStatsEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['stats']);
      final val = RadioStatsEnvelope(
        stats: $checkedConvert(
          'stats',
          (v) => RadioStats.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RadioStatsEnvelopeToJson(RadioStatsEnvelope instance) =>
    <String, dynamic>{'stats': instance.stats.toJson()};
