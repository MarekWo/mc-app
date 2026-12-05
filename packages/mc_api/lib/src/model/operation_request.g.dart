// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationRequestCWProxy {
  OperationRequest kind(String kind);

  OperationRequest params(Map<String, Object?>? params);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationRequest call({String kind, Map<String, Object?>? params});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperationRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperationRequest.copyWith.fieldName(...)`
class _$OperationRequestCWProxyImpl implements _$OperationRequestCWProxy {
  const _$OperationRequestCWProxyImpl(this._value);

  final OperationRequest _value;

  @override
  OperationRequest kind(String kind) => this(kind: kind);

  @override
  OperationRequest params(Map<String, Object?>? params) => this(params: params);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationRequest call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? params = const $CopyWithPlaceholder(),
  }) {
    return OperationRequest(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as String,
      params: params == const $CopyWithPlaceholder()
          ? _value.params
          // ignore: cast_nullable_to_non_nullable
          : params as Map<String, Object?>?,
    );
  }
}

extension $OperationRequestCopyWith on OperationRequest {
  /// Returns a callable class that can be used as follows: `instanceOfOperationRequest.copyWith(...)` or like so:`instanceOfOperationRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationRequestCWProxy get copyWith => _$OperationRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationRequest _$OperationRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OperationRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['kind']);
      final val = OperationRequest(
        kind: $checkedConvert('kind', (v) => v as String),
        params: $checkedConvert('params', (v) => v as Map<String, dynamic>?),
      );
      return val;
    });

Map<String, dynamic> _$OperationRequestToJson(OperationRequest instance) =>
    <String, dynamic>{'kind': instance.kind, 'params': ?instance.params};
