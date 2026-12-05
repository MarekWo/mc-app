// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resend_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ResendRequestCWProxy {
  ResendRequest clientId(String? clientId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResendRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResendRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ResendRequest call({String? clientId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfResendRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfResendRequest.copyWith.fieldName(...)`
class _$ResendRequestCWProxyImpl implements _$ResendRequestCWProxy {
  const _$ResendRequestCWProxyImpl(this._value);

  final ResendRequest _value;

  @override
  ResendRequest clientId(String? clientId) => this(clientId: clientId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ResendRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ResendRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ResendRequest call({Object? clientId = const $CopyWithPlaceholder()}) {
    return ResendRequest(
      clientId: clientId == const $CopyWithPlaceholder()
          ? _value.clientId
          // ignore: cast_nullable_to_non_nullable
          : clientId as String?,
    );
  }
}

extension $ResendRequestCopyWith on ResendRequest {
  /// Returns a callable class that can be used as follows: `instanceOfResendRequest.copyWith(...)` or like so:`instanceOfResendRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ResendRequestCWProxy get copyWith => _$ResendRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResendRequest _$ResendRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ResendRequest', json, ($checkedConvert) {
      final val = ResendRequest(
        clientId: $checkedConvert('client_id', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'clientId': 'client_id'});

Map<String, dynamic> _$ResendRequestToJson(ResendRequest instance) =>
    <String, dynamic>{'client_id': ?instance.clientId};
