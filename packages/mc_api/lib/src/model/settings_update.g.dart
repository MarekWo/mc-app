// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsUpdateCWProxy {
  SettingsUpdate channelResend(SettingsUpdateChannelResend? channelResend);

  SettingsUpdate contacts(SettingsUpdateContacts? contacts);

  SettingsUpdate dmRetry(SettingsUpdateDmRetry? dmRetry);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdate call({
    SettingsUpdateChannelResend? channelResend,
    SettingsUpdateContacts? contacts,
    SettingsUpdateDmRetry? dmRetry,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsUpdate.copyWith.fieldName(...)`
class _$SettingsUpdateCWProxyImpl implements _$SettingsUpdateCWProxy {
  const _$SettingsUpdateCWProxyImpl(this._value);

  final SettingsUpdate _value;

  @override
  SettingsUpdate channelResend(SettingsUpdateChannelResend? channelResend) =>
      this(channelResend: channelResend);

  @override
  SettingsUpdate contacts(SettingsUpdateContacts? contacts) =>
      this(contacts: contacts);

  @override
  SettingsUpdate dmRetry(SettingsUpdateDmRetry? dmRetry) =>
      this(dmRetry: dmRetry);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdate call({
    Object? channelResend = const $CopyWithPlaceholder(),
    Object? contacts = const $CopyWithPlaceholder(),
    Object? dmRetry = const $CopyWithPlaceholder(),
  }) {
    return SettingsUpdate(
      channelResend: channelResend == const $CopyWithPlaceholder()
          ? _value.channelResend
          // ignore: cast_nullable_to_non_nullable
          : channelResend as SettingsUpdateChannelResend?,
      contacts: contacts == const $CopyWithPlaceholder()
          ? _value.contacts
          // ignore: cast_nullable_to_non_nullable
          : contacts as SettingsUpdateContacts?,
      dmRetry: dmRetry == const $CopyWithPlaceholder()
          ? _value.dmRetry
          // ignore: cast_nullable_to_non_nullable
          : dmRetry as SettingsUpdateDmRetry?,
    );
  }
}

extension $SettingsUpdateCopyWith on SettingsUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsUpdate.copyWith(...)` or like so:`instanceOfSettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsUpdateCWProxy get copyWith => _$SettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsUpdate _$SettingsUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SettingsUpdate',
  json,
  ($checkedConvert) {
    final val = SettingsUpdate(
      channelResend: $checkedConvert(
        'channel_resend',
        (v) => v == null
            ? null
            : SettingsUpdateChannelResend.fromJson(v as Map<String, dynamic>),
      ),
      contacts: $checkedConvert(
        'contacts',
        (v) => v == null
            ? null
            : SettingsUpdateContacts.fromJson(v as Map<String, dynamic>),
      ),
      dmRetry: $checkedConvert(
        'dm_retry',
        (v) => v == null
            ? null
            : SettingsUpdateDmRetry.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
  fieldKeyMap: const {'channelResend': 'channel_resend', 'dmRetry': 'dm_retry'},
);

Map<String, dynamic> _$SettingsUpdateToJson(SettingsUpdate instance) =>
    <String, dynamic>{
      'channel_resend': ?instance.channelResend?.toJson(),
      'contacts': ?instance.contacts?.toJson(),
      'dm_retry': ?instance.dmRetry?.toJson(),
    };
