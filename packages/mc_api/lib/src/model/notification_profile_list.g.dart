// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_profile_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationProfileListCWProxy {
  NotificationProfileList profiles(List<NotificationProfile> profiles);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileList(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileList call({List<NotificationProfile> profiles});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationProfileList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationProfileList.copyWith.fieldName(...)`
class _$NotificationProfileListCWProxyImpl
    implements _$NotificationProfileListCWProxy {
  const _$NotificationProfileListCWProxyImpl(this._value);

  final NotificationProfileList _value;

  @override
  NotificationProfileList profiles(List<NotificationProfile> profiles) =>
      this(profiles: profiles);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileList(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileList call({
    Object? profiles = const $CopyWithPlaceholder(),
  }) {
    return NotificationProfileList(
      profiles: profiles == const $CopyWithPlaceholder()
          ? _value.profiles
          // ignore: cast_nullable_to_non_nullable
          : profiles as List<NotificationProfile>,
    );
  }
}

extension $NotificationProfileListCopyWith on NotificationProfileList {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationProfileList.copyWith(...)` or like so:`instanceOfNotificationProfileList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationProfileListCWProxy get copyWith =>
      _$NotificationProfileListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationProfileList _$NotificationProfileListFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationProfileList', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['profiles']);
  final val = NotificationProfileList(
    profiles: $checkedConvert(
      'profiles',
      (v) => (v as List<dynamic>)
          .map((e) => NotificationProfile.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationProfileListToJson(
  NotificationProfileList instance,
) => <String, dynamic>{
  'profiles': instance.profiles.map((e) => e.toJson()).toList(),
};
