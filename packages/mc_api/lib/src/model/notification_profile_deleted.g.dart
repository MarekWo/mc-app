// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_profile_deleted.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationProfileDeletedCWProxy {
  NotificationProfileDeleted channels(List<String> channels);

  NotificationProfileDeleted deleted(String deleted);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileDeleted call({List<String> channels, String deleted});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationProfileDeleted.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationProfileDeleted.copyWith.fieldName(...)`
class _$NotificationProfileDeletedCWProxyImpl
    implements _$NotificationProfileDeletedCWProxy {
  const _$NotificationProfileDeletedCWProxyImpl(this._value);

  final NotificationProfileDeleted _value;

  @override
  NotificationProfileDeleted channels(List<String> channels) =>
      this(channels: channels);

  @override
  NotificationProfileDeleted deleted(String deleted) => this(deleted: deleted);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileDeleted call({
    Object? channels = const $CopyWithPlaceholder(),
    Object? deleted = const $CopyWithPlaceholder(),
  }) {
    return NotificationProfileDeleted(
      channels: channels == const $CopyWithPlaceholder()
          ? _value.channels
          // ignore: cast_nullable_to_non_nullable
          : channels as List<String>,
      deleted: deleted == const $CopyWithPlaceholder()
          ? _value.deleted
          // ignore: cast_nullable_to_non_nullable
          : deleted as String,
    );
  }
}

extension $NotificationProfileDeletedCopyWith on NotificationProfileDeleted {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationProfileDeleted.copyWith(...)` or like so:`instanceOfNotificationProfileDeleted.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationProfileDeletedCWProxy get copyWith =>
      _$NotificationProfileDeletedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationProfileDeleted _$NotificationProfileDeletedFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationProfileDeleted', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['channels', 'deleted']);
  final val = NotificationProfileDeleted(
    channels: $checkedConvert(
      'channels',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    deleted: $checkedConvert('deleted', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$NotificationProfileDeletedToJson(
  NotificationProfileDeleted instance,
) => <String, dynamic>{
  'channels': instance.channels,
  'deleted': instance.deleted,
};
