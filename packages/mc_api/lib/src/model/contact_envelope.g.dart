// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactEnvelopeCWProxy {
  ContactEnvelope contact(Contact contact);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactEnvelope call({Contact contact});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactEnvelope.copyWith.fieldName(...)`
class _$ContactEnvelopeCWProxyImpl implements _$ContactEnvelopeCWProxy {
  const _$ContactEnvelopeCWProxyImpl(this._value);

  final ContactEnvelope _value;

  @override
  ContactEnvelope contact(Contact contact) => this(contact: contact);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactEnvelope call({Object? contact = const $CopyWithPlaceholder()}) {
    return ContactEnvelope(
      contact: contact == const $CopyWithPlaceholder()
          ? _value.contact
          // ignore: cast_nullable_to_non_nullable
          : contact as Contact,
    );
  }
}

extension $ContactEnvelopeCopyWith on ContactEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfContactEnvelope.copyWith(...)` or like so:`instanceOfContactEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactEnvelopeCWProxy get copyWith => _$ContactEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactEnvelope _$ContactEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['contact']);
      final val = ContactEnvelope(
        contact: $checkedConvert(
          'contact',
          (v) => Contact.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ContactEnvelopeToJson(ContactEnvelope instance) =>
    <String, dynamic>{'contact': instance.contact.toJson()};
