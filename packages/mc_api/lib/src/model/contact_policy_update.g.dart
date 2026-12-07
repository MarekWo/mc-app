// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_policy_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactPolicyUpdateCWProxy {
  ContactPolicyUpdate autoAdd(ContactPolicyUpdateAutoAdd? autoAdd);

  ContactPolicyUpdate autoIgnoreNewAdverts(bool? autoIgnoreNewAdverts);

  ContactPolicyUpdate manualApproval(bool? manualApproval);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyUpdate call({
    ContactPolicyUpdateAutoAdd? autoAdd,
    bool? autoIgnoreNewAdverts,
    bool? manualApproval,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactPolicyUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactPolicyUpdate.copyWith.fieldName(...)`
class _$ContactPolicyUpdateCWProxyImpl implements _$ContactPolicyUpdateCWProxy {
  const _$ContactPolicyUpdateCWProxyImpl(this._value);

  final ContactPolicyUpdate _value;

  @override
  ContactPolicyUpdate autoAdd(ContactPolicyUpdateAutoAdd? autoAdd) =>
      this(autoAdd: autoAdd);

  @override
  ContactPolicyUpdate autoIgnoreNewAdverts(bool? autoIgnoreNewAdverts) =>
      this(autoIgnoreNewAdverts: autoIgnoreNewAdverts);

  @override
  ContactPolicyUpdate manualApproval(bool? manualApproval) =>
      this(manualApproval: manualApproval);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyUpdate call({
    Object? autoAdd = const $CopyWithPlaceholder(),
    Object? autoIgnoreNewAdverts = const $CopyWithPlaceholder(),
    Object? manualApproval = const $CopyWithPlaceholder(),
  }) {
    return ContactPolicyUpdate(
      autoAdd: autoAdd == const $CopyWithPlaceholder()
          ? _value.autoAdd
          // ignore: cast_nullable_to_non_nullable
          : autoAdd as ContactPolicyUpdateAutoAdd?,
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

extension $ContactPolicyUpdateCopyWith on ContactPolicyUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfContactPolicyUpdate.copyWith(...)` or like so:`instanceOfContactPolicyUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactPolicyUpdateCWProxy get copyWith =>
      _$ContactPolicyUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactPolicyUpdate _$ContactPolicyUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ContactPolicyUpdate',
      json,
      ($checkedConvert) {
        final val = ContactPolicyUpdate(
          autoAdd: $checkedConvert(
            'auto_add',
            (v) => v == null
                ? null
                : ContactPolicyUpdateAutoAdd.fromJson(
                    v as Map<String, dynamic>,
                  ),
          ),
          autoIgnoreNewAdverts: $checkedConvert(
            'auto_ignore_new_adverts',
            (v) => v as bool?,
          ),
          manualApproval: $checkedConvert('manual_approval', (v) => v as bool?),
        );
        return val;
      },
      fieldKeyMap: const {
        'autoAdd': 'auto_add',
        'autoIgnoreNewAdverts': 'auto_ignore_new_adverts',
        'manualApproval': 'manual_approval',
      },
    );

Map<String, dynamic> _$ContactPolicyUpdateToJson(
  ContactPolicyUpdate instance,
) => <String, dynamic>{
  'auto_add': ?instance.autoAdd?.toJson(),
  'auto_ignore_new_adverts': ?instance.autoIgnoreNewAdverts,
  'manual_approval': ?instance.manualApproval,
};
