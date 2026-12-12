// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_stats.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioStatsCWProxy {
  RadioStats batteryMv(num? batteryMv);

  RadioStats batteryReadAt(num? batteryReadAt);

  RadioStats database(DatabaseCounts database);

  RadioStats errors(num? errors);

  RadioStats packets(RadioStatsPackets? packets);

  RadioStats queueLen(num? queueLen);

  RadioStats radio(RadioStatsRadio? radio);

  RadioStats readAt(num? readAt);

  RadioStats storage(RadioStatsStorage? storage);

  RadioStats uptimeSecs(num? uptimeSecs);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStats(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStats(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStats call({
    num? batteryMv,
    num? batteryReadAt,
    DatabaseCounts database,
    num? errors,
    RadioStatsPackets? packets,
    num? queueLen,
    RadioStatsRadio? radio,
    num? readAt,
    RadioStatsStorage? storage,
    num? uptimeSecs,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioStats.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioStats.copyWith.fieldName(...)`
class _$RadioStatsCWProxyImpl implements _$RadioStatsCWProxy {
  const _$RadioStatsCWProxyImpl(this._value);

  final RadioStats _value;

  @override
  RadioStats batteryMv(num? batteryMv) => this(batteryMv: batteryMv);

  @override
  RadioStats batteryReadAt(num? batteryReadAt) =>
      this(batteryReadAt: batteryReadAt);

  @override
  RadioStats database(DatabaseCounts database) => this(database: database);

  @override
  RadioStats errors(num? errors) => this(errors: errors);

  @override
  RadioStats packets(RadioStatsPackets? packets) => this(packets: packets);

  @override
  RadioStats queueLen(num? queueLen) => this(queueLen: queueLen);

  @override
  RadioStats radio(RadioStatsRadio? radio) => this(radio: radio);

  @override
  RadioStats readAt(num? readAt) => this(readAt: readAt);

  @override
  RadioStats storage(RadioStatsStorage? storage) => this(storage: storage);

  @override
  RadioStats uptimeSecs(num? uptimeSecs) => this(uptimeSecs: uptimeSecs);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStats(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStats(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStats call({
    Object? batteryMv = const $CopyWithPlaceholder(),
    Object? batteryReadAt = const $CopyWithPlaceholder(),
    Object? database = const $CopyWithPlaceholder(),
    Object? errors = const $CopyWithPlaceholder(),
    Object? packets = const $CopyWithPlaceholder(),
    Object? queueLen = const $CopyWithPlaceholder(),
    Object? radio = const $CopyWithPlaceholder(),
    Object? readAt = const $CopyWithPlaceholder(),
    Object? storage = const $CopyWithPlaceholder(),
    Object? uptimeSecs = const $CopyWithPlaceholder(),
  }) {
    return RadioStats(
      batteryMv: batteryMv == const $CopyWithPlaceholder()
          ? _value.batteryMv
          // ignore: cast_nullable_to_non_nullable
          : batteryMv as num?,
      batteryReadAt: batteryReadAt == const $CopyWithPlaceholder()
          ? _value.batteryReadAt
          // ignore: cast_nullable_to_non_nullable
          : batteryReadAt as num?,
      database: database == const $CopyWithPlaceholder()
          ? _value.database
          // ignore: cast_nullable_to_non_nullable
          : database as DatabaseCounts,
      errors: errors == const $CopyWithPlaceholder()
          ? _value.errors
          // ignore: cast_nullable_to_non_nullable
          : errors as num?,
      packets: packets == const $CopyWithPlaceholder()
          ? _value.packets
          // ignore: cast_nullable_to_non_nullable
          : packets as RadioStatsPackets?,
      queueLen: queueLen == const $CopyWithPlaceholder()
          ? _value.queueLen
          // ignore: cast_nullable_to_non_nullable
          : queueLen as num?,
      radio: radio == const $CopyWithPlaceholder()
          ? _value.radio
          // ignore: cast_nullable_to_non_nullable
          : radio as RadioStatsRadio?,
      readAt: readAt == const $CopyWithPlaceholder()
          ? _value.readAt
          // ignore: cast_nullable_to_non_nullable
          : readAt as num?,
      storage: storage == const $CopyWithPlaceholder()
          ? _value.storage
          // ignore: cast_nullable_to_non_nullable
          : storage as RadioStatsStorage?,
      uptimeSecs: uptimeSecs == const $CopyWithPlaceholder()
          ? _value.uptimeSecs
          // ignore: cast_nullable_to_non_nullable
          : uptimeSecs as num?,
    );
  }
}

extension $RadioStatsCopyWith on RadioStats {
  /// Returns a callable class that can be used as follows: `instanceOfRadioStats.copyWith(...)` or like so:`instanceOfRadioStats.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioStatsCWProxy get copyWith => _$RadioStatsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioStats _$RadioStatsFromJson(Map<String, dynamic> json) => $checkedCreate(
  'RadioStats',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'battery_mv',
        'battery_read_at',
        'database',
        'errors',
        'packets',
        'queue_len',
        'radio',
        'read_at',
        'storage',
        'uptime_secs',
      ],
    );
    final val = RadioStats(
      batteryMv: $checkedConvert('battery_mv', (v) => v as num?),
      batteryReadAt: $checkedConvert('battery_read_at', (v) => v as num?),
      database: $checkedConvert(
        'database',
        (v) => DatabaseCounts.fromJson(v as Map<String, dynamic>),
      ),
      errors: $checkedConvert('errors', (v) => v as num?),
      packets: $checkedConvert(
        'packets',
        (v) => v == null
            ? null
            : RadioStatsPackets.fromJson(v as Map<String, dynamic>),
      ),
      queueLen: $checkedConvert('queue_len', (v) => v as num?),
      radio: $checkedConvert(
        'radio',
        (v) => v == null
            ? null
            : RadioStatsRadio.fromJson(v as Map<String, dynamic>),
      ),
      readAt: $checkedConvert('read_at', (v) => v as num?),
      storage: $checkedConvert(
        'storage',
        (v) => v == null
            ? null
            : RadioStatsStorage.fromJson(v as Map<String, dynamic>),
      ),
      uptimeSecs: $checkedConvert('uptime_secs', (v) => v as num?),
    );
    return val;
  },
  fieldKeyMap: const {
    'batteryMv': 'battery_mv',
    'batteryReadAt': 'battery_read_at',
    'queueLen': 'queue_len',
    'readAt': 'read_at',
    'uptimeSecs': 'uptime_secs',
  },
);

Map<String, dynamic> _$RadioStatsToJson(RadioStats instance) =>
    <String, dynamic>{
      'battery_mv': instance.batteryMv,
      'battery_read_at': instance.batteryReadAt,
      'database': instance.database.toJson(),
      'errors': instance.errors,
      'packets': instance.packets?.toJson(),
      'queue_len': instance.queueLen,
      'radio': instance.radio?.toJson(),
      'read_at': instance.readAt,
      'storage': instance.storage?.toJson(),
      'uptime_secs': instance.uptimeSecs,
    };
