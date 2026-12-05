// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_action_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterActionResultCWProxy {
  RepeaterActionResult action(String action);

  RepeaterActionResult message(String? message);

  RepeaterActionResult outcome(RepeaterActionResultOutcomeEnum outcome);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterActionResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterActionResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterActionResult call({
    String action,
    String? message,
    RepeaterActionResultOutcomeEnum outcome,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterActionResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterActionResult.copyWith.fieldName(...)`
class _$RepeaterActionResultCWProxyImpl
    implements _$RepeaterActionResultCWProxy {
  const _$RepeaterActionResultCWProxyImpl(this._value);

  final RepeaterActionResult _value;

  @override
  RepeaterActionResult action(String action) => this(action: action);

  @override
  RepeaterActionResult message(String? message) => this(message: message);

  @override
  RepeaterActionResult outcome(RepeaterActionResultOutcomeEnum outcome) =>
      this(outcome: outcome);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterActionResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterActionResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterActionResult call({
    Object? action = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? outcome = const $CopyWithPlaceholder(),
  }) {
    return RepeaterActionResult(
      action: action == const $CopyWithPlaceholder()
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as String,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String?,
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as RepeaterActionResultOutcomeEnum,
    );
  }
}

extension $RepeaterActionResultCopyWith on RepeaterActionResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterActionResult.copyWith(...)` or like so:`instanceOfRepeaterActionResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterActionResultCWProxy get copyWith =>
      _$RepeaterActionResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterActionResult _$RepeaterActionResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterActionResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['action', 'message', 'outcome']);
  final val = RepeaterActionResult(
    action: $checkedConvert('action', (v) => v as String),
    message: $checkedConvert('message', (v) => v as String?),
    outcome: $checkedConvert(
      'outcome',
      (v) => $enumDecode(
        _$RepeaterActionResultOutcomeEnumEnumMap,
        v,
        unknownValue: RepeaterActionResultOutcomeEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$RepeaterActionResultToJson(
  RepeaterActionResult instance,
) => <String, dynamic>{
  'action': instance.action,
  'message': instance.message,
  'outcome': _$RepeaterActionResultOutcomeEnumEnumMap[instance.outcome]!,
};

const _$RepeaterActionResultOutcomeEnumEnumMap = {
  RepeaterActionResultOutcomeEnum.applied: 'applied',
  RepeaterActionResultOutcomeEnum.refused: 'refused',
  RepeaterActionResultOutcomeEnum.unsupported: 'unsupported',
  RepeaterActionResultOutcomeEnum.failed: 'failed',
  RepeaterActionResultOutcomeEnum.sent: 'sent',
  RepeaterActionResultOutcomeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
