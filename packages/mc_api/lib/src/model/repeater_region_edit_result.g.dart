// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_region_edit_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterRegionEditResultCWProxy {
  RepeaterRegionEditResult action(String action);

  RepeaterRegionEditResult floodRestored(bool? floodRestored);

  RepeaterRegionEditResult message(String? message);

  RepeaterRegionEditResult name(String? name);

  RepeaterRegionEditResult outcome(RepeaterRegionEditResultOutcomeEnum outcome);

  RepeaterRegionEditResult parent(String? parent);

  RepeaterRegionEditResult unsaved(bool unsaved);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionEditResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionEditResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionEditResult call({
    String action,
    bool? floodRestored,
    String? message,
    String? name,
    RepeaterRegionEditResultOutcomeEnum outcome,
    String? parent,
    bool unsaved,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterRegionEditResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterRegionEditResult.copyWith.fieldName(...)`
class _$RepeaterRegionEditResultCWProxyImpl
    implements _$RepeaterRegionEditResultCWProxy {
  const _$RepeaterRegionEditResultCWProxyImpl(this._value);

  final RepeaterRegionEditResult _value;

  @override
  RepeaterRegionEditResult action(String action) => this(action: action);

  @override
  RepeaterRegionEditResult floodRestored(bool? floodRestored) =>
      this(floodRestored: floodRestored);

  @override
  RepeaterRegionEditResult message(String? message) => this(message: message);

  @override
  RepeaterRegionEditResult name(String? name) => this(name: name);

  @override
  RepeaterRegionEditResult outcome(
    RepeaterRegionEditResultOutcomeEnum outcome,
  ) => this(outcome: outcome);

  @override
  RepeaterRegionEditResult parent(String? parent) => this(parent: parent);

  @override
  RepeaterRegionEditResult unsaved(bool unsaved) => this(unsaved: unsaved);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionEditResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionEditResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionEditResult call({
    Object? action = const $CopyWithPlaceholder(),
    Object? floodRestored = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? outcome = const $CopyWithPlaceholder(),
    Object? parent = const $CopyWithPlaceholder(),
    Object? unsaved = const $CopyWithPlaceholder(),
  }) {
    return RepeaterRegionEditResult(
      action: action == const $CopyWithPlaceholder()
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as String,
      floodRestored: floodRestored == const $CopyWithPlaceholder()
          ? _value.floodRestored
          // ignore: cast_nullable_to_non_nullable
          : floodRestored as bool?,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as RepeaterRegionEditResultOutcomeEnum,
      parent: parent == const $CopyWithPlaceholder()
          ? _value.parent
          // ignore: cast_nullable_to_non_nullable
          : parent as String?,
      unsaved: unsaved == const $CopyWithPlaceholder()
          ? _value.unsaved
          // ignore: cast_nullable_to_non_nullable
          : unsaved as bool,
    );
  }
}

extension $RepeaterRegionEditResultCopyWith on RepeaterRegionEditResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterRegionEditResult.copyWith(...)` or like so:`instanceOfRepeaterRegionEditResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterRegionEditResultCWProxy get copyWith =>
      _$RepeaterRegionEditResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterRegionEditResult _$RepeaterRegionEditResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterRegionEditResult',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'action',
        'flood_restored',
        'message',
        'name',
        'outcome',
        'parent',
        'unsaved',
      ],
    );
    final val = RepeaterRegionEditResult(
      action: $checkedConvert('action', (v) => v as String),
      floodRestored: $checkedConvert('flood_restored', (v) => v as bool?),
      message: $checkedConvert('message', (v) => v as String?),
      name: $checkedConvert('name', (v) => v as String?),
      outcome: $checkedConvert(
        'outcome',
        (v) => $enumDecode(
          _$RepeaterRegionEditResultOutcomeEnumEnumMap,
          v,
          unknownValue:
              RepeaterRegionEditResultOutcomeEnum.unknownDefaultOpenApi,
        ),
      ),
      parent: $checkedConvert('parent', (v) => v as String?),
      unsaved: $checkedConvert('unsaved', (v) => v as bool),
    );
    return val;
  },
  fieldKeyMap: const {'floodRestored': 'flood_restored'},
);

Map<String, dynamic> _$RepeaterRegionEditResultToJson(
  RepeaterRegionEditResult instance,
) => <String, dynamic>{
  'action': instance.action,
  'flood_restored': instance.floodRestored,
  'message': instance.message,
  'name': instance.name,
  'outcome': _$RepeaterRegionEditResultOutcomeEnumEnumMap[instance.outcome]!,
  'parent': instance.parent,
  'unsaved': instance.unsaved,
};

const _$RepeaterRegionEditResultOutcomeEnumEnumMap = {
  RepeaterRegionEditResultOutcomeEnum.applied: 'applied',
  RepeaterRegionEditResultOutcomeEnum.refused: 'refused',
  RepeaterRegionEditResultOutcomeEnum.unsupported: 'unsupported',
  RepeaterRegionEditResultOutcomeEnum.failed: 'failed',
  RepeaterRegionEditResultOutcomeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
