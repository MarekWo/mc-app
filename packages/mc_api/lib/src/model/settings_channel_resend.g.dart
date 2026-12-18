// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_channel_resend.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsChannelResendCWProxy {
  SettingsChannelResend delay(int delay);

  SettingsChannelResend enabled(bool enabled);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsChannelResend(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsChannelResend(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsChannelResend call({int delay, bool enabled});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsChannelResend.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsChannelResend.copyWith.fieldName(...)`
class _$SettingsChannelResendCWProxyImpl
    implements _$SettingsChannelResendCWProxy {
  const _$SettingsChannelResendCWProxyImpl(this._value);

  final SettingsChannelResend _value;

  @override
  SettingsChannelResend delay(int delay) => this(delay: delay);

  @override
  SettingsChannelResend enabled(bool enabled) => this(enabled: enabled);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsChannelResend(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsChannelResend(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsChannelResend call({
    Object? delay = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
  }) {
    return SettingsChannelResend(
      delay: delay == const $CopyWithPlaceholder()
          ? _value.delay
          // ignore: cast_nullable_to_non_nullable
          : delay as int,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
    );
  }
}

extension $SettingsChannelResendCopyWith on SettingsChannelResend {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsChannelResend.copyWith(...)` or like so:`instanceOfSettingsChannelResend.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsChannelResendCWProxy get copyWith =>
      _$SettingsChannelResendCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsChannelResend _$SettingsChannelResendFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SettingsChannelResend', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['delay', 'enabled']);
  final val = SettingsChannelResend(
    delay: $checkedConvert('delay', (v) => (v as num).toInt()),
    enabled: $checkedConvert('enabled', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SettingsChannelResendToJson(
  SettingsChannelResend instance,
) => <String, dynamic>{'delay': instance.delay, 'enabled': instance.enabled};
