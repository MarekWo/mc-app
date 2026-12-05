// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactCreateCWProxy {
  ContactCreate flags(int? flags);

  ContactCreate hashSize(ContactCreateHashSizeEnum? hashSize);

  ContactCreate name(String? name);

  ContactCreate path(String? path);

  ContactCreate publicKey(String? publicKey);

  ContactCreate target(ContactCreateTargetEnum? target);

  ContactCreate type(ContactCreateTypeEnum? type);

  ContactCreate uri(String? uri);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactCreate call({
    int? flags,
    ContactCreateHashSizeEnum? hashSize,
    String? name,
    String? path,
    String? publicKey,
    ContactCreateTargetEnum? target,
    ContactCreateTypeEnum? type,
    String? uri,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactCreate.copyWith.fieldName(...)`
class _$ContactCreateCWProxyImpl implements _$ContactCreateCWProxy {
  const _$ContactCreateCWProxyImpl(this._value);

  final ContactCreate _value;

  @override
  ContactCreate flags(int? flags) => this(flags: flags);

  @override
  ContactCreate hashSize(ContactCreateHashSizeEnum? hashSize) =>
      this(hashSize: hashSize);

  @override
  ContactCreate name(String? name) => this(name: name);

  @override
  ContactCreate path(String? path) => this(path: path);

  @override
  ContactCreate publicKey(String? publicKey) => this(publicKey: publicKey);

  @override
  ContactCreate target(ContactCreateTargetEnum? target) => this(target: target);

  @override
  ContactCreate type(ContactCreateTypeEnum? type) => this(type: type);

  @override
  ContactCreate uri(String? uri) => this(uri: uri);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactCreate call({
    Object? flags = const $CopyWithPlaceholder(),
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? path = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? target = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? uri = const $CopyWithPlaceholder(),
  }) {
    return ContactCreate(
      flags: flags == const $CopyWithPlaceholder()
          ? _value.flags
          // ignore: cast_nullable_to_non_nullable
          : flags as int?,
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as ContactCreateHashSizeEnum?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as String?,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String?,
      target: target == const $CopyWithPlaceholder()
          ? _value.target
          // ignore: cast_nullable_to_non_nullable
          : target as ContactCreateTargetEnum?,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as ContactCreateTypeEnum?,
      uri: uri == const $CopyWithPlaceholder()
          ? _value.uri
          // ignore: cast_nullable_to_non_nullable
          : uri as String?,
    );
  }
}

extension $ContactCreateCopyWith on ContactCreate {
  /// Returns a callable class that can be used as follows: `instanceOfContactCreate.copyWith(...)` or like so:`instanceOfContactCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactCreateCWProxy get copyWith => _$ContactCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactCreate _$ContactCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ContactCreate',
      json,
      ($checkedConvert) {
        final val = ContactCreate(
          flags: $checkedConvert('flags', (v) => (v as num?)?.toInt()),
          hashSize: $checkedConvert(
            'hash_size',
            (v) => $enumDecodeNullable(
              _$ContactCreateHashSizeEnumEnumMap,
              v,
              unknownValue: ContactCreateHashSizeEnum.unknownDefaultOpenApi,
            ),
          ),
          name: $checkedConvert('name', (v) => v as String?),
          path: $checkedConvert('path', (v) => v as String?),
          publicKey: $checkedConvert('public_key', (v) => v as String?),
          target: $checkedConvert(
            'target',
            (v) => $enumDecodeNullable(
              _$ContactCreateTargetEnumEnumMap,
              v,
              unknownValue: ContactCreateTargetEnum.unknownDefaultOpenApi,
            ),
          ),
          type: $checkedConvert(
            'type',
            (v) => $enumDecodeNullable(
              _$ContactCreateTypeEnumEnumMap,
              v,
              unknownValue: ContactCreateTypeEnum.unknownDefaultOpenApi,
            ),
          ),
          uri: $checkedConvert('uri', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {'hashSize': 'hash_size', 'publicKey': 'public_key'},
    );

Map<String, dynamic> _$ContactCreateToJson(ContactCreate instance) =>
    <String, dynamic>{
      'flags': ?instance.flags,
      'hash_size': ?_$ContactCreateHashSizeEnumEnumMap[instance.hashSize],
      'name': ?instance.name,
      'path': ?instance.path,
      'public_key': ?instance.publicKey,
      'target': ?_$ContactCreateTargetEnumEnumMap[instance.target],
      'type': ?_$ContactCreateTypeEnumEnumMap[instance.type],
      'uri': ?instance.uri,
    };

const _$ContactCreateHashSizeEnumEnumMap = {
  ContactCreateHashSizeEnum.number1: 1,
  ContactCreateHashSizeEnum.number2: 2,
  ContactCreateHashSizeEnum.number3: 3,
  ContactCreateHashSizeEnum.unknownDefaultOpenApi: 11184809,
};

const _$ContactCreateTargetEnumEnumMap = {
  ContactCreateTargetEnum.device: 'device',
  ContactCreateTargetEnum.cache: 'cache',
  ContactCreateTargetEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$ContactCreateTypeEnumEnumMap = {
  ContactCreateTypeEnum.number1: 1,
  ContactCreateTypeEnum.number2: 2,
  ContactCreateTypeEnum.number3: 3,
  ContactCreateTypeEnum.number4: 4,
  ContactCreateTypeEnum.unknownDefaultOpenApi: 11184809,
};
