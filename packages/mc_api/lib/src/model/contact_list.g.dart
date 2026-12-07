// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactListCWProxy {
  ContactList asOf(int? asOf);

  ContactList contacts(List<Contact> contacts);

  ContactList hasMore(bool hasMore);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactList(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactList call({int? asOf, List<Contact> contacts, bool hasMore});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactList.copyWith.fieldName(...)`
class _$ContactListCWProxyImpl implements _$ContactListCWProxy {
  const _$ContactListCWProxyImpl(this._value);

  final ContactList _value;

  @override
  ContactList asOf(int? asOf) => this(asOf: asOf);

  @override
  ContactList contacts(List<Contact> contacts) => this(contacts: contacts);

  @override
  ContactList hasMore(bool hasMore) => this(hasMore: hasMore);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactList(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactList call({
    Object? asOf = const $CopyWithPlaceholder(),
    Object? contacts = const $CopyWithPlaceholder(),
    Object? hasMore = const $CopyWithPlaceholder(),
  }) {
    return ContactList(
      asOf: asOf == const $CopyWithPlaceholder()
          ? _value.asOf
          // ignore: cast_nullable_to_non_nullable
          : asOf as int?,
      contacts: contacts == const $CopyWithPlaceholder()
          ? _value.contacts
          // ignore: cast_nullable_to_non_nullable
          : contacts as List<Contact>,
      hasMore: hasMore == const $CopyWithPlaceholder()
          ? _value.hasMore
          // ignore: cast_nullable_to_non_nullable
          : hasMore as bool,
    );
  }
}

extension $ContactListCopyWith on ContactList {
  /// Returns a callable class that can be used as follows: `instanceOfContactList.copyWith(...)` or like so:`instanceOfContactList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactListCWProxy get copyWith => _$ContactListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactList _$ContactListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['contacts', 'has_more']);
      final val = ContactList(
        asOf: $checkedConvert('as_of', (v) => (v as num?)?.toInt()),
        contacts: $checkedConvert(
          'contacts',
          (v) => (v as List<dynamic>)
              .map((e) => Contact.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        hasMore: $checkedConvert('has_more', (v) => v as bool),
      );
      return val;
    }, fieldKeyMap: const {'asOf': 'as_of', 'hasMore': 'has_more'});

Map<String, dynamic> _$ContactListToJson(ContactList instance) =>
    <String, dynamic>{
      'as_of': ?instance.asOf,
      'contacts': instance.contacts.map((e) => e.toJson()).toList(),
      'has_more': instance.hasMore,
    };
