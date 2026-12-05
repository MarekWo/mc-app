// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SendRequestCWProxy {
  SendRequest clientId(String? clientId);

  SendRequest text(String text);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SendRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SendRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  SendRequest call({String? clientId, String text});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSendRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSendRequest.copyWith.fieldName(...)`
class _$SendRequestCWProxyImpl implements _$SendRequestCWProxy {
  const _$SendRequestCWProxyImpl(this._value);

  final SendRequest _value;

  @override
  SendRequest clientId(String? clientId) => this(clientId: clientId);

  @override
  SendRequest text(String text) => this(text: text);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SendRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SendRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  SendRequest call({
    Object? clientId = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return SendRequest(
      clientId: clientId == const $CopyWithPlaceholder()
          ? _value.clientId
          // ignore: cast_nullable_to_non_nullable
          : clientId as String?,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $SendRequestCopyWith on SendRequest {
  /// Returns a callable class that can be used as follows: `instanceOfSendRequest.copyWith(...)` or like so:`instanceOfSendRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SendRequestCWProxy get copyWith => _$SendRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendRequest _$SendRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['text']);
      final val = SendRequest(
        clientId: $checkedConvert('client_id', (v) => v as String?),
        text: $checkedConvert('text', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'clientId': 'client_id'});

Map<String, dynamic> _$SendRequestToJson(SendRequest instance) =>
    <String, dynamic>{'client_id': ?instance.clientId, 'text': instance.text};
