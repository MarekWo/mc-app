// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChannelEnvelopeCWProxy {
  ChannelEnvelope channel(Channel channel);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelEnvelope call({Channel channel});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChannelEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChannelEnvelope.copyWith.fieldName(...)`
class _$ChannelEnvelopeCWProxyImpl implements _$ChannelEnvelopeCWProxy {
  const _$ChannelEnvelopeCWProxyImpl(this._value);

  final ChannelEnvelope _value;

  @override
  ChannelEnvelope channel(Channel channel) => this(channel: channel);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelEnvelope call({Object? channel = const $CopyWithPlaceholder()}) {
    return ChannelEnvelope(
      channel: channel == const $CopyWithPlaceholder()
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as Channel,
    );
  }
}

extension $ChannelEnvelopeCopyWith on ChannelEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfChannelEnvelope.copyWith(...)` or like so:`instanceOfChannelEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChannelEnvelopeCWProxy get copyWith => _$ChannelEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChannelEnvelope _$ChannelEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChannelEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['channel']);
      final val = ChannelEnvelope(
        channel: $checkedConvert(
          'channel',
          (v) => Channel.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ChannelEnvelopeToJson(ChannelEnvelope instance) =>
    <String, dynamic>{'channel': instance.channel.toJson()};
