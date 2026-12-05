// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_telemetry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioTelemetryCWProxy {
  RadioTelemetry base_(RadioTelemetryBase_Enum? base_);

  RadioTelemetry environment(RadioTelemetryEnvironmentEnum? environment);

  RadioTelemetry location(RadioTelemetryLocationEnum? location);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioTelemetry(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioTelemetry(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioTelemetry call({
    RadioTelemetryBase_Enum? base_,
    RadioTelemetryEnvironmentEnum? environment,
    RadioTelemetryLocationEnum? location,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioTelemetry.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioTelemetry.copyWith.fieldName(...)`
class _$RadioTelemetryCWProxyImpl implements _$RadioTelemetryCWProxy {
  const _$RadioTelemetryCWProxyImpl(this._value);

  final RadioTelemetry _value;

  @override
  RadioTelemetry base_(RadioTelemetryBase_Enum? base_) => this(base_: base_);

  @override
  RadioTelemetry environment(RadioTelemetryEnvironmentEnum? environment) =>
      this(environment: environment);

  @override
  RadioTelemetry location(RadioTelemetryLocationEnum? location) =>
      this(location: location);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioTelemetry(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioTelemetry(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioTelemetry call({
    Object? base_ = const $CopyWithPlaceholder(),
    Object? environment = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
  }) {
    return RadioTelemetry(
      base_: base_ == const $CopyWithPlaceholder()
          ? _value.base_
          // ignore: cast_nullable_to_non_nullable
          : base_ as RadioTelemetryBase_Enum?,
      environment: environment == const $CopyWithPlaceholder()
          ? _value.environment
          // ignore: cast_nullable_to_non_nullable
          : environment as RadioTelemetryEnvironmentEnum?,
      location: location == const $CopyWithPlaceholder()
          ? _value.location
          // ignore: cast_nullable_to_non_nullable
          : location as RadioTelemetryLocationEnum?,
    );
  }
}

extension $RadioTelemetryCopyWith on RadioTelemetry {
  /// Returns a callable class that can be used as follows: `instanceOfRadioTelemetry.copyWith(...)` or like so:`instanceOfRadioTelemetry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioTelemetryCWProxy get copyWith => _$RadioTelemetryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioTelemetry _$RadioTelemetryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RadioTelemetry', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['base', 'environment', 'location']);
      final val = RadioTelemetry(
        base_: $checkedConvert(
          'base',
          (v) => $enumDecodeNullable(
            _$RadioTelemetryBase_EnumEnumMap,
            v,
            unknownValue: RadioTelemetryBase_Enum.unknownDefaultOpenApi,
          ),
        ),
        environment: $checkedConvert(
          'environment',
          (v) => $enumDecodeNullable(
            _$RadioTelemetryEnvironmentEnumEnumMap,
            v,
            unknownValue: RadioTelemetryEnvironmentEnum.unknownDefaultOpenApi,
          ),
        ),
        location: $checkedConvert(
          'location',
          (v) => $enumDecodeNullable(
            _$RadioTelemetryLocationEnumEnumMap,
            v,
            unknownValue: RadioTelemetryLocationEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'base_': 'base'});

Map<String, dynamic> _$RadioTelemetryToJson(
  RadioTelemetry instance,
) => <String, dynamic>{
  'base': _$RadioTelemetryBase_EnumEnumMap[instance.base_],
  'environment': _$RadioTelemetryEnvironmentEnumEnumMap[instance.environment],
  'location': _$RadioTelemetryLocationEnumEnumMap[instance.location],
};

const _$RadioTelemetryBase_EnumEnumMap = {
  RadioTelemetryBase_Enum.nobody: 'nobody',
  RadioTelemetryBase_Enum.contacts: 'contacts',
  RadioTelemetryBase_Enum.everyone: 'everyone',
  RadioTelemetryBase_Enum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$RadioTelemetryEnvironmentEnumEnumMap = {
  RadioTelemetryEnvironmentEnum.nobody: 'nobody',
  RadioTelemetryEnvironmentEnum.contacts: 'contacts',
  RadioTelemetryEnvironmentEnum.everyone: 'everyone',
  RadioTelemetryEnvironmentEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$RadioTelemetryLocationEnumEnumMap = {
  RadioTelemetryLocationEnum.nobody: 'nobody',
  RadioTelemetryLocationEnum.contacts: 'contacts',
  RadioTelemetryLocationEnum.everyone: 'everyone',
  RadioTelemetryLocationEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
