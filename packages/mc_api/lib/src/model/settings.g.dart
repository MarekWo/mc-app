// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsCWProxy {
  Settings channelResend(SettingsChannelResend? channelResend);

  Settings contacts(SettingsContacts contacts);

  Settings dmRetry(SettingsDmRetry dmRetry);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Settings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Settings(...).copyWith(id: 12, name: "My name")
  /// ````
  Settings call({
    SettingsChannelResend? channelResend,
    SettingsContacts contacts,
    SettingsDmRetry dmRetry,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettings.copyWith.fieldName(...)`
class _$SettingsCWProxyImpl implements _$SettingsCWProxy {
  const _$SettingsCWProxyImpl(this._value);

  final Settings _value;

  @override
  Settings channelResend(SettingsChannelResend? channelResend) =>
      this(channelResend: channelResend);

  @override
  Settings contacts(SettingsContacts contacts) => this(contacts: contacts);

  @override
  Settings dmRetry(SettingsDmRetry dmRetry) => this(dmRetry: dmRetry);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Settings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Settings(...).copyWith(id: 12, name: "My name")
  /// ````
  Settings call({
    Object? channelResend = const $CopyWithPlaceholder(),
    Object? contacts = const $CopyWithPlaceholder(),
    Object? dmRetry = const $CopyWithPlaceholder(),
  }) {
    return Settings(
      channelResend: channelResend == const $CopyWithPlaceholder()
          ? _value.channelResend
          // ignore: cast_nullable_to_non_nullable
          : channelResend as SettingsChannelResend?,
      contacts: contacts == const $CopyWithPlaceholder()
          ? _value.contacts
          // ignore: cast_nullable_to_non_nullable
          : contacts as SettingsContacts,
      dmRetry: dmRetry == const $CopyWithPlaceholder()
          ? _value.dmRetry
          // ignore: cast_nullable_to_non_nullable
          : dmRetry as SettingsDmRetry,
    );
  }
}

extension $SettingsCopyWith on Settings {
  /// Returns a callable class that can be used as follows: `instanceOfSettings.copyWith(...)` or like so:`instanceOfSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsCWProxy get copyWith => _$SettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Settings _$SettingsFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Settings',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['contacts', 'dm_retry']);
    final val = Settings(
      channelResend: $checkedConvert(
        'channel_resend',
        (v) => v == null
            ? null
            : SettingsChannelResend.fromJson(v as Map<String, dynamic>),
      ),
      contacts: $checkedConvert(
        'contacts',
        (v) => SettingsContacts.fromJson(v as Map<String, dynamic>),
      ),
      dmRetry: $checkedConvert(
        'dm_retry',
        (v) => SettingsDmRetry.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
  fieldKeyMap: const {'channelResend': 'channel_resend', 'dmRetry': 'dm_retry'},
);

Map<String, dynamic> _$SettingsToJson(Settings instance) => <String, dynamic>{
  'channel_resend': ?instance.channelResend?.toJson(),
  'contacts': instance.contacts.toJson(),
  'dm_retry': instance.dmRetry.toJson(),
};
