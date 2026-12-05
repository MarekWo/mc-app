// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocked_contact.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BlockedContactCWProxy {
  BlockedContact name(String name);

  BlockedContact publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockedContact(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockedContact(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockedContact call({String name, String publicKey});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBlockedContact.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBlockedContact.copyWith.fieldName(...)`
class _$BlockedContactCWProxyImpl implements _$BlockedContactCWProxy {
  const _$BlockedContactCWProxyImpl(this._value);

  final BlockedContact _value;

  @override
  BlockedContact name(String name) => this(name: name);

  @override
  BlockedContact publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockedContact(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockedContact(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockedContact call({
    Object? name = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return BlockedContact(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $BlockedContactCopyWith on BlockedContact {
  /// Returns a callable class that can be used as follows: `instanceOfBlockedContact.copyWith(...)` or like so:`instanceOfBlockedContact.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BlockedContactCWProxy get copyWith => _$BlockedContactCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockedContact _$BlockedContactFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BlockedContact', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'public_key']);
      final val = BlockedContact(
        name: $checkedConvert('name', (v) => v as String),
        publicKey: $checkedConvert('public_key', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$BlockedContactToJson(BlockedContact instance) =>
    <String, dynamic>{'name': instance.name, 'public_key': instance.publicKey};
