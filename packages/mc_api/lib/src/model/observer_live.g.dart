// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_live.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverLiveCWProxy {
  ObserverLive enabled(bool enabled);

  ObserverLive origin(String? origin);

  ObserverLive originId(String? originId);

  ObserverLive packetsPublished(int packetsPublished);

  ObserverLive packetsSeen(int packetsSeen);

  ObserverLive reason(String? reason);

  ObserverLive running(bool running);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverLive(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverLive(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverLive call({
    bool enabled,
    String? origin,
    String? originId,
    int packetsPublished,
    int packetsSeen,
    String? reason,
    bool running,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverLive.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverLive.copyWith.fieldName(...)`
class _$ObserverLiveCWProxyImpl implements _$ObserverLiveCWProxy {
  const _$ObserverLiveCWProxyImpl(this._value);

  final ObserverLive _value;

  @override
  ObserverLive enabled(bool enabled) => this(enabled: enabled);

  @override
  ObserverLive origin(String? origin) => this(origin: origin);

  @override
  ObserverLive originId(String? originId) => this(originId: originId);

  @override
  ObserverLive packetsPublished(int packetsPublished) =>
      this(packetsPublished: packetsPublished);

  @override
  ObserverLive packetsSeen(int packetsSeen) => this(packetsSeen: packetsSeen);

  @override
  ObserverLive reason(String? reason) => this(reason: reason);

  @override
  ObserverLive running(bool running) => this(running: running);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverLive(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverLive(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverLive call({
    Object? enabled = const $CopyWithPlaceholder(),
    Object? origin = const $CopyWithPlaceholder(),
    Object? originId = const $CopyWithPlaceholder(),
    Object? packetsPublished = const $CopyWithPlaceholder(),
    Object? packetsSeen = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? running = const $CopyWithPlaceholder(),
  }) {
    return ObserverLive(
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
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

extension $ObserverLiveCopyWith on ObserverLive {
  /// Returns a callable class that can be used as follows: `instanceOfObserverLive.copyWith(...)` or like so:`instanceOfObserverLive.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverLiveCWProxy get copyWith => _$ObserverLiveCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverLive _$ObserverLiveFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ObserverLive',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'enabled',
            'origin',
            'origin_id',
            'packets_published',
            'packets_seen',
            'reason',
            'running',
          ],
        );
        final val = ObserverLive(
          enabled: $checkedConvert('enabled', (v) => v as bool),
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
        'originId': 'origin_id',
        'packetsPublished': 'packets_published',
        'packetsSeen': 'packets_seen',
      },
    );

Map<String, dynamic> _$ObserverLiveToJson(ObserverLive instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'origin': instance.origin,
      'origin_id': instance.originId,
      'packets_published': instance.packetsPublished,
      'packets_seen': instance.packetsSeen,
      'reason': instance.reason,
      'running': instance.running,
    };
