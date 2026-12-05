// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_event.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SyncEventCWProxy {
  SyncEvent conversation(String? conversation);

  SyncEvent cursor(String cursor);

  SyncEvent data(Map<String, Object?>? data);

  SyncEvent id(String id);

  SyncEvent kind(String kind);

  SyncEvent ts(int ts);

  SyncEvent type(String type);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncEvent call({
    String? conversation,
    String cursor,
    Map<String, Object?>? data,
    String id,
    String kind,
    int ts,
    String type,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSyncEvent.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSyncEvent.copyWith.fieldName(...)`
class _$SyncEventCWProxyImpl implements _$SyncEventCWProxy {
  const _$SyncEventCWProxyImpl(this._value);

  final SyncEvent _value;

  @override
  SyncEvent conversation(String? conversation) =>
      this(conversation: conversation);

  @override
  SyncEvent cursor(String cursor) => this(cursor: cursor);

  @override
  SyncEvent data(Map<String, Object?>? data) => this(data: data);

  @override
  SyncEvent id(String id) => this(id: id);

  @override
  SyncEvent kind(String kind) => this(kind: kind);

  @override
  SyncEvent ts(int ts) => this(ts: ts);

  @override
  SyncEvent type(String type) => this(type: type);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SyncEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SyncEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  SyncEvent call({
    Object? conversation = const $CopyWithPlaceholder(),
    Object? cursor = const $CopyWithPlaceholder(),
    Object? data = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? ts = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
  }) {
    return SyncEvent(
      conversation: conversation == const $CopyWithPlaceholder()
          ? _value.conversation
          // ignore: cast_nullable_to_non_nullable
          : conversation as String?,
      cursor: cursor == const $CopyWithPlaceholder()
          ? _value.cursor
          // ignore: cast_nullable_to_non_nullable
          : cursor as String,
      data: data == const $CopyWithPlaceholder()
          ? _value.data
          // ignore: cast_nullable_to_non_nullable
          : data as Map<String, Object?>?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as String,
      ts: ts == const $CopyWithPlaceholder()
          ? _value.ts
          // ignore: cast_nullable_to_non_nullable
          : ts as int,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
    );
  }
}

extension $SyncEventCopyWith on SyncEvent {
  /// Returns a callable class that can be used as follows: `instanceOfSyncEvent.copyWith(...)` or like so:`instanceOfSyncEvent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SyncEventCWProxy get copyWith => _$SyncEventCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncEvent _$SyncEventFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SyncEvent', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'conversation',
          'cursor',
          'data',
          'id',
          'kind',
          'ts',
          'type',
        ],
      );
      final val = SyncEvent(
        conversation: $checkedConvert('conversation', (v) => v as String?),
        cursor: $checkedConvert('cursor', (v) => v as String),
        data: $checkedConvert('data', (v) => v as Map<String, dynamic>?),
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert('kind', (v) => v as String),
        ts: $checkedConvert('ts', (v) => (v as num).toInt()),
        type: $checkedConvert('type', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SyncEventToJson(SyncEvent instance) => <String, dynamic>{
  'conversation': instance.conversation,
  'cursor': instance.cursor,
  'data': instance.data,
  'id': instance.id,
  'kind': instance.kind,
  'ts': instance.ts,
  'type': instance.type,
};
