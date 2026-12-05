// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_progress.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationProgressCWProxy {
  OperationProgress cancellable(bool cancellable);

  OperationProgress createdAt(num createdAt);

  OperationProgress error(String? error);

  OperationProgress errorType(String? errorType);

  OperationProgress finishedAt(num? finishedAt);

  OperationProgress id(String id);

  OperationProgress info(OperationProgressInfo info);

  OperationProgress kind(String kind);

  OperationProgress state(OperationProgressStateEnum state);

  OperationProgress target(String? target);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationProgress(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationProgress(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationProgress call({
    bool cancellable,
    num createdAt,
    String? error,
    String? errorType,
    num? finishedAt,
    String id,
    OperationProgressInfo info,
    String kind,
    OperationProgressStateEnum state,
    String? target,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperationProgress.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperationProgress.copyWith.fieldName(...)`
class _$OperationProgressCWProxyImpl implements _$OperationProgressCWProxy {
  const _$OperationProgressCWProxyImpl(this._value);

  final OperationProgress _value;

  @override
  OperationProgress cancellable(bool cancellable) =>
      this(cancellable: cancellable);

  @override
  OperationProgress createdAt(num createdAt) => this(createdAt: createdAt);

  @override
  OperationProgress error(String? error) => this(error: error);

  @override
  OperationProgress errorType(String? errorType) => this(errorType: errorType);

  @override
  OperationProgress finishedAt(num? finishedAt) => this(finishedAt: finishedAt);

  @override
  OperationProgress id(String id) => this(id: id);

  @override
  OperationProgress info(OperationProgressInfo info) => this(info: info);

  @override
  OperationProgress kind(String kind) => this(kind: kind);

  @override
  OperationProgress state(OperationProgressStateEnum state) =>
      this(state: state);

  @override
  OperationProgress target(String? target) => this(target: target);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationProgress(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationProgress(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationProgress call({
    Object? cancellable = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? error = const $CopyWithPlaceholder(),
    Object? errorType = const $CopyWithPlaceholder(),
    Object? finishedAt = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? info = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? target = const $CopyWithPlaceholder(),
  }) {
    return OperationProgress(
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
      info: info == const $CopyWithPlaceholder()
          ? _value.info
          // ignore: cast_nullable_to_non_nullable
          : info as OperationProgressInfo,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as String,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as OperationProgressStateEnum,
      target: target == const $CopyWithPlaceholder()
          ? _value.target
          // ignore: cast_nullable_to_non_nullable
          : target as String?,
    );
  }
}

extension $OperationProgressCopyWith on OperationProgress {
  /// Returns a callable class that can be used as follows: `instanceOfOperationProgress.copyWith(...)` or like so:`instanceOfOperationProgress.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationProgressCWProxy get copyWith =>
      _$OperationProgressCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationProgress _$OperationProgressFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'OperationProgress',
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
            'info',
            'kind',
            'state',
            'target',
          ],
        );
        final val = OperationProgress(
          cancellable: $checkedConvert('cancellable', (v) => v as bool),
          createdAt: $checkedConvert('created_at', (v) => v as num),
          error: $checkedConvert('error', (v) => v as String?),
          errorType: $checkedConvert('error_type', (v) => v as String?),
          finishedAt: $checkedConvert('finished_at', (v) => v as num?),
          id: $checkedConvert('id', (v) => v as String),
          info: $checkedConvert(
            'info',
            (v) => OperationProgressInfo.fromJson(v as Map<String, dynamic>),
          ),
          kind: $checkedConvert('kind', (v) => v as String),
          state: $checkedConvert(
            'state',
            (v) => $enumDecode(
              _$OperationProgressStateEnumEnumMap,
              v,
              unknownValue: OperationProgressStateEnum.unknownDefaultOpenApi,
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

Map<String, dynamic> _$OperationProgressToJson(OperationProgress instance) =>
    <String, dynamic>{
      'cancellable': instance.cancellable,
      'created_at': instance.createdAt,
      'error': instance.error,
      'error_type': instance.errorType,
      'finished_at': instance.finishedAt,
      'id': instance.id,
      'info': instance.info.toJson(),
      'kind': instance.kind,
      'state': _$OperationProgressStateEnumEnumMap[instance.state]!,
      'target': instance.target,
    };

const _$OperationProgressStateEnumEnumMap = {
  OperationProgressStateEnum.running: 'running',
  OperationProgressStateEnum.succeeded: 'succeeded',
  OperationProgressStateEnum.failed: 'failed',
  OperationProgressStateEnum.cancelled: 'cancelled',
  OperationProgressStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
