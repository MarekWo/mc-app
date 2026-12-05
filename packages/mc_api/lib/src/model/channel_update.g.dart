// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChannelUpdateCWProxy {
  ChannelUpdate favorite(bool? favorite);

  ChannelUpdate muted(bool? muted);

  ChannelUpdate notifyProfile(String? notifyProfile);

  ChannelUpdate region(String? region);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelUpdate call({
    bool? favorite,
    bool? muted,
    String? notifyProfile,
    String? region,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChannelUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChannelUpdate.copyWith.fieldName(...)`
class _$ChannelUpdateCWProxyImpl implements _$ChannelUpdateCWProxy {
  const _$ChannelUpdateCWProxyImpl(this._value);

  final ChannelUpdate _value;

  @override
  ChannelUpdate favorite(bool? favorite) => this(favorite: favorite);

  @override
  ChannelUpdate muted(bool? muted) => this(muted: muted);

  @override
  ChannelUpdate notifyProfile(String? notifyProfile) =>
      this(notifyProfile: notifyProfile);

  @override
  ChannelUpdate region(String? region) => this(region: region);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelUpdate call({
    Object? favorite = const $CopyWithPlaceholder(),
    Object? muted = const $CopyWithPlaceholder(),
    Object? notifyProfile = const $CopyWithPlaceholder(),
    Object? region = const $CopyWithPlaceholder(),
  }) {
    return ChannelUpdate(
      favorite: favorite == const $CopyWithPlaceholder()
          ? _value.favorite
          // ignore: cast_nullable_to_non_nullable
          : favorite as bool?,
      muted: muted == const $CopyWithPlaceholder()
          ? _value.muted
          // ignore: cast_nullable_to_non_nullable
          : muted as bool?,
      notifyProfile: notifyProfile == const $CopyWithPlaceholder()
          ? _value.notifyProfile
          // ignore: cast_nullable_to_non_nullable
          : notifyProfile as String?,
      region: region == const $CopyWithPlaceholder()
          ? _value.region
          // ignore: cast_nullable_to_non_nullable
          : region as String?,
    );
  }
}

extension $ChannelUpdateCopyWith on ChannelUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfChannelUpdate.copyWith(...)` or like so:`instanceOfChannelUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChannelUpdateCWProxy get copyWith => _$ChannelUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChannelUpdate _$ChannelUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChannelUpdate', json, ($checkedConvert) {
      final val = ChannelUpdate(
        favorite: $checkedConvert('favorite', (v) => v as bool?),
        muted: $checkedConvert('muted', (v) => v as bool?),
        notifyProfile: $checkedConvert('notify_profile', (v) => v as String?),
        region: $checkedConvert('region', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'notifyProfile': 'notify_profile'});

Map<String, dynamic> _$ChannelUpdateToJson(ChannelUpdate instance) =>
    <String, dynamic>{
      'favorite': ?instance.favorite,
      'muted': ?instance.muted,
      'notify_profile': ?instance.notifyProfile,
      'region': ?instance.region,
    };
