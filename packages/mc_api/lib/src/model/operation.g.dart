// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationCWProxy {
  Operation cancellable(bool cancellable);

  Operation createdAt(num createdAt);

  Operation error(String? error);

  Operation errorType(String? errorType);

  Operation finishedAt(num? finishedAt);

  Operation id(String id);

  Operation kind(String kind);

  Operation state(OperationStateEnum state);

  Operation target(String? target);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Operation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Operation(...).copyWith(id: 12, name: "My name")
  /// ````
  Operation call({
    bool cancellable,
    num createdAt,
    String? error,
    String? errorType,
    num? finishedAt,
    String id,
    String kind,
    OperationStateEnum state,
    String? target,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperation.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperation.copyWith.fieldName(...)`
class _$OperationCWProxyImpl implements _$OperationCWProxy {
  const _$OperationCWProxyImpl(this._value);

  final Operation _value;

  @override
  Operation cancellable(bool cancellable) => this(cancellable: cancellable);

  @override
  Operation createdAt(num createdAt) => this(createdAt: createdAt);

  @override
  Operation error(String? error) => this(error: error);

  @override
  Operation errorType(String? errorType) => this(errorType: errorType);

  @override
  Operation finishedAt(num? finishedAt) => this(finishedAt: finishedAt);

  @override
  Operation id(String id) => this(id: id);

  @override
  Operation kind(String kind) => this(kind: kind);

  @override
  Operation state(OperationStateEnum state) => this(state: state);

  @override
  Operation target(String? target) => this(target: target);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Operation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Operation(...).copyWith(id: 12, name: "My name")
  /// ````
  Operation call({
    Object? cancellable = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? error = const $CopyWithPlaceholder(),
    Object? errorType = const $CopyWithPlaceholder(),
    Object? finishedAt = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? target = const $CopyWithPlaceholder(),
  }) {
    return Operation(
      cancellable: cancellable == const $CopyWithPlaceholder()
          ? _value.cancellable
          // ignore: cast_nullable_to_non_nullable
          : cancellable as bool,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as num,
      error: error == const $CopyWithPlaceholder()
          ? _value.error
          // ignore: cast_nullable_to_non_nullable
          : error as String?,
      errorType: errorType == const $CopyWithPlaceholder()
          ? _value.errorType
          // ignore: cast_nullable_to_non_nullable
          : errorType as String?,
      finishedAt: finishedAt == const $CopyWithPlaceholder()
          ? _value.finishedAt
          // ignore: cast_nullable_to_non_nullable
          : finishedAt as num?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as String,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as OperationStateEnum,
      target: target == const $CopyWithPlaceholder()
          ? _value.target
          // ignore: cast_nullable_to_non_nullable
          : target as String?,
    );
  }
}

extension $OperationCopyWith on Operation {
  /// Returns a callable class that can be used as follows: `instanceOfOperation.copyWith(...)` or like so:`instanceOfOperation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationCWProxy get copyWith => _$OperationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Operation _$OperationFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Operation',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'cancellable',
        'created_at',
        'error',
        'error_type',
        'finished_at',
        'id',
        'kind',
        'state',
        'target',
      ],
    );
    final val = Operation(
      cancellable: $checkedConvert('cancellable', (v) => v as bool),
      createdAt: $checkedConvert('created_at', (v) => v as num),
      error: $checkedConvert('error', (v) => v as String?),
      errorType: $checkedConvert('error_type', (v) => v as String?),
      finishedAt: $checkedConvert('finished_at', (v) => v as num?),
      id: $checkedConvert('id', (v) => v as String),
      kind: $checkedConvert('kind', (v) => v as String),
      state: $checkedConvert(
        'state',
        (v) => $enumDecode(
          _$OperationStateEnumEnumMap,
          v,
          unknownValue: OperationStateEnum.unknownDefaultOpenApi,
        ),
      ),
      target: $checkedConvert('target', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'createdAt': 'created_at',
    'errorType': 'error_type',
    'finishedAt': 'finished_at',
  },
);

Map<String, dynamic> _$OperationToJson(Operation instance) => <String, dynamic>{
  'cancellable': instance.cancellable,
  'created_at': instance.createdAt,
  'error': instance.error,
  'error_type': instance.errorType,
  'finished_at': instance.finishedAt,
  'id': instance.id,
  'kind': instance.kind,
  'state': _$OperationStateEnumEnumMap[instance.state]!,
  'target': instance.target,
};

const _$OperationStateEnumEnumMap = {
  OperationStateEnum.running: 'running',
  OperationStateEnum.succeeded: 'succeeded',
  OperationStateEnum.failed: 'failed',
  OperationStateEnum.cancelled: 'cancelled',
  OperationStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
