// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_update_channel_resend.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsUpdateChannelResendCWProxy {
  SettingsUpdateChannelResend delay(int? delay);

  SettingsUpdateChannelResend enabled(bool? enabled);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdateChannelResend(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdateChannelResend(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdateChannelResend call({int? delay, bool? enabled});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsUpdateChannelResend.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsUpdateChannelResend.copyWith.fieldName(...)`
class _$SettingsUpdateChannelResendCWProxyImpl
    implements _$SettingsUpdateChannelResendCWProxy {
  const _$SettingsUpdateChannelResendCWProxyImpl(this._value);

  final SettingsUpdateChannelResend _value;

  @override
  SettingsUpdateChannelResend delay(int? delay) => this(delay: delay);

  @override
  SettingsUpdateChannelResend enabled(bool? enabled) => this(enabled: enabled);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdateChannelResend(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdateChannelResend(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdateChannelResend call({
    Object? delay = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
  }) {
    return SettingsUpdateChannelResend(
      delay: delay == const $CopyWithPlaceholder()
          ? _value.delay
          // ignore: cast_nullable_to_non_nullable
          : delay as int?,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool?,
    );
  }
}

extension $SettingsUpdateChannelResendCopyWith on SettingsUpdateChannelResend {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsUpdateChannelResend.copyWith(...)` or like so:`instanceOfSettingsUpdateChannelResend.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsUpdateChannelResendCWProxy get copyWith =>
      _$SettingsUpdateChannelResendCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsUpdateChannelResend _$SettingsUpdateChannelResendFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SettingsUpdateChannelResend', json, ($checkedConvert) {
  final val = SettingsUpdateChannelResend(
    delay: $checkedConvert('delay', (v) => (v as num?)?.toInt()),
    enabled: $checkedConvert('enabled', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$SettingsUpdateChannelResendToJson(
  SettingsUpdateChannelResend instance,
) => <String, dynamic>{'delay': ?instance.delay, 'enabled': ?instance.enabled};
