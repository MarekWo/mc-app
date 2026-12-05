// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_telemetry_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterTelemetryResultCWProxy {
  RepeaterTelemetryResult lpp(List<Map<String, Object?>> lpp);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterTelemetryResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterTelemetryResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterTelemetryResult call({List<Map<String, Object?>> lpp});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterTelemetryResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterTelemetryResult.copyWith.fieldName(...)`
class _$RepeaterTelemetryResultCWProxyImpl
    implements _$RepeaterTelemetryResultCWProxy {
  const _$RepeaterTelemetryResultCWProxyImpl(this._value);

  final RepeaterTelemetryResult _value;

  @override
  RepeaterTelemetryResult lpp(List<Map<String, Object?>> lpp) => this(lpp: lpp);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterTelemetryResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterTelemetryResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterTelemetryResult call({Object? lpp = const $CopyWithPlaceholder()}) {
    return RepeaterTelemetryResult(
      lpp: lpp == const $CopyWithPlaceholder()
          ? _value.lpp
          // ignore: cast_nullable_to_non_nullable
          : lpp as List<Map<String, Object?>>,
    );
  }
}

extension $RepeaterTelemetryResultCopyWith on RepeaterTelemetryResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterTelemetryResult.copyWith(...)` or like so:`instanceOfRepeaterTelemetryResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterTelemetryResultCWProxy get copyWith =>
      _$RepeaterTelemetryResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterTelemetryResult _$RepeaterTelemetryResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterTelemetryResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['lpp']);
  final val = RepeaterTelemetryResult(
    lpp: $checkedConvert(
      'lpp',
      (v) =>
          (v as List<dynamic>).map((e) => e as Map<String, dynamic>).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$RepeaterTelemetryResultToJson(
  RepeaterTelemetryResult instance,
) => <String, dynamic>{'lpp': instance.lpp};
