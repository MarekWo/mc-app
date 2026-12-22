// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupSettingsCWProxy {
  CleanupSettings enabled(bool enabled);

  CleanupSettings filters(CleanupFilters filters);

  CleanupSettings hour(int hour);

  CleanupSettings paused(bool paused);

  CleanupSettings scope(CleanupSettingsScopeEnum scope);

  CleanupSettings timezone(String timezone);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupSettings call({
    bool enabled,
    CleanupFilters filters,
    int hour,
    bool paused,
    CleanupSettingsScopeEnum scope,
    String timezone,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupSettings.copyWith.fieldName(...)`
class _$CleanupSettingsCWProxyImpl implements _$CleanupSettingsCWProxy {
  const _$CleanupSettingsCWProxyImpl(this._value);

  final CleanupSettings _value;

  @override
  CleanupSettings enabled(bool enabled) => this(enabled: enabled);

  @override
  CleanupSettings filters(CleanupFilters filters) => this(filters: filters);

  @override
  CleanupSettings hour(int hour) => this(hour: hour);

  @override
  CleanupSettings paused(bool paused) => this(paused: paused);

  @override
  CleanupSettings scope(CleanupSettingsScopeEnum scope) => this(scope: scope);

  @override
  CleanupSettings timezone(String timezone) => this(timezone: timezone);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupSettings call({
    Object? enabled = const $CopyWithPlaceholder(),
    Object? filters = const $CopyWithPlaceholder(),
    Object? hour = const $CopyWithPlaceholder(),
    Object? paused = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
    Object? timezone = const $CopyWithPlaceholder(),
  }) {
    return CleanupSettings(
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      filters: filters == const $CopyWithPlaceholder()
          ? _value.filters
          // ignore: cast_nullable_to_non_nullable
          : filters as CleanupFilters,
      hour: hour == const $CopyWithPlaceholder()
          ? _value.hour
          // ignore: cast_nullable_to_non_nullable
          : hour as int,
      paused: paused == const $CopyWithPlaceholder()
          ? _value.paused
          // ignore: cast_nullable_to_non_nullable
          : paused as bool,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as CleanupSettingsScopeEnum,
      timezone: timezone == const $CopyWithPlaceholder()
          ? _value.timezone
          // ignore: cast_nullable_to_non_nullable
          : timezone as String,
    );
  }
}

extension $CleanupSettingsCopyWith on CleanupSettings {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupSettings.copyWith(...)` or like so:`instanceOfCleanupSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupSettingsCWProxy get copyWith => _$CleanupSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupSettings _$CleanupSettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CleanupSettings', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'enabled',
          'filters',
          'hour',
          'paused',
          'scope',
          'timezone',
        ],
      );
      final val = CleanupSettings(
        enabled: $checkedConvert('enabled', (v) => v as bool),
        filters: $checkedConvert(
          'filters',
          (v) => CleanupFilters.fromJson(v as Map<String, dynamic>),
        ),
        hour: $checkedConvert('hour', (v) => (v as num).toInt()),
        paused: $checkedConvert('paused', (v) => v as bool),
        scope: $checkedConvert(
          'scope',
          (v) => $enumDecode(
            _$CleanupSettingsScopeEnumEnumMap,
            v,
            unknownValue: CleanupSettingsScopeEnum.unknownDefaultOpenApi,
          ),
        ),
        timezone: $checkedConvert('timezone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CleanupSettingsToJson(CleanupSettings instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'filters': instance.filters.toJson(),
      'hour': instance.hour,
      'paused': instance.paused,
      'scope': _$CleanupSettingsScopeEnumEnumMap[instance.scope]!,
      'timezone': instance.timezone,
    };

const _$CleanupSettingsScopeEnumEnumMap = {
  CleanupSettingsScopeEnum.device: 'device',
  CleanupSettingsScopeEnum.cache: 'cache',
  CleanupSettingsScopeEnum.all: 'all',
  CleanupSettingsScopeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
