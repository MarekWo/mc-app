// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationListCWProxy {
  OperationList operations(List<Operation> operations);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationList(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationList call({List<Operation> operations});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperationList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperationList.copyWith.fieldName(...)`
class _$OperationListCWProxyImpl implements _$OperationListCWProxy {
  const _$OperationListCWProxyImpl(this._value);

  final OperationList _value;

  @override
  OperationList operations(List<Operation> operations) =>
      this(operations: operations);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationList(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationList call({Object? operations = const $CopyWithPlaceholder()}) {
    return OperationList(
      operations: operations == const $CopyWithPlaceholder()
          ? _value.operations
          // ignore: cast_nullable_to_non_nullable
          : operations as List<Operation>,
    );
  }
}

extension $OperationListCopyWith on OperationList {
  /// Returns a callable class that can be used as follows: `instanceOfOperationList.copyWith(...)` or like so:`instanceOfOperationList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationListCWProxy get copyWith => _$OperationListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationList _$OperationListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OperationList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['operations']);
      final val = OperationList(
        operations: $checkedConvert(
          'operations',
          (v) => (v as List<dynamic>)
              .map((e) => Operation.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OperationListToJson(OperationList instance) =>
    <String, dynamic>{
      'operations': instance.operations.map((e) => e.toJson()).toList(),
    };
