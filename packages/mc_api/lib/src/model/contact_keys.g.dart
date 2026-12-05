// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_keys.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactKeysCWProxy {
  ContactKeys publicKeys(List<String> publicKeys);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactKeys(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactKeys(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactKeys call({List<String> publicKeys});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactKeys.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactKeys.copyWith.fieldName(...)`
class _$ContactKeysCWProxyImpl implements _$ContactKeysCWProxy {
  const _$ContactKeysCWProxyImpl(this._value);

  final ContactKeys _value;

  @override
  ContactKeys publicKeys(List<String> publicKeys) =>
      this(publicKeys: publicKeys);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactKeys(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactKeys(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactKeys call({Object? publicKeys = const $CopyWithPlaceholder()}) {
    return ContactKeys(
      publicKeys: publicKeys == const $CopyWithPlaceholder()
          ? _value.publicKeys
          // ignore: cast_nullable_to_non_nullable
          : publicKeys as List<String>,
    );
  }
}

extension $ContactKeysCopyWith on ContactKeys {
  /// Returns a callable class that can be used as follows: `instanceOfContactKeys.copyWith(...)` or like so:`instanceOfContactKeys.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactKeysCWProxy get copyWith => _$ContactKeysCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactKeys _$ContactKeysFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactKeys', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['public_keys']);
      final val = ContactKeys(
        publicKeys: $checkedConvert(
          'public_keys',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'publicKeys': 'public_keys'});

Map<String, dynamic> _$ContactKeysToJson(ContactKeys instance) =>
    <String, dynamic>{'public_keys': instance.publicKeys};
