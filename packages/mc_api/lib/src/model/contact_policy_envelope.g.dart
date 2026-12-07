// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_policy_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactPolicyEnvelopeCWProxy {
  ContactPolicyEnvelope policy(ContactPolicy policy);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyEnvelope call({ContactPolicy policy});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactPolicyEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactPolicyEnvelope.copyWith.fieldName(...)`
class _$ContactPolicyEnvelopeCWProxyImpl
    implements _$ContactPolicyEnvelopeCWProxy {
  const _$ContactPolicyEnvelopeCWProxyImpl(this._value);

  final ContactPolicyEnvelope _value;

  @override
  ContactPolicyEnvelope policy(ContactPolicy policy) => this(policy: policy);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyEnvelope call({Object? policy = const $CopyWithPlaceholder()}) {
    return ContactPolicyEnvelope(
      policy: policy == const $CopyWithPlaceholder()
          ? _value.policy
          // ignore: cast_nullable_to_non_nullable
          : policy as ContactPolicy,
    );
  }
}

extension $ContactPolicyEnvelopeCopyWith on ContactPolicyEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfContactPolicyEnvelope.copyWith(...)` or like so:`instanceOfContactPolicyEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactPolicyEnvelopeCWProxy get copyWith =>
      _$ContactPolicyEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactPolicyEnvelope _$ContactPolicyEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ContactPolicyEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['policy']);
  final val = ContactPolicyEnvelope(
    policy: $checkedConvert(
      'policy',
      (v) => ContactPolicy.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ContactPolicyEnvelopeToJson(
  ContactPolicyEnvelope instance,
) => <String, dynamic>{'policy': instance.policy.toJson()};
