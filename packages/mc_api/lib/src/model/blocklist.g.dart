// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocklist.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BlocklistCWProxy {
  Blocklist contacts(List<BlockedContact> contacts);

  Blocklist names(List<BlockedName> names);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Blocklist(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Blocklist(...).copyWith(id: 12, name: "My name")
  /// ````
  Blocklist call({List<BlockedContact> contacts, List<BlockedName> names});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBlocklist.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBlocklist.copyWith.fieldName(...)`
class _$BlocklistCWProxyImpl implements _$BlocklistCWProxy {
  const _$BlocklistCWProxyImpl(this._value);

  final Blocklist _value;

  @override
  Blocklist contacts(List<BlockedContact> contacts) => this(contacts: contacts);

  @override
  Blocklist names(List<BlockedName> names) => this(names: names);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Blocklist(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Blocklist(...).copyWith(id: 12, name: "My name")
  /// ````
  Blocklist call({
    Object? contacts = const $CopyWithPlaceholder(),
    Object? names = const $CopyWithPlaceholder(),
  }) {
    return Blocklist(
      contacts: contacts == const $CopyWithPlaceholder()
          ? _value.contacts
          // ignore: cast_nullable_to_non_nullable
          : contacts as List<BlockedContact>,
      names: names == const $CopyWithPlaceholder()
          ? _value.names
          // ignore: cast_nullable_to_non_nullable
          : names as List<BlockedName>,
    );
  }
}

extension $BlocklistCopyWith on Blocklist {
  /// Returns a callable class that can be used as follows: `instanceOfBlocklist.copyWith(...)` or like so:`instanceOfBlocklist.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BlocklistCWProxy get copyWith => _$BlocklistCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Blocklist _$BlocklistFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Blocklist', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['contacts', 'names']);
      final val = Blocklist(
        contacts: $checkedConvert(
          'contacts',
          (v) => (v as List<dynamic>)
              .map((e) => BlockedContact.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        names: $checkedConvert(
          'names',
          (v) => (v as List<dynamic>)
              .map((e) => BlockedName.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BlocklistToJson(Blocklist instance) => <String, dynamic>{
  'contacts': instance.contacts.map((e) => e.toJson()).toList(),
  'names': instance.names.map((e) => e.toJson()).toList(),
};
