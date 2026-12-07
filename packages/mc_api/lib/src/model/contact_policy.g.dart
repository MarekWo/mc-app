// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_policy.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactPolicyCWProxy {
  ContactPolicy autoAdd(ContactAutoAdd? autoAdd);

  ContactPolicy autoIgnoreNewAdverts(bool autoIgnoreNewAdverts);

  ContactPolicy manualApproval(bool manualApproval);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicy(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicy call({
    ContactAutoAdd? autoAdd,
    bool autoIgnoreNewAdverts,
    bool manualApproval,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactPolicy.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactPolicy.copyWith.fieldName(...)`
class _$ContactPolicyCWProxyImpl implements _$ContactPolicyCWProxy {
  const _$ContactPolicyCWProxyImpl(this._value);

  final ContactPolicy _value;

  @override
  ContactPolicy autoAdd(ContactAutoAdd? autoAdd) => this(autoAdd: autoAdd);

  @override
  ContactPolicy autoIgnoreNewAdverts(bool autoIgnoreNewAdverts) =>
      this(autoIgnoreNewAdverts: autoIgnoreNewAdverts);

  @override
  ContactPolicy manualApproval(bool manualApproval) =>
      this(manualApproval: manualApproval);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicy(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicy(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicy call({
    Object? autoAdd = const $CopyWithPlaceholder(),
    Object? autoIgnoreNewAdverts = const $CopyWithPlaceholder(),
    Object? manualApproval = const $CopyWithPlaceholder(),
  }) {
    return ContactPolicy(
      autoAdd: autoAdd == const $CopyWithPlaceholder()
          ? _value.autoAdd
          // ignore: cast_nullable_to_non_nullable
          : autoAdd as ContactAutoAdd?,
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

extension $ContactPolicyCopyWith on ContactPolicy {
  /// Returns a callable class that can be used as follows: `instanceOfContactPolicy.copyWith(...)` or like so:`instanceOfContactPolicy.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactPolicyCWProxy get copyWith => _$ContactPolicyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactPolicy _$ContactPolicyFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ContactPolicy',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'auto_add',
            'auto_ignore_new_adverts',
            'manual_approval',
          ],
        );
        final val = ContactPolicy(
          autoAdd: $checkedConvert(
            'auto_add',
            (v) => v == null
                ? null
                : ContactAutoAdd.fromJson(v as Map<String, dynamic>),
          ),
          autoIgnoreNewAdverts: $checkedConvert(
            'auto_ignore_new_adverts',
            (v) => v as bool,
          ),
          manualApproval: $checkedConvert('manual_approval', (v) => v as bool),
        );
        return val;
      },
      fieldKeyMap: const {
        'autoAdd': 'auto_add',
        'autoIgnoreNewAdverts': 'auto_ignore_new_adverts',
        'manualApproval': 'manual_approval',
      },
    );

Map<String, dynamic> _$ContactPolicyToJson(ContactPolicy instance) =>
    <String, dynamic>{
      'auto_add': instance.autoAdd?.toJson(),
      'auto_ignore_new_adverts': instance.autoIgnoreNewAdverts,
      'manual_approval': instance.manualApproval,
    };
