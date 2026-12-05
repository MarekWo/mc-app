// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notify_settings_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotifySettingsSettingsCWProxy {
  NotifySettingsSettings enabled(bool enabled);

  NotifySettingsSettings sound(bool sound);

  NotifySettingsSettings stored(bool stored);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifySettingsSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifySettingsSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifySettingsSettings call({bool enabled, bool sound, bool stored});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotifySettingsSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotifySettingsSettings.copyWith.fieldName(...)`
class _$NotifySettingsSettingsCWProxyImpl
    implements _$NotifySettingsSettingsCWProxy {
  const _$NotifySettingsSettingsCWProxyImpl(this._value);

  final NotifySettingsSettings _value;

  @override
  NotifySettingsSettings enabled(bool enabled) => this(enabled: enabled);

  @override
  NotifySettingsSettings sound(bool sound) => this(sound: sound);

  @override
  NotifySettingsSettings stored(bool stored) => this(stored: stored);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifySettingsSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifySettingsSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifySettingsSettings call({
    Object? enabled = const $CopyWithPlaceholder(),
    Object? sound = const $CopyWithPlaceholder(),
    Object? stored = const $CopyWithPlaceholder(),
  }) {
    return NotifySettingsSettings(
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      sound: sound == const $CopyWithPlaceholder()
          ? _value.sound
          // ignore: cast_nullable_to_non_nullable
          : sound as bool,
      stored: stored == const $CopyWithPlaceholder()
          ? _value.stored
          // ignore: cast_nullable_to_non_nullable
          : stored as bool,
    );
  }
}

extension $NotifySettingsSettingsCopyWith on NotifySettingsSettings {
  /// Returns a callable class that can be used as follows: `instanceOfNotifySettingsSettings.copyWith(...)` or like so:`instanceOfNotifySettingsSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotifySettingsSettingsCWProxy get copyWith =>
      _$NotifySettingsSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotifySettingsSettings _$NotifySettingsSettingsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotifySettingsSettings', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['enabled', 'sound', 'stored']);
  final val = NotifySettingsSettings(
    enabled: $checkedConvert('enabled', (v) => v as bool),
    sound: $checkedConvert('sound', (v) => v as bool),
    stored: $checkedConvert('stored', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$NotifySettingsSettingsToJson(
  NotifySettingsSettings instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'sound': instance.sound,
  'stored': instance.stored,
};
