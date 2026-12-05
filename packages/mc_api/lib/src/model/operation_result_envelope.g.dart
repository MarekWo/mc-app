// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_result_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationResultEnvelopeCWProxy {
  OperationResultEnvelope operation(OperationWithResult operation);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationResultEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationResultEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationResultEnvelope call({OperationWithResult operation});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperationResultEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperationResultEnvelope.copyWith.fieldName(...)`
class _$OperationResultEnvelopeCWProxyImpl
    implements _$OperationResultEnvelopeCWProxy {
  const _$OperationResultEnvelopeCWProxyImpl(this._value);

  final OperationResultEnvelope _value;

  @override
  OperationResultEnvelope operation(OperationWithResult operation) =>
      this(operation: operation);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationResultEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationResultEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationResultEnvelope call({
    Object? operation = const $CopyWithPlaceholder(),
  }) {
    return OperationResultEnvelope(
      operation: operation == const $CopyWithPlaceholder()
          ? _value.operation
          // ignore: cast_nullable_to_non_nullable
          : operation as OperationWithResult,
    );
  }
}

extension $OperationResultEnvelopeCopyWith on OperationResultEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfOperationResultEnvelope.copyWith(...)` or like so:`instanceOfOperationResultEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationResultEnvelopeCWProxy get copyWith =>
      _$OperationResultEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationResultEnvelope _$OperationResultEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OperationResultEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['operation']);
  final val = OperationResultEnvelope(
    operation: $checkedConvert(
      'operation',
      (v) => OperationWithResult.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$OperationResultEnvelopeToJson(
  OperationResultEnvelope instance,
) => <String, dynamic>{'operation': instance.operation.toJson()};
