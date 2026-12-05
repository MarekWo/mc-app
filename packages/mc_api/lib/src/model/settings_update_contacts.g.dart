// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_update_contacts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsUpdateContactsCWProxy {
  SettingsUpdateContacts autoIgnoreNewAdverts(bool? autoIgnoreNewAdverts);

  SettingsUpdateContacts manualApproval(bool? manualApproval);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdateContacts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdateContacts(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdateContacts call({
    bool? autoIgnoreNewAdverts,
    bool? manualApproval,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsUpdateContacts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsUpdateContacts.copyWith.fieldName(...)`
class _$SettingsUpdateContactsCWProxyImpl
    implements _$SettingsUpdateContactsCWProxy {
  const _$SettingsUpdateContactsCWProxyImpl(this._value);

  final SettingsUpdateContacts _value;

  @override
  SettingsUpdateContacts autoIgnoreNewAdverts(bool? autoIgnoreNewAdverts) =>
      this(autoIgnoreNewAdverts: autoIgnoreNewAdverts);

  @override
  SettingsUpdateContacts manualApproval(bool? manualApproval) =>
      this(manualApproval: manualApproval);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsUpdateContacts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsUpdateContacts(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsUpdateContacts call({
    Object? autoIgnoreNewAdverts = const $CopyWithPlaceholder(),
    Object? manualApproval = const $CopyWithPlaceholder(),
  }) {
    return SettingsUpdateContacts(
      autoIgnoreNewAdverts: autoIgnoreNewAdverts == const $CopyWithPlaceholder()
          ? _value.autoIgnoreNewAdverts
          // ignore: cast_nullable_to_non_nullable
          : autoIgnoreNewAdverts as bool?,
      manualApproval: manualApproval == const $CopyWithPlaceholder()
          ? _value.manualApproval
          // ignore: cast_nullable_to_non_nullable
          : manualApproval as bool?,
    );
  }
}

extension $SettingsUpdateContactsCopyWith on SettingsUpdateContacts {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsUpdateContacts.copyWith(...)` or like so:`instanceOfSettingsUpdateContacts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsUpdateContactsCWProxy get copyWith =>
      _$SettingsUpdateContactsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsUpdateContacts _$SettingsUpdateContactsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SettingsUpdateContacts',
  json,
  ($checkedConvert) {
    final val = SettingsUpdateContacts(
      autoIgnoreNewAdverts: $checkedConvert(
        'auto_ignore_new_adverts',
        (v) => v as bool?,
      ),
      manualApproval: $checkedConvert('manual_approval', (v) => v as bool?),
    );
    return val;
  },
  fieldKeyMap: const {
    'autoIgnoreNewAdverts': 'auto_ignore_new_adverts',
    'manualApproval': 'manual_approval',
  },
);

Map<String, dynamic> _$SettingsUpdateContactsToJson(
  SettingsUpdateContacts instance,
) => <String, dynamic>{
  'auto_ignore_new_adverts': ?instance.autoIgnoreNewAdverts,
  'manual_approval': ?instance.manualApproval,
};
