// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReadRequestCWProxy {
  ReadRequest messageId(String? messageId);

  ReadRequest ts(int? ts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReadRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReadRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ReadRequest call({String? messageId, int? ts});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfReadRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfReadRequest.copyWith.fieldName(...)`
class _$ReadRequestCWProxyImpl implements _$ReadRequestCWProxy {
  const _$ReadRequestCWProxyImpl(this._value);

  final ReadRequest _value;

  @override
  ReadRequest messageId(String? messageId) => this(messageId: messageId);

  @override
  ReadRequest ts(int? ts) => this(ts: ts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReadRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReadRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ReadRequest call({
    Object? messageId = const $CopyWithPlaceholder(),
    Object? ts = const $CopyWithPlaceholder(),
  }) {
    return ReadRequest(
      messageId: messageId == const $CopyWithPlaceholder()
          ? _value.messageId
          // ignore: cast_nullable_to_non_nullable
          : messageId as String?,
      ts: ts == const $CopyWithPlaceholder()
          ? _value.ts
          // ignore: cast_nullable_to_non_nullable
          : ts as int?,
    );
  }
}

extension $ReadRequestCopyWith on ReadRequest {
  /// Returns a callable class that can be used as follows: `instanceOfReadRequest.copyWith(...)` or like so:`instanceOfReadRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReadRequestCWProxy get copyWith => _$ReadRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReadRequest _$ReadRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReadRequest', json, ($checkedConvert) {
      final val = ReadRequest(
        messageId: $checkedConvert('message_id', (v) => v as String?),
        ts: $checkedConvert('ts', (v) => (v as num?)?.toInt()),
      );
      return val;
    }, fieldKeyMap: const {'messageId': 'message_id'});

Map<String, dynamic> _$ReadRequestToJson(ReadRequest instance) =>
    <String, dynamic>{'message_id': ?instance.messageId, 'ts': ?instance.ts};
