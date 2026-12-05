// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_uri.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactUriCWProxy {
  ContactUri card(String? card);

  ContactUri uri(String uri);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactUri(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactUri(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactUri call({String? card, String uri});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactUri.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactUri.copyWith.fieldName(...)`
class _$ContactUriCWProxyImpl implements _$ContactUriCWProxy {
  const _$ContactUriCWProxyImpl(this._value);

  final ContactUri _value;

  @override
  ContactUri card(String? card) => this(card: card);

  @override
  ContactUri uri(String uri) => this(uri: uri);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactUri(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactUri(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactUri call({
    Object? card = const $CopyWithPlaceholder(),
    Object? uri = const $CopyWithPlaceholder(),
  }) {
    return ContactUri(
      card: card == const $CopyWithPlaceholder()
          ? _value.card
          // ignore: cast_nullable_to_non_nullable
          : card as String?,
      uri: uri == const $CopyWithPlaceholder()
          ? _value.uri
          // ignore: cast_nullable_to_non_nullable
          : uri as String,
    );
  }
}

extension $ContactUriCopyWith on ContactUri {
  /// Returns a callable class that can be used as follows: `instanceOfContactUri.copyWith(...)` or like so:`instanceOfContactUri.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactUriCWProxy get copyWith => _$ContactUriCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactUri _$ContactUriFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactUri', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['card', 'uri']);
      final val = ContactUri(
        card: $checkedConvert('card', (v) => v as String?),
        uri: $checkedConvert('uri', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ContactUriToJson(ContactUri instance) =>
    <String, dynamic>{'card': instance.card, 'uri': instance.uri};
