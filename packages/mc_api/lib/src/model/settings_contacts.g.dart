// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_contacts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsContactsCWProxy {
  SettingsContacts autoIgnoreNewAdverts(bool autoIgnoreNewAdverts);

  SettingsContacts manualApproval(bool manualApproval);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsContacts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsContacts(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsContacts call({bool autoIgnoreNewAdverts, bool manualApproval});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsContacts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsContacts.copyWith.fieldName(...)`
class _$SettingsContactsCWProxyImpl implements _$SettingsContactsCWProxy {
  const _$SettingsContactsCWProxyImpl(this._value);

  final SettingsContacts _value;

  @override
  SettingsContacts autoIgnoreNewAdverts(bool autoIgnoreNewAdverts) =>
      this(autoIgnoreNewAdverts: autoIgnoreNewAdverts);

  @override
  SettingsContacts manualApproval(bool manualApproval) =>
      this(manualApproval: manualApproval);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsContacts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsContacts(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsContacts call({
    Object? autoIgnoreNewAdverts = const $CopyWithPlaceholder(),
    Object? manualApproval = const $CopyWithPlaceholder(),
  }) {
    return SettingsContacts(
      autoIgnoreNewAdverts: autoIgnoreNewAdverts == const $CopyWithPlaceholder()
          ? _value.autoIgnoreNewAdverts
          // ignore: cast_nullable_to_non_nullable
          : autoIgnoreNewAdverts as bool,
      manualApproval: manualApproval == const $CopyWithPlaceholder()
          ? _value.manualApproval
          // ignore: cast_nullable_to_non_nullable
          : manualApproval as bool,
    );
  }
}

extension $SettingsContactsCopyWith on SettingsContacts {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsContacts.copyWith(...)` or like so:`instanceOfSettingsContacts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsContactsCWProxy get copyWith => _$SettingsContactsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsContacts _$SettingsContactsFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'SettingsContacts',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const ['auto_ignore_new_adverts', 'manual_approval'],
        );
        final val = SettingsContacts(
          autoIgnoreNewAdverts: $checkedConvert(
            'auto_ignore_new_adverts',
            (v) => v as bool,
          ),
          manualApproval: $checkedConvert('manual_approval', (v) => v as bool),
        );
        return val;
      },
      fieldKeyMap: const {
        'autoIgnoreNewAdverts': 'auto_ignore_new_adverts',
        'manualApproval': 'manual_approval',
      },
    );

Map<String, dynamic> _$SettingsContactsToJson(SettingsContacts instance) =>
    <String, dynamic>{
      'auto_ignore_new_adverts': instance.autoIgnoreNewAdverts,
      'manual_approval': instance.manualApproval,
    };
