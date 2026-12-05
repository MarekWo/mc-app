// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationEnvelopeCWProxy {
  OperationEnvelope operation(Operation operation);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationEnvelope call({Operation operation});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperationEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperationEnvelope.copyWith.fieldName(...)`
class _$OperationEnvelopeCWProxyImpl implements _$OperationEnvelopeCWProxy {
  const _$OperationEnvelopeCWProxyImpl(this._value);

  final OperationEnvelope _value;

  @override
  OperationEnvelope operation(Operation operation) =>
      this(operation: operation);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationEnvelope call({Object? operation = const $CopyWithPlaceholder()}) {
    return OperationEnvelope(
      operation: operation == const $CopyWithPlaceholder()
          ? _value.operation
          // ignore: cast_nullable_to_non_nullable
          : operation as Operation,
    );
  }
}

extension $OperationEnvelopeCopyWith on OperationEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfOperationEnvelope.copyWith(...)` or like so:`instanceOfOperationEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationEnvelopeCWProxy get copyWith =>
      _$OperationEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationEnvelope _$OperationEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OperationEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['operation']);
      final val = OperationEnvelope(
        operation: $checkedConvert(
          'operation',
          (v) => Operation.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OperationEnvelopeToJson(OperationEnvelope instance) =>
    <String, dynamic>{'operation': instance.operation.toJson()};
