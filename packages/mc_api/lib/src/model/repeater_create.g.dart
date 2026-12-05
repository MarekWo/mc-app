// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterCreateCWProxy {
  RepeaterCreate password(String? password);

  RepeaterCreate publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterCreate call({String? password, String publicKey});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterCreate.copyWith.fieldName(...)`
class _$RepeaterCreateCWProxyImpl implements _$RepeaterCreateCWProxy {
  const _$RepeaterCreateCWProxyImpl(this._value);

  final RepeaterCreate _value;

  @override
  RepeaterCreate password(String? password) => this(password: password);

  @override
  RepeaterCreate publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterCreate call({
    Object? password = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return RepeaterCreate(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $RepeaterCreateCopyWith on RepeaterCreate {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterCreate.copyWith(...)` or like so:`instanceOfRepeaterCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterCreateCWProxy get copyWith => _$RepeaterCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterCreate _$RepeaterCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['public_key']);
      final val = RepeaterCreate(
        password: $checkedConvert('password', (v) => v as String?),
        publicKey: $checkedConvert('public_key', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$RepeaterCreateToJson(RepeaterCreate instance) =>
    <String, dynamic>{
      'password': ?instance.password,
      'public_key': instance.publicKey,
    };
