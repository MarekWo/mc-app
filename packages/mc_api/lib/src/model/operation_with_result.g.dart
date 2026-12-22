// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_with_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationWithResultCWProxy {
  OperationWithResult cancellable(bool cancellable);

  OperationWithResult createdAt(num createdAt);

  OperationWithResult error(String? error);

  OperationWithResult errorType(String? errorType);

  OperationWithResult finishedAt(num? finishedAt);

  OperationWithResult id(String id);

  OperationWithResult kind(String kind);

  OperationWithResult progress(OperationProgressInfo? progress);

  OperationWithResult result(Object? result);

  OperationWithResult state(OperationWithResultStateEnum state);

  OperationWithResult target(String? target);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationWithResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationWithResult(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationWithResult call({
    bool cancellable,
    num createdAt,
    String? error,
    String? errorType,
    num? finishedAt,
    String id,
    String kind,
    OperationProgressInfo? progress,
    Object? result,
    OperationWithResultStateEnum state,
    String? target,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperationWithResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperationWithResult.copyWith.fieldName(...)`
class _$OperationWithResultCWProxyImpl implements _$OperationWithResultCWProxy {
  const _$OperationWithResultCWProxyImpl(this._value);

  final OperationWithResult _value;

  @override
  OperationWithResult cancellable(bool cancellable) =>
      this(cancellable: cancellable);

  @override
  OperationWithResult createdAt(num createdAt) => this(createdAt: createdAt);

  @override
  OperationWithResult error(String? error) => this(error: error);

  @override
  OperationWithResult errorType(String? errorType) =>
      this(errorType: errorType);

  @override
  OperationWithResult finishedAt(num? finishedAt) =>
      this(finishedAt: finishedAt);

  @override
  OperationWithResult id(String id) => this(id: id);

  @override
  OperationWithResult kind(String kind) => this(kind: kind);

  @override
  OperationWithResult progress(OperationProgressInfo? progress) =>
      this(progress: progress);

  @override
  OperationWithResult result(Object? result) => this(result: result);

  @override
  OperationWithResult state(OperationWithResultStateEnum state) =>
      this(state: state);

  @override
  OperationWithResult target(String? target) => this(target: target);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationWithResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationWithResult(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationWithResult call({
    Object? cancellable = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? error = const $CopyWithPlaceholder(),
    Object? errorType = const $CopyWithPlaceholder(),
    Object? finishedAt = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? progress = const $CopyWithPlaceholder(),
    Object? result = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? target = const $CopyWithPlaceholder(),
  }) {
    return OperationWithResult(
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
      progress: progress == const $CopyWithPlaceholder()
          ? _value.progress
          // ignore: cast_nullable_to_non_nullable
          : progress as OperationProgressInfo?,
      result: result == const $CopyWithPlaceholder()
          ? _value.result
          // ignore: cast_nullable_to_non_nullable
          : result as Object?,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as OperationWithResultStateEnum,
      target: target == const $CopyWithPlaceholder()
          ? _value.target
          // ignore: cast_nullable_to_non_nullable
          : target as String?,
    );
  }
}

extension $OperationWithResultCopyWith on OperationWithResult {
  /// Returns a callable class that can be used as follows: `instanceOfOperationWithResult.copyWith(...)` or like so:`instanceOfOperationWithResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationWithResultCWProxy get copyWith =>
      _$OperationWithResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationWithResult _$OperationWithResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'OperationWithResult',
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
        final val = OperationWithResult(
          cancellable: $checkedConvert('cancellable', (v) => v as bool),
          createdAt: $checkedConvert('created_at', (v) => v as num),
          error: $checkedConvert('error', (v) => v as String?),
          errorType: $checkedConvert('error_type', (v) => v as String?),
          finishedAt: $checkedConvert('finished_at', (v) => v as num?),
          id: $checkedConvert('id', (v) => v as String),
          kind: $checkedConvert('kind', (v) => v as String),
          progress: $checkedConvert(
            'progress',
            (v) => v == null
                ? null
                : OperationProgressInfo.fromJson(v as Map<String, dynamic>),
          ),
          result: $checkedConvert('result', (v) => v),
          state: $checkedConvert(
            'state',
            (v) => $enumDecode(
              _$OperationWithResultStateEnumEnumMap,
              v,
              unknownValue: OperationWithResultStateEnum.unknownDefaultOpenApi,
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

Map<String, dynamic> _$OperationWithResultToJson(
  OperationWithResult instance,
) => <String, dynamic>{
  'cancellable': instance.cancellable,
  'created_at': instance.createdAt,
  'error': instance.error,
  'error_type': instance.errorType,
  'finished_at': instance.finishedAt,
  'id': instance.id,
  'kind': instance.kind,
  'progress': ?instance.progress?.toJson(),
  'result': ?instance.result,
  'state': _$OperationWithResultStateEnumEnumMap[instance.state]!,
  'target': instance.target,
};

const _$OperationWithResultStateEnumEnumMap = {
  OperationWithResultStateEnum.running: 'running',
  OperationWithResultStateEnum.succeeded: 'succeeded',
  OperationWithResultStateEnum.failed: 'failed',
  OperationWithResultStateEnum.cancelled: 'cancelled',
  OperationWithResultStateEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
