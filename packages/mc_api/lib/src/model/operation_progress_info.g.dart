// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_progress_info.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OperationProgressInfoCWProxy {
  OperationProgressInfo done(int? done);

  OperationProgressInfo field(String? field);

  OperationProgressInfo outcome(String? outcome);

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
    int? done,
    String? field,
    String? outcome,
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
  OperationProgressInfo done(int? done) => this(done: done);

  @override
  OperationProgressInfo field(String? field) => this(field: field);

  @override
  OperationProgressInfo outcome(String? outcome) => this(outcome: outcome);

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
    Object? done = const $CopyWithPlaceholder(),
    Object? field = const $CopyWithPlaceholder(),
    Object? outcome = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return OperationProgressInfo(
      done: done == const $CopyWithPlaceholder()
          ? _value.done
          // ignore: cast_nullable_to_non_nullable
          : done as int?,
      field: field == const $CopyWithPlaceholder()
          ? _value.field
          // ignore: cast_nullable_to_non_nullable
          : field as String?,
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as String?,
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
    done: $checkedConvert('done', (v) => (v as num?)?.toInt()),
    field: $checkedConvert('field', (v) => v as String?),
    outcome: $checkedConvert('outcome', (v) => v as String?),
    publicKey: $checkedConvert('public_key', (v) => v as String?),
    status: $checkedConvert('status', (v) => v as String?),
    total: $checkedConvert('total', (v) => (v as num?)?.toInt()),
  );
  return val;
}, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$OperationProgressInfoToJson(
  OperationProgressInfo instance,
) => <String, dynamic>{
  'done': ?instance.done,
  'field': ?instance.field,
  'outcome': ?instance.outcome,
  'public_key': ?instance.publicKey,
  'status': ?instance.status,
  'total': ?instance.total,
};
