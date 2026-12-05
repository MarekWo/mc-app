// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notify_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotifySettingsCWProxy {
  NotifySettings settings(NotifySettingsSettings settings);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifySettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifySettings(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifySettings call({NotifySettingsSettings settings});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotifySettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotifySettings.copyWith.fieldName(...)`
class _$NotifySettingsCWProxyImpl implements _$NotifySettingsCWProxy {
  const _$NotifySettingsCWProxyImpl(this._value);

  final NotifySettings _value;

  @override
  NotifySettings settings(NotifySettingsSettings settings) =>
      this(settings: settings);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifySettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifySettings(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifySettings call({Object? settings = const $CopyWithPlaceholder()}) {
    return NotifySettings(
      settings: settings == const $CopyWithPlaceholder()
          ? _value.settings
          // ignore: cast_nullable_to_non_nullable
          : settings as NotifySettingsSettings,
    );
  }
}

extension $NotifySettingsCopyWith on NotifySettings {
  /// Returns a callable class that can be used as follows: `instanceOfNotifySettings.copyWith(...)` or like so:`instanceOfNotifySettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotifySettingsCWProxy get copyWith => _$NotifySettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotifySettings _$NotifySettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NotifySettings', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['settings']);
      final val = NotifySettings(
        settings: $checkedConvert(
          'settings',
          (v) => NotifySettingsSettings.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$NotifySettingsToJson(NotifySettings instance) =>
    <String, dynamic>{'settings': instance.settings.toJson()};
