// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SyncPageCWProxy {
  SyncPage cursor(String cursor);

  SyncPage events(List<SyncEvent> events);

  SyncPage more(bool more);

  SyncPage radio(String? radio);

  SyncPage resyncReason(String? resyncReason);

  SyncPage resyncRequired(bool resyncRequired);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncPage(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncPage call({
    String cursor,
    List<SyncEvent> events,
    bool more,
    String? radio,
    String? resyncReason,
    bool resyncRequired,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSyncPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSyncPage.copyWith.fieldName(...)`
class _$SyncPageCWProxyImpl implements _$SyncPageCWProxy {
  const _$SyncPageCWProxyImpl(this._value);

  final SyncPage _value;

  @override
  SyncPage cursor(String cursor) => this(cursor: cursor);

  @override
  SyncPage events(List<SyncEvent> events) => this(events: events);

  @override
  SyncPage more(bool more) => this(more: more);

  @override
  SyncPage radio(String? radio) => this(radio: radio);

  @override
  SyncPage resyncReason(String? resyncReason) =>
      this(resyncReason: resyncReason);

  @override
  SyncPage resyncRequired(bool resyncRequired) =>
      this(resyncRequired: resyncRequired);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncPage(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncPage call({
    Object? cursor = const $CopyWithPlaceholder(),
    Object? events = const $CopyWithPlaceholder(),
    Object? more = const $CopyWithPlaceholder(),
    Object? radio = const $CopyWithPlaceholder(),
    Object? resyncReason = const $CopyWithPlaceholder(),
    Object? resyncRequired = const $CopyWithPlaceholder(),
  }) {
    return SyncPage(
      cursor: cursor == const $CopyWithPlaceholder()
          ? _value.cursor
          // ignore: cast_nullable_to_non_nullable
          : cursor as String,
      events: events == const $CopyWithPlaceholder()
          ? _value.events
          // ignore: cast_nullable_to_non_nullable
          : events as List<SyncEvent>,
      more: more == const $CopyWithPlaceholder()
          ? _value.more
          // ignore: cast_nullable_to_non_nullable
          : more as bool,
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

extension $SyncPageCopyWith on SyncPage {
  /// Returns a callable class that can be used as follows: `instanceOfSyncPage.copyWith(...)` or like so:`instanceOfSyncPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SyncPageCWProxy get copyWith => _$SyncPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncPage _$SyncPageFromJson(Map<String, dynamic> json) => $checkedCreate(
  'SyncPage',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'cursor',
        'events',
        'more',
        'radio',
        'resync_reason',
        'resync_required',
      ],
    );
    final val = SyncPage(
      cursor: $checkedConvert('cursor', (v) => v as String),
      events: $checkedConvert(
        'events',
        (v) => (v as List<dynamic>)
            .map((e) => SyncEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      more: $checkedConvert('more', (v) => v as bool),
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

Map<String, dynamic> _$SyncPageToJson(SyncPage instance) => <String, dynamic>{
  'cursor': instance.cursor,
  'events': instance.events.map((e) => e.toJson()).toList(),
  'more': instance.more,
  'radio': instance.radio,
  'resync_reason': instance.resyncReason,
  'resync_required': instance.resyncRequired,
};
