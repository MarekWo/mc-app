// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_deleted.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactDeletedCWProxy {
  ContactDeleted contact(Contact? contact);

  ContactDeleted deleted(String deleted);

  ContactDeleted scope(String scope);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactDeleted call({Contact? contact, String deleted, String scope});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactDeleted.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactDeleted.copyWith.fieldName(...)`
class _$ContactDeletedCWProxyImpl implements _$ContactDeletedCWProxy {
  const _$ContactDeletedCWProxyImpl(this._value);

  final ContactDeleted _value;

  @override
  ContactDeleted contact(Contact? contact) => this(contact: contact);

  @override
  ContactDeleted deleted(String deleted) => this(deleted: deleted);

  @override
  ContactDeleted scope(String scope) => this(scope: scope);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactDeleted call({
    Object? contact = const $CopyWithPlaceholder(),
    Object? deleted = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
  }) {
    return ContactDeleted(
      contact: contact == const $CopyWithPlaceholder()
          ? _value.contact
          // ignore: cast_nullable_to_non_nullable
          : contact as Contact?,
      deleted: deleted == const $CopyWithPlaceholder()
          ? _value.deleted
          // ignore: cast_nullable_to_non_nullable
          : deleted as String,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as String,
    );
  }
}

extension $ContactDeletedCopyWith on ContactDeleted {
  /// Returns a callable class that can be used as follows: `instanceOfContactDeleted.copyWith(...)` or like so:`instanceOfContactDeleted.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactDeletedCWProxy get copyWith => _$ContactDeletedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactDeleted _$ContactDeletedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactDeleted', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['contact', 'deleted', 'scope']);
      final val = ContactDeleted(
        contact: $checkedConvert(
          'contact',
          (v) => v == null ? null : Contact.fromJson(v as Map<String, dynamic>),
        ),
        deleted: $checkedConvert('deleted', (v) => v as String),
        scope: $checkedConvert('scope', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ContactDeletedToJson(ContactDeleted instance) =>
    <String, dynamic>{
      'contact': instance.contact?.toJson(),
      'deleted': instance.deleted,
      'scope': instance.scope,
    };
