// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_neighbour_remove_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterNeighbourRemoveResultCWProxy {
  RepeaterNeighbourRemoveResult all(bool all);

  RepeaterNeighbourRemoveResult message(String? message);

  RepeaterNeighbourRemoveResult outcome(
    RepeaterNeighbourRemoveResultOutcomeEnum outcome,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighbourRemoveResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighbourRemoveResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighbourRemoveResult call({
    bool all,
    String? message,
    RepeaterNeighbourRemoveResultOutcomeEnum outcome,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterNeighbourRemoveResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterNeighbourRemoveResult.copyWith.fieldName(...)`
class _$RepeaterNeighbourRemoveResultCWProxyImpl
    implements _$RepeaterNeighbourRemoveResultCWProxy {
  const _$RepeaterNeighbourRemoveResultCWProxyImpl(this._value);

  final RepeaterNeighbourRemoveResult _value;

  @override
  RepeaterNeighbourRemoveResult all(bool all) => this(all: all);

  @override
  RepeaterNeighbourRemoveResult message(String? message) =>
      this(message: message);

  @override
  RepeaterNeighbourRemoveResult outcome(
    RepeaterNeighbourRemoveResultOutcomeEnum outcome,
  ) => this(outcome: outcome);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighbourRemoveResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighbourRemoveResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighbourRemoveResult call({
    Object? all = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? outcome = const $CopyWithPlaceholder(),
  }) {
    return RepeaterNeighbourRemoveResult(
      all: all == const $CopyWithPlaceholder()
          ? _value.all
          // ignore: cast_nullable_to_non_nullable
          : all as bool,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String?,
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as RepeaterNeighbourRemoveResultOutcomeEnum,
    );
  }
}

extension $RepeaterNeighbourRemoveResultCopyWith
    on RepeaterNeighbourRemoveResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterNeighbourRemoveResult.copyWith(...)` or like so:`instanceOfRepeaterNeighbourRemoveResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterNeighbourRemoveResultCWProxy get copyWith =>
      _$RepeaterNeighbourRemoveResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterNeighbourRemoveResult _$RepeaterNeighbourRemoveResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterNeighbourRemoveResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['all', 'message', 'outcome']);
  final val = RepeaterNeighbourRemoveResult(
    all: $checkedConvert('all', (v) => v as bool),
    message: $checkedConvert('message', (v) => v as String?),
    outcome: $checkedConvert(
      'outcome',
      (v) => $enumDecode(
        _$RepeaterNeighbourRemoveResultOutcomeEnumEnumMap,
        v,
        unknownValue:
            RepeaterNeighbourRemoveResultOutcomeEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$RepeaterNeighbourRemoveResultToJson(
  RepeaterNeighbourRemoveResult instance,
) => <String, dynamic>{
  'all': instance.all,
  'message': instance.message,
  'outcome':
      _$RepeaterNeighbourRemoveResultOutcomeEnumEnumMap[instance.outcome]!,
};

const _$RepeaterNeighbourRemoveResultOutcomeEnumEnumMap = {
  RepeaterNeighbourRemoveResultOutcomeEnum.applied: 'applied',
  RepeaterNeighbourRemoveResultOutcomeEnum.refused: 'refused',
  RepeaterNeighbourRemoveResultOutcomeEnum.unsupported: 'unsupported',
  RepeaterNeighbourRemoveResultOutcomeEnum.failed: 'failed',
  RepeaterNeighbourRemoveResultOutcomeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
