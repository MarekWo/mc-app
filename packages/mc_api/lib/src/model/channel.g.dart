// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChannelCWProxy {
  Channel conversation(String conversation);

  Channel id(String id);

  Channel isPublic(bool isPublic);

  Channel name(String name);

  Channel region(String? region);

  Channel slot(int? slot);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Channel(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Channel(...).copyWith(id: 12, name: "My name")
  /// ````
  Channel call({
    String conversation,
    String id,
    bool isPublic,
    String name,
    String? region,
    int? slot,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChannel.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChannel.copyWith.fieldName(...)`
class _$ChannelCWProxyImpl implements _$ChannelCWProxy {
  const _$ChannelCWProxyImpl(this._value);

  final Channel _value;

  @override
  Channel conversation(String conversation) => this(conversation: conversation);

  @override
  Channel id(String id) => this(id: id);

  @override
  Channel isPublic(bool isPublic) => this(isPublic: isPublic);

  @override
  Channel name(String name) => this(name: name);

  @override
  Channel region(String? region) => this(region: region);

  @override
  Channel slot(int? slot) => this(slot: slot);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Channel(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Channel(...).copyWith(id: 12, name: "My name")
  /// ````
  Channel call({
    Object? conversation = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? isPublic = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? region = const $CopyWithPlaceholder(),
    Object? slot = const $CopyWithPlaceholder(),
  }) {
    return Channel(
      conversation: conversation == const $CopyWithPlaceholder()
          ? _value.conversation
          // ignore: cast_nullable_to_non_nullable
          : conversation as String,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      isPublic: isPublic == const $CopyWithPlaceholder()
          ? _value.isPublic
          // ignore: cast_nullable_to_non_nullable
          : isPublic as bool,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      region: region == const $CopyWithPlaceholder()
          ? _value.region
          // ignore: cast_nullable_to_non_nullable
          : region as String?,
      slot: slot == const $CopyWithPlaceholder()
          ? _value.slot
          // ignore: cast_nullable_to_non_nullable
          : slot as int?,
    );
  }
}

extension $ChannelCopyWith on Channel {
  /// Returns a callable class that can be used as follows: `instanceOfChannel.copyWith(...)` or like so:`instanceOfChannel.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChannelCWProxy get copyWith => _$ChannelCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Channel _$ChannelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Channel', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'conversation',
          'id',
          'is_public',
          'name',
          'region',
          'slot',
        ],
      );
      final val = Channel(
        conversation: $checkedConvert('conversation', (v) => v as String),
        id: $checkedConvert('id', (v) => v as String),
        isPublic: $checkedConvert('is_public', (v) => v as bool),
        name: $checkedConvert('name', (v) => v as String),
        region: $checkedConvert('region', (v) => v as String?),
        slot: $checkedConvert('slot', (v) => (v as num?)?.toInt()),
      );
      return val;
    }, fieldKeyMap: const {'isPublic': 'is_public'});

Map<String, dynamic> _$ChannelToJson(Channel instance) => <String, dynamic>{
  'conversation': instance.conversation,
  'id': instance.id,
  'is_public': instance.isPublic,
  'name': instance.name,
  'region': instance.region,
  'slot': instance.slot,
};
