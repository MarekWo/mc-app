// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverSettingsCWProxy {
  ObserverSettings advertIntervalHours(int advertIntervalHours);

  ObserverSettings enabled(bool enabled);

  ObserverSettings iata(String iata);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverSettings call({int advertIntervalHours, bool enabled, String iata});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverSettings.copyWith.fieldName(...)`
class _$ObserverSettingsCWProxyImpl implements _$ObserverSettingsCWProxy {
  const _$ObserverSettingsCWProxyImpl(this._value);

  final ObserverSettings _value;

  @override
  ObserverSettings advertIntervalHours(int advertIntervalHours) =>
      this(advertIntervalHours: advertIntervalHours);

  @override
  ObserverSettings enabled(bool enabled) => this(enabled: enabled);

  @override
  ObserverSettings iata(String iata) => this(iata: iata);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverSettings call({
    Object? advertIntervalHours = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
    Object? iata = const $CopyWithPlaceholder(),
  }) {
    return ObserverSettings(
      advertIntervalHours: advertIntervalHours == const $CopyWithPlaceholder()
          ? _value.advertIntervalHours
          // ignore: cast_nullable_to_non_nullable
          : advertIntervalHours as int,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      iata: iata == const $CopyWithPlaceholder()
          ? _value.iata
          // ignore: cast_nullable_to_non_nullable
          : iata as String,
    );
  }
}

extension $ObserverSettingsCopyWith on ObserverSettings {
  /// Returns a callable class that can be used as follows: `instanceOfObserverSettings.copyWith(...)` or like so:`instanceOfObserverSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverSettingsCWProxy get copyWith => _$ObserverSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverSettings _$ObserverSettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ObserverSettings',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['advert_interval_hours', 'enabled', 'iata'],
        );
        final val = ObserverSettings(
          advertIntervalHours: $checkedConvert(
            'advert_interval_hours',
            (v) => (v as num).toInt(),
          ),
          enabled: $checkedConvert('enabled', (v) => v as bool),
          iata: $checkedConvert('iata', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'advertIntervalHours': 'advert_interval_hours'},
    );

Map<String, dynamic> _$ObserverSettingsToJson(ObserverSettings instance) =>
    <String, dynamic>{
      'advert_interval_hours': instance.advertIntervalHours,
      'enabled': instance.enabled,
      'iata': instance.iata,
    };
