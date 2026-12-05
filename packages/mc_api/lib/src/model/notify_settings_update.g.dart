// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notify_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotifySettingsUpdateCWProxy {
  NotifySettingsUpdate enabled(bool? enabled);

  NotifySettingsUpdate sound(bool? sound);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifySettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifySettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifySettingsUpdate call({bool? enabled, bool? sound});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotifySettingsUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotifySettingsUpdate.copyWith.fieldName(...)`
class _$NotifySettingsUpdateCWProxyImpl
    implements _$NotifySettingsUpdateCWProxy {
  const _$NotifySettingsUpdateCWProxyImpl(this._value);

  final NotifySettingsUpdate _value;

  @override
  NotifySettingsUpdate enabled(bool? enabled) => this(enabled: enabled);

  @override
  NotifySettingsUpdate sound(bool? sound) => this(sound: sound);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifySettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifySettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifySettingsUpdate call({
    Object? enabled = const $CopyWithPlaceholder(),
    Object? sound = const $CopyWithPlaceholder(),
  }) {
    return NotifySettingsUpdate(
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool?,
      sound: sound == const $CopyWithPlaceholder()
          ? _value.sound
          // ignore: cast_nullable_to_non_nullable
          : sound as bool?,
    );
  }
}

extension $NotifySettingsUpdateCopyWith on NotifySettingsUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfNotifySettingsUpdate.copyWith(...)` or like so:`instanceOfNotifySettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotifySettingsUpdateCWProxy get copyWith =>
      _$NotifySettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotifySettingsUpdate _$NotifySettingsUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotifySettingsUpdate', json, ($checkedConvert) {
  final val = NotifySettingsUpdate(
    enabled: $checkedConvert('enabled', (v) => v as bool?),
    sound: $checkedConvert('sound', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$NotifySettingsUpdateToJson(
  NotifySettingsUpdate instance,
) => <String, dynamic>{'enabled': ?instance.enabled, 'sound': ?instance.sound};
