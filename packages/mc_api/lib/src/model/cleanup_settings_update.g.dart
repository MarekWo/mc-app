// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupSettingsUpdateCWProxy {
  CleanupSettingsUpdate enabled(bool? enabled);

  CleanupSettingsUpdate filters(CleanupFilters? filters);

  CleanupSettingsUpdate hour(int? hour);

  CleanupSettingsUpdate scope(CleanupSettingsUpdateScopeEnum? scope);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupSettingsUpdate call({
    bool? enabled,
    CleanupFilters? filters,
    int? hour,
    CleanupSettingsUpdateScopeEnum? scope,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupSettingsUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupSettingsUpdate.copyWith.fieldName(...)`
class _$CleanupSettingsUpdateCWProxyImpl
    implements _$CleanupSettingsUpdateCWProxy {
  const _$CleanupSettingsUpdateCWProxyImpl(this._value);

  final CleanupSettingsUpdate _value;

  @override
  CleanupSettingsUpdate enabled(bool? enabled) => this(enabled: enabled);

  @override
  CleanupSettingsUpdate filters(CleanupFilters? filters) =>
      this(filters: filters);

  @override
  CleanupSettingsUpdate hour(int? hour) => this(hour: hour);

  @override
  CleanupSettingsUpdate scope(CleanupSettingsUpdateScopeEnum? scope) =>
      this(scope: scope);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupSettingsUpdate call({
    Object? enabled = const $CopyWithPlaceholder(),
    Object? filters = const $CopyWithPlaceholder(),
    Object? hour = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
  }) {
    return CleanupSettingsUpdate(
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool?,
      filters: filters == const $CopyWithPlaceholder()
          ? _value.filters
          // ignore: cast_nullable_to_non_nullable
          : filters as CleanupFilters?,
      hour: hour == const $CopyWithPlaceholder()
          ? _value.hour
          // ignore: cast_nullable_to_non_nullable
          : hour as int?,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as CleanupSettingsUpdateScopeEnum?,
    );
  }
}

extension $CleanupSettingsUpdateCopyWith on CleanupSettingsUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupSettingsUpdate.copyWith(...)` or like so:`instanceOfCleanupSettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupSettingsUpdateCWProxy get copyWith =>
      _$CleanupSettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupSettingsUpdate _$CleanupSettingsUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CleanupSettingsUpdate', json, ($checkedConvert) {
  final val = CleanupSettingsUpdate(
    enabled: $checkedConvert('enabled', (v) => v as bool?),
    filters: $checkedConvert(
      'filters',
      (v) =>
          v == null ? null : CleanupFilters.fromJson(v as Map<String, dynamic>),
    ),
    hour: $checkedConvert('hour', (v) => (v as num?)?.toInt()),
    scope: $checkedConvert(
      'scope',
      (v) => $enumDecodeNullable(
        _$CleanupSettingsUpdateScopeEnumEnumMap,
        v,
        unknownValue: CleanupSettingsUpdateScopeEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$CleanupSettingsUpdateToJson(
  CleanupSettingsUpdate instance,
) => <String, dynamic>{
  'enabled': ?instance.enabled,
  'filters': ?instance.filters?.toJson(),
  'hour': ?instance.hour,
  'scope': ?_$CleanupSettingsUpdateScopeEnumEnumMap[instance.scope],
};

const _$CleanupSettingsUpdateScopeEnumEnumMap = {
  CleanupSettingsUpdateScopeEnum.device: 'device',
  CleanupSettingsUpdateScopeEnum.cache: 'cache',
  CleanupSettingsUpdateScopeEnum.all: 'all',
  CleanupSettingsUpdateScopeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
