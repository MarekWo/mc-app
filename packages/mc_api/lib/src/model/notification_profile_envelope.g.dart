// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_profile_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationProfileEnvelopeCWProxy {
  NotificationProfileEnvelope profile(NotificationProfile profile);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileEnvelope call({NotificationProfile profile});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationProfileEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationProfileEnvelope.copyWith.fieldName(...)`
class _$NotificationProfileEnvelopeCWProxyImpl
    implements _$NotificationProfileEnvelopeCWProxy {
  const _$NotificationProfileEnvelopeCWProxyImpl(this._value);

  final NotificationProfileEnvelope _value;

  @override
  NotificationProfileEnvelope profile(NotificationProfile profile) =>
      this(profile: profile);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileEnvelope call({
    Object? profile = const $CopyWithPlaceholder(),
  }) {
    return NotificationProfileEnvelope(
      profile: profile == const $CopyWithPlaceholder()
          ? _value.profile
          // ignore: cast_nullable_to_non_nullable
          : profile as NotificationProfile,
    );
  }
}

extension $NotificationProfileEnvelopeCopyWith on NotificationProfileEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationProfileEnvelope.copyWith(...)` or like so:`instanceOfNotificationProfileEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationProfileEnvelopeCWProxy get copyWith =>
      _$NotificationProfileEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationProfileEnvelope _$NotificationProfileEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationProfileEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['profile']);
  final val = NotificationProfileEnvelope(
    profile: $checkedConvert(
      'profile',
      (v) => NotificationProfile.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationProfileEnvelopeToJson(
  NotificationProfileEnvelope instance,
) => <String, dynamic>{'profile': instance.profile.toJson()};
