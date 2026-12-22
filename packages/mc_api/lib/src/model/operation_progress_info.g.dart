// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_progress_info.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationProgressInfoCWProxy {
  OperationProgressInfo deleted(int? deleted);

  OperationProgressInfo done(int? done);

  OperationProgressInfo failed(int? failed);

  OperationProgressInfo field(String? field);

  OperationProgressInfo outcome(String? outcome);

  OperationProgressInfo phase(String? phase);

  OperationProgressInfo publicKey(String? publicKey);

  OperationProgressInfo status(String? status);

  OperationProgressInfo total(int? total);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationProgressInfo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationProgressInfo(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationProgressInfo call({
    int? deleted,
    int? done,
    int? failed,
    String? field,
    String? outcome,
    String? phase,
    String? publicKey,
    String? status,
    int? total,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOperationProgressInfo.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOperationProgressInfo.copyWith.fieldName(...)`
class _$OperationProgressInfoCWProxyImpl
    implements _$OperationProgressInfoCWProxy {
  const _$OperationProgressInfoCWProxyImpl(this._value);

  final OperationProgressInfo _value;

  @override
  OperationProgressInfo deleted(int? deleted) => this(deleted: deleted);

  @override
  OperationProgressInfo done(int? done) => this(done: done);

  @override
  OperationProgressInfo failed(int? failed) => this(failed: failed);

  @override
  OperationProgressInfo field(String? field) => this(field: field);

  @override
  OperationProgressInfo outcome(String? outcome) => this(outcome: outcome);

  @override
  OperationProgressInfo phase(String? phase) => this(phase: phase);

  @override
  OperationProgressInfo publicKey(String? publicKey) =>
      this(publicKey: publicKey);

  @override
  OperationProgressInfo status(String? status) => this(status: status);

  @override
  OperationProgressInfo total(int? total) => this(total: total);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OperationProgressInfo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OperationProgressInfo(...).copyWith(id: 12, name: "My name")
  /// ````
  OperationProgressInfo call({
    Object? deleted = const $CopyWithPlaceholder(),
    Object? done = const $CopyWithPlaceholder(),
    Object? failed = const $CopyWithPlaceholder(),
    Object? field = const $CopyWithPlaceholder(),
    Object? outcome = const $CopyWithPlaceholder(),
    Object? phase = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return OperationProgressInfo(
      deleted: deleted == const $CopyWithPlaceholder()
          ? _value.deleted
          // ignore: cast_nullable_to_non_nullable
          : deleted as int?,
      done: done == const $CopyWithPlaceholder()
          ? _value.done
          // ignore: cast_nullable_to_non_nullable
          : done as int?,
      failed: failed == const $CopyWithPlaceholder()
          ? _value.failed
          // ignore: cast_nullable_to_non_nullable
          : failed as int?,
      field: field == const $CopyWithPlaceholder()
          ? _value.field
          // ignore: cast_nullable_to_non_nullable
          : field as String?,
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as String?,
      phase: phase == const $CopyWithPlaceholder()
          ? _value.phase
          // ignore: cast_nullable_to_non_nullable
          : phase as String?,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as String?,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int?,
    );
  }
}

extension $OperationProgressInfoCopyWith on OperationProgressInfo {
  /// Returns a callable class that can be used as follows: `instanceOfOperationProgressInfo.copyWith(...)` or like so:`instanceOfOperationProgressInfo.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OperationProgressInfoCWProxy get copyWith =>
      _$OperationProgressInfoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OperationProgressInfo _$OperationProgressInfoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OperationProgressInfo', json, ($checkedConvert) {
  final val = OperationProgressInfo(
    deleted: $checkedConvert('deleted', (v) => (v as num?)?.toInt()),
    done: $checkedConvert('done', (v) => (v as num?)?.toInt()),
    failed: $checkedConvert('failed', (v) => (v as num?)?.toInt()),
    field: $checkedConvert('field', (v) => v as String?),
    outcome: $checkedConvert('outcome', (v) => v as String?),
    phase: $checkedConvert('phase', (v) => v as String?),
    publicKey: $checkedConvert('public_key', (v) => v as String?),
    status: $checkedConvert('status', (v) => v as String?),
    total: $checkedConvert('total', (v) => (v as num?)?.toInt()),
  );
  return val;
}, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$OperationProgressInfoToJson(
  OperationProgressInfo instance,
) => <String, dynamic>{
  'deleted': ?instance.deleted,
  'done': ?instance.done,
  'failed': ?instance.failed,
  'field': ?instance.field,
  'outcome': ?instance.outcome,
  'phase': ?instance.phase,
  'public_key': ?instance.publicKey,
  'status': ?instance.status,
  'total': ?instance.total,
};
