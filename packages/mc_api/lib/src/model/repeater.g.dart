// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterCWProxy {
  Repeater addedAt(int? addedAt);

  Repeater conversation(String? conversation);

  Repeater hasPassword(bool hasPassword);

  Repeater lastLoginAt(int? lastLoginAt);

  Repeater lastLoginRole(RepeaterLastLoginRoleEnum? lastLoginRole);

  Repeater name(String name);

  Repeater publicKey(String publicKey);

  Repeater session(RepeaterSession session);

  Repeater type(RepeaterTypeEnum? type);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Repeater(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Repeater(...).copyWith(id: 12, name: "My name")
  /// ````
  Repeater call({
    int? addedAt,
    String? conversation,
    bool hasPassword,
    int? lastLoginAt,
    RepeaterLastLoginRoleEnum? lastLoginRole,
    String name,
    String publicKey,
    RepeaterSession session,
    RepeaterTypeEnum? type,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeater.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeater.copyWith.fieldName(...)`
class _$RepeaterCWProxyImpl implements _$RepeaterCWProxy {
  const _$RepeaterCWProxyImpl(this._value);

  final Repeater _value;

  @override
  Repeater addedAt(int? addedAt) => this(addedAt: addedAt);

  @override
  Repeater conversation(String? conversation) =>
      this(conversation: conversation);

  @override
  Repeater hasPassword(bool hasPassword) => this(hasPassword: hasPassword);

  @override
  Repeater lastLoginAt(int? lastLoginAt) => this(lastLoginAt: lastLoginAt);

  @override
  Repeater lastLoginRole(RepeaterLastLoginRoleEnum? lastLoginRole) =>
      this(lastLoginRole: lastLoginRole);

  @override
  Repeater name(String name) => this(name: name);

  @override
  Repeater publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  Repeater session(RepeaterSession session) => this(session: session);

  @override
  Repeater type(RepeaterTypeEnum? type) => this(type: type);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Repeater(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Repeater(...).copyWith(id: 12, name: "My name")
  /// ````
  Repeater call({
    Object? addedAt = const $CopyWithPlaceholder(),
    Object? conversation = const $CopyWithPlaceholder(),
    Object? hasPassword = const $CopyWithPlaceholder(),
    Object? lastLoginAt = const $CopyWithPlaceholder(),
    Object? lastLoginRole = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? session = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
  }) {
    return Repeater(
      addedAt: addedAt == const $CopyWithPlaceholder()
          ? _value.addedAt
          // ignore: cast_nullable_to_non_nullable
          : addedAt as int?,
      conversation: conversation == const $CopyWithPlaceholder()
          ? _value.conversation
          // ignore: cast_nullable_to_non_nullable
          : conversation as String?,
      hasPassword: hasPassword == const $CopyWithPlaceholder()
          ? _value.hasPassword
          // ignore: cast_nullable_to_non_nullable
          : hasPassword as bool,
      lastLoginAt: lastLoginAt == const $CopyWithPlaceholder()
          ? _value.lastLoginAt
          // ignore: cast_nullable_to_non_nullable
          : lastLoginAt as int?,
      lastLoginRole: lastLoginRole == const $CopyWithPlaceholder()
          ? _value.lastLoginRole
          // ignore: cast_nullable_to_non_nullable
          : lastLoginRole as RepeaterLastLoginRoleEnum?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
      session: session == const $CopyWithPlaceholder()
          ? _value.session
          // ignore: cast_nullable_to_non_nullable
          : session as RepeaterSession,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as RepeaterTypeEnum?,
    );
  }
}

extension $RepeaterCopyWith on Repeater {
  /// Returns a callable class that can be used as follows: `instanceOfRepeater.copyWith(...)` or like so:`instanceOfRepeater.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterCWProxy get copyWith => _$RepeaterCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Repeater _$RepeaterFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Repeater',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'added_at',
        'conversation',
        'has_password',
        'last_login_at',
        'last_login_role',
        'name',
        'public_key',
        'session',
        'type',
      ],
    );
    final val = Repeater(
      addedAt: $checkedConvert('added_at', (v) => (v as num?)?.toInt()),
      conversation: $checkedConvert('conversation', (v) => v as String?),
      hasPassword: $checkedConvert('has_password', (v) => v as bool),
      lastLoginAt: $checkedConvert(
        'last_login_at',
        (v) => (v as num?)?.toInt(),
      ),
      lastLoginRole: $checkedConvert(
        'last_login_role',
        (v) => $enumDecodeNullable(
          _$RepeaterLastLoginRoleEnumEnumMap,
          v,
          unknownValue: RepeaterLastLoginRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      name: $checkedConvert('name', (v) => v as String),
      publicKey: $checkedConvert('public_key', (v) => v as String),
      session: $checkedConvert(
        'session',
        (v) => RepeaterSession.fromJson(v as Map<String, dynamic>),
      ),
      type: $checkedConvert(
        'type',
        (v) => $enumDecodeNullable(
          _$RepeaterTypeEnumEnumMap,
          v,
          unknownValue: RepeaterTypeEnum.unknownDefaultOpenApi,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'addedAt': 'added_at',
    'hasPassword': 'has_password',
    'lastLoginAt': 'last_login_at',
    'lastLoginRole': 'last_login_role',
    'publicKey': 'public_key',
  },
);

Map<String, dynamic> _$RepeaterToJson(Repeater instance) => <String, dynamic>{
  'added_at': instance.addedAt,
  'conversation': instance.conversation,
  'has_password': instance.hasPassword,
  'last_login_at': instance.lastLoginAt,
  'last_login_role': _$RepeaterLastLoginRoleEnumEnumMap[instance.lastLoginRole],
  'name': instance.name,
  'public_key': instance.publicKey,
  'session': instance.session.toJson(),
  'type': _$RepeaterTypeEnumEnumMap[instance.type],
};

const _$RepeaterLastLoginRoleEnumEnumMap = {
  RepeaterLastLoginRoleEnum.admin: 'admin',
  RepeaterLastLoginRoleEnum.guest: 'guest',
  RepeaterLastLoginRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$RepeaterTypeEnumEnumMap = {
  RepeaterTypeEnum.number2: 2,
  RepeaterTypeEnum.number3: 3,
  RepeaterTypeEnum.unknownDefaultOpenApi: 11184809,
};
