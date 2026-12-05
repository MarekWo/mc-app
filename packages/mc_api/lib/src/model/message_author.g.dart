// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_author.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MessageAuthorCWProxy {
  MessageAuthor name(String? name);

  MessageAuthor prefix(String prefix);

  MessageAuthor publicKey(String? publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessageAuthor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessageAuthor(...).copyWith(id: 12, name: "My name")
  /// ````
  MessageAuthor call({String? name, String prefix, String? publicKey});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMessageAuthor.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMessageAuthor.copyWith.fieldName(...)`
class _$MessageAuthorCWProxyImpl implements _$MessageAuthorCWProxy {
  const _$MessageAuthorCWProxyImpl(this._value);

  final MessageAuthor _value;

  @override
  MessageAuthor name(String? name) => this(name: name);

  @override
  MessageAuthor prefix(String prefix) => this(prefix: prefix);

  @override
  MessageAuthor publicKey(String? publicKey) => this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessageAuthor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessageAuthor(...).copyWith(id: 12, name: "My name")
  /// ````
  MessageAuthor call({
    Object? name = const $CopyWithPlaceholder(),
    Object? prefix = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return MessageAuthor(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      prefix: prefix == const $CopyWithPlaceholder()
          ? _value.prefix
          // ignore: cast_nullable_to_non_nullable
          : prefix as String,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String?,
    );
  }
}

extension $MessageAuthorCopyWith on MessageAuthor {
  /// Returns a callable class that can be used as follows: `instanceOfMessageAuthor.copyWith(...)` or like so:`instanceOfMessageAuthor.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MessageAuthorCWProxy get copyWith => _$MessageAuthorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageAuthor _$MessageAuthorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MessageAuthor', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'prefix', 'public_key']);
      final val = MessageAuthor(
        name: $checkedConvert('name', (v) => v as String?),
        prefix: $checkedConvert('prefix', (v) => v as String),
        publicKey: $checkedConvert('public_key', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$MessageAuthorToJson(MessageAuthor instance) =>
    <String, dynamic>{
      'name': instance.name,
      'prefix': instance.prefix,
      'public_key': instance.publicKey,
    };
