// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_stats_packets.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioStatsPacketsCWProxy {
  RadioStatsPackets directRx(num? directRx);

  RadioStatsPackets directTx(num? directTx);

  RadioStatsPackets floodRx(num? floodRx);

  RadioStatsPackets floodTx(num? floodTx);

  RadioStatsPackets recv(num? recv);

  RadioStatsPackets recvErrors(num? recvErrors);

  RadioStatsPackets sent(num? sent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsPackets(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsPackets(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsPackets call({
    num? directRx,
    num? directTx,
    num? floodRx,
    num? floodTx,
    num? recv,
    num? recvErrors,
    num? sent,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioStatsPackets.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioStatsPackets.copyWith.fieldName(...)`
class _$RadioStatsPacketsCWProxyImpl implements _$RadioStatsPacketsCWProxy {
  const _$RadioStatsPacketsCWProxyImpl(this._value);

  final RadioStatsPackets _value;

  @override
  RadioStatsPackets directRx(num? directRx) => this(directRx: directRx);

  @override
  RadioStatsPackets directTx(num? directTx) => this(directTx: directTx);

  @override
  RadioStatsPackets floodRx(num? floodRx) => this(floodRx: floodRx);

  @override
  RadioStatsPackets floodTx(num? floodTx) => this(floodTx: floodTx);

  @override
  RadioStatsPackets recv(num? recv) => this(recv: recv);

  @override
  RadioStatsPackets recvErrors(num? recvErrors) => this(recvErrors: recvErrors);

  @override
  RadioStatsPackets sent(num? sent) => this(sent: sent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsPackets(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsPackets(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsPackets call({
    Object? directRx = const $CopyWithPlaceholder(),
    Object? directTx = const $CopyWithPlaceholder(),
    Object? floodRx = const $CopyWithPlaceholder(),
    Object? floodTx = const $CopyWithPlaceholder(),
    Object? recv = const $CopyWithPlaceholder(),
    Object? recvErrors = const $CopyWithPlaceholder(),
    Object? sent = const $CopyWithPlaceholder(),
  }) {
    return RadioStatsPackets(
      directRx: directRx == const $CopyWithPlaceholder()
          ? _value.directRx
          // ignore: cast_nullable_to_non_nullable
          : directRx as num?,
      directTx: directTx == const $CopyWithPlaceholder()
          ? _value.directTx
          // ignore: cast_nullable_to_non_nullable
          : directTx as num?,
      floodRx: floodRx == const $CopyWithPlaceholder()
          ? _value.floodRx
          // ignore: cast_nullable_to_non_nullable
          : floodRx as num?,
      floodTx: floodTx == const $CopyWithPlaceholder()
          ? _value.floodTx
          // ignore: cast_nullable_to_non_nullable
          : floodTx as num?,
      recv: recv == const $CopyWithPlaceholder()
          ? _value.recv
          // ignore: cast_nullable_to_non_nullable
          : recv as num?,
      recvErrors: recvErrors == const $CopyWithPlaceholder()
          ? _value.recvErrors
          // ignore: cast_nullable_to_non_nullable
          : recvErrors as num?,
      sent: sent == const $CopyWithPlaceholder()
          ? _value.sent
          // ignore: cast_nullable_to_non_nullable
          : sent as num?,
    );
  }
}

extension $RadioStatsPacketsCopyWith on RadioStatsPackets {
  /// Returns a callable class that can be used as follows: `instanceOfRadioStatsPackets.copyWith(...)` or like so:`instanceOfRadioStatsPackets.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioStatsPacketsCWProxy get copyWith =>
      _$RadioStatsPacketsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioStatsPackets _$RadioStatsPacketsFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RadioStatsPackets',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'direct_rx',
            'direct_tx',
            'flood_rx',
            'flood_tx',
            'recv',
            'recv_errors',
            'sent',
          ],
        );
        final val = RadioStatsPackets(
          directRx: $checkedConvert('direct_rx', (v) => v as num?),
          directTx: $checkedConvert('direct_tx', (v) => v as num?),
          floodRx: $checkedConvert('flood_rx', (v) => v as num?),
          floodTx: $checkedConvert('flood_tx', (v) => v as num?),
          recv: $checkedConvert('recv', (v) => v as num?),
          recvErrors: $checkedConvert('recv_errors', (v) => v as num?),
          sent: $checkedConvert('sent', (v) => v as num?),
        );
        return val;
      },
      fieldKeyMap: const {
        'directRx': 'direct_rx',
        'directTx': 'direct_tx',
        'floodRx': 'flood_rx',
        'floodTx': 'flood_tx',
        'recvErrors': 'recv_errors',
      },
    );

Map<String, dynamic> _$RadioStatsPacketsToJson(RadioStatsPackets instance) =>
    <String, dynamic>{
      'direct_rx': instance.directRx,
      'direct_tx': instance.directTx,
      'flood_rx': instance.floodRx,
      'flood_tx': instance.floodTx,
      'recv': instance.recv,
      'recv_errors': instance.recvErrors,
      'sent': instance.sent,
    };
