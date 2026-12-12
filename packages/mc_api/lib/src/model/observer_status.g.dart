// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_status.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverStatusCWProxy {
  ObserverStatus enabled(bool enabled);

  ObserverStatus lastAdvertAt(int? lastAdvertAt);

  ObserverStatus origin(String? origin);

  ObserverStatus originId(String? originId);

  ObserverStatus packetsPublished(int packetsPublished);

  ObserverStatus packetsSeen(int packetsSeen);

  ObserverStatus reason(String? reason);

  ObserverStatus running(bool running);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverStatus call({
    bool enabled,
    int? lastAdvertAt,
    String? origin,
    String? originId,
    int packetsPublished,
    int packetsSeen,
    String? reason,
    bool running,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverStatus.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverStatus.copyWith.fieldName(...)`
class _$ObserverStatusCWProxyImpl implements _$ObserverStatusCWProxy {
  const _$ObserverStatusCWProxyImpl(this._value);

  final ObserverStatus _value;

  @override
  ObserverStatus enabled(bool enabled) => this(enabled: enabled);

  @override
  ObserverStatus lastAdvertAt(int? lastAdvertAt) =>
      this(lastAdvertAt: lastAdvertAt);

  @override
  ObserverStatus origin(String? origin) => this(origin: origin);

  @override
  ObserverStatus originId(String? originId) => this(originId: originId);

  @override
  ObserverStatus packetsPublished(int packetsPublished) =>
      this(packetsPublished: packetsPublished);

  @override
  ObserverStatus packetsSeen(int packetsSeen) => this(packetsSeen: packetsSeen);

  @override
  ObserverStatus reason(String? reason) => this(reason: reason);

  @override
  ObserverStatus running(bool running) => this(running: running);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverStatus call({
    Object? enabled = const $CopyWithPlaceholder(),
    Object? lastAdvertAt = const $CopyWithPlaceholder(),
    Object? origin = const $CopyWithPlaceholder(),
    Object? originId = const $CopyWithPlaceholder(),
    Object? packetsPublished = const $CopyWithPlaceholder(),
    Object? packetsSeen = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? running = const $CopyWithPlaceholder(),
  }) {
    return ObserverStatus(
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      lastAdvertAt: lastAdvertAt == const $CopyWithPlaceholder()
          ? _value.lastAdvertAt
          // ignore: cast_nullable_to_non_nullable
          : lastAdvertAt as int?,
      origin: origin == const $CopyWithPlaceholder()
          ? _value.origin
          // ignore: cast_nullable_to_non_nullable
          : origin as String?,
      originId: originId == const $CopyWithPlaceholder()
          ? _value.originId
          // ignore: cast_nullable_to_non_nullable
          : originId as String?,
      packetsPublished: packetsPublished == const $CopyWithPlaceholder()
          ? _value.packetsPublished
          // ignore: cast_nullable_to_non_nullable
          : packetsPublished as int,
      packetsSeen: packetsSeen == const $CopyWithPlaceholder()
          ? _value.packetsSeen
          // ignore: cast_nullable_to_non_nullable
          : packetsSeen as int,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
      running: running == const $CopyWithPlaceholder()
          ? _value.running
          // ignore: cast_nullable_to_non_nullable
          : running as bool,
    );
  }
}

extension $ObserverStatusCopyWith on ObserverStatus {
  /// Returns a callable class that can be used as follows: `instanceOfObserverStatus.copyWith(...)` or like so:`instanceOfObserverStatus.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverStatusCWProxy get copyWith => _$ObserverStatusCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverStatus _$ObserverStatusFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ObserverStatus',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'enabled',
            'last_advert_at',
            'origin',
            'origin_id',
            'packets_published',
            'packets_seen',
            'reason',
            'running',
          ],
        );
        final val = ObserverStatus(
          enabled: $checkedConvert('enabled', (v) => v as bool),
          lastAdvertAt: $checkedConvert(
            'last_advert_at',
            (v) => (v as num?)?.toInt(),
          ),
          origin: $checkedConvert('origin', (v) => v as String?),
          originId: $checkedConvert('origin_id', (v) => v as String?),
          packetsPublished: $checkedConvert(
            'packets_published',
            (v) => (v as num).toInt(),
          ),
          packetsSeen: $checkedConvert(
            'packets_seen',
            (v) => (v as num).toInt(),
          ),
          reason: $checkedConvert('reason', (v) => v as String?),
          running: $checkedConvert('running', (v) => v as bool),
        );
        return val;
      },
      fieldKeyMap: const {
        'lastAdvertAt': 'last_advert_at',
        'originId': 'origin_id',
        'packetsPublished': 'packets_published',
        'packetsSeen': 'packets_seen',
      },
    );

Map<String, dynamic> _$ObserverStatusToJson(ObserverStatus instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'last_advert_at': instance.lastAdvertAt,
      'origin': instance.origin,
      'origin_id': instance.originId,
      'packets_published': instance.packetsPublished,
      'packets_seen': instance.packetsSeen,
      'reason': instance.reason,
      'running': instance.running,
    };
