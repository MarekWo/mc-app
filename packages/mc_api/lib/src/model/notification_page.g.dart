// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationPageCWProxy {
  NotificationPage cursor(String cursor);

  NotificationPage more(bool more);

  NotificationPage notifications(List<NotifyFrame> notifications);

  NotificationPage radio(String? radio);

  NotificationPage resyncReason(String? resyncReason);

  NotificationPage resyncRequired(bool resyncRequired);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPage(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPage call({
    String cursor,
    bool more,
    List<NotifyFrame> notifications,
    String? radio,
    String? resyncReason,
    bool resyncRequired,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationPage.copyWith.fieldName(...)`
class _$NotificationPageCWProxyImpl implements _$NotificationPageCWProxy {
  const _$NotificationPageCWProxyImpl(this._value);

  final NotificationPage _value;

  @override
  NotificationPage cursor(String cursor) => this(cursor: cursor);

  @override
  NotificationPage more(bool more) => this(more: more);

  @override
  NotificationPage notifications(List<NotifyFrame> notifications) =>
      this(notifications: notifications);

  @override
  NotificationPage radio(String? radio) => this(radio: radio);

  @override
  NotificationPage resyncReason(String? resyncReason) =>
      this(resyncReason: resyncReason);

  @override
  NotificationPage resyncRequired(bool resyncRequired) =>
      this(resyncRequired: resyncRequired);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationPage(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationPage call({
    Object? cursor = const $CopyWithPlaceholder(),
    Object? more = const $CopyWithPlaceholder(),
    Object? notifications = const $CopyWithPlaceholder(),
    Object? radio = const $CopyWithPlaceholder(),
    Object? resyncReason = const $CopyWithPlaceholder(),
    Object? resyncRequired = const $CopyWithPlaceholder(),
  }) {
    return NotificationPage(
      cursor: cursor == const $CopyWithPlaceholder()
          ? _value.cursor
          // ignore: cast_nullable_to_non_nullable
          : cursor as String,
      more: more == const $CopyWithPlaceholder()
          ? _value.more
          // ignore: cast_nullable_to_non_nullable
          : more as bool,
      notifications: notifications == const $CopyWithPlaceholder()
          ? _value.notifications
          // ignore: cast_nullable_to_non_nullable
          : notifications as List<NotifyFrame>,
      radio: radio == const $CopyWithPlaceholder()
          ? _value.radio
          // ignore: cast_nullable_to_non_nullable
          : radio as String?,
      resyncReason: resyncReason == const $CopyWithPlaceholder()
          ? _value.resyncReason
          // ignore: cast_nullable_to_non_nullable
          : resyncReason as String?,
      resyncRequired: resyncRequired == const $CopyWithPlaceholder()
          ? _value.resyncRequired
          // ignore: cast_nullable_to_non_nullable
          : resyncRequired as bool,
    );
  }
}

extension $NotificationPageCopyWith on NotificationPage {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationPage.copyWith(...)` or like so:`instanceOfNotificationPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationPageCWProxy get copyWith => _$NotificationPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPage _$NotificationPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'NotificationPage',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'cursor',
            'more',
            'notifications',
            'radio',
            'resync_reason',
            'resync_required',
          ],
        );
        final val = NotificationPage(
          cursor: $checkedConvert('cursor', (v) => v as String),
          more: $checkedConvert('more', (v) => v as bool),
          notifications: $checkedConvert(
            'notifications',
            (v) => (v as List<dynamic>)
                .map((e) => NotifyFrame.fromJson(e as Map<String, dynamic>))
                .toList(),
          ),
          radio: $checkedConvert('radio', (v) => v as String?),
          resyncReason: $checkedConvert('resync_reason', (v) => v as String?),
          resyncRequired: $checkedConvert('resync_required', (v) => v as bool),
        );
        return val;
      },
      fieldKeyMap: const {
        'resyncReason': 'resync_reason',
        'resyncRequired': 'resync_required',
      },
    );

Map<String, dynamic> _$NotificationPageToJson(NotificationPage instance) =>
    <String, dynamic>{
      'cursor': instance.cursor,
      'more': instance.more,
      'notifications': instance.notifications.map((e) => e.toJson()).toList(),
      'radio': instance.radio,
      'resync_reason': instance.resyncReason,
      'resync_required': instance.resyncRequired,
    };
