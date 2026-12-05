// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomCWProxy {
  Room autoLogin(bool? autoLogin);

  Room canPost(bool canPost);

  Room conversation(String conversation);

  Room hasPassword(bool? hasPassword);

  Room lastLoginAt(int? lastLoginAt);

  Room lastLoginRole(RoomLastLoginRoleEnum? lastLoginRole);

  Room muted(bool? muted);

  Room name(String name);

  Room publicKey(String publicKey);

  Room session(RoomSession? session);

  Room viewers(RoomViewersEnum viewers);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Room(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Room(...).copyWith(id: 12, name: "My name")
  /// ````
  Room call({
    bool? autoLogin,
    bool canPost,
    String conversation,
    bool? hasPassword,
    int? lastLoginAt,
    RoomLastLoginRoleEnum? lastLoginRole,
    bool? muted,
    String name,
    String publicKey,
    RoomSession? session,
    RoomViewersEnum viewers,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoom.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoom.copyWith.fieldName(...)`
class _$RoomCWProxyImpl implements _$RoomCWProxy {
  const _$RoomCWProxyImpl(this._value);

  final Room _value;

  @override
  Room autoLogin(bool? autoLogin) => this(autoLogin: autoLogin);

  @override
  Room canPost(bool canPost) => this(canPost: canPost);

  @override
  Room conversation(String conversation) => this(conversation: conversation);

  @override
  Room hasPassword(bool? hasPassword) => this(hasPassword: hasPassword);

  @override
  Room lastLoginAt(int? lastLoginAt) => this(lastLoginAt: lastLoginAt);

  @override
  Room lastLoginRole(RoomLastLoginRoleEnum? lastLoginRole) =>
      this(lastLoginRole: lastLoginRole);

  @override
  Room muted(bool? muted) => this(muted: muted);

  @override
  Room name(String name) => this(name: name);

  @override
  Room publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  Room session(RoomSession? session) => this(session: session);

  @override
  Room viewers(RoomViewersEnum viewers) => this(viewers: viewers);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Room(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Room(...).copyWith(id: 12, name: "My name")
  /// ````
  Room call({
    Object? autoLogin = const $CopyWithPlaceholder(),
    Object? canPost = const $CopyWithPlaceholder(),
    Object? conversation = const $CopyWithPlaceholder(),
    Object? hasPassword = const $CopyWithPlaceholder(),
    Object? lastLoginAt = const $CopyWithPlaceholder(),
    Object? lastLoginRole = const $CopyWithPlaceholder(),
    Object? muted = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? session = const $CopyWithPlaceholder(),
    Object? viewers = const $CopyWithPlaceholder(),
  }) {
    return Room(
      autoLogin: autoLogin == const $CopyWithPlaceholder()
          ? _value.autoLogin
          // ignore: cast_nullable_to_non_nullable
          : autoLogin as bool?,
      canPost: canPost == const $CopyWithPlaceholder()
          ? _value.canPost
          // ignore: cast_nullable_to_non_nullable
          : canPost as bool,
      conversation: conversation == const $CopyWithPlaceholder()
          ? _value.conversation
          // ignore: cast_nullable_to_non_nullable
          : conversation as String,
      hasPassword: hasPassword == const $CopyWithPlaceholder()
          ? _value.hasPassword
          // ignore: cast_nullable_to_non_nullable
          : hasPassword as bool?,
      lastLoginAt: lastLoginAt == const $CopyWithPlaceholder()
          ? _value.lastLoginAt
          // ignore: cast_nullable_to_non_nullable
          : lastLoginAt as int?,
      lastLoginRole: lastLoginRole == const $CopyWithPlaceholder()
          ? _value.lastLoginRole
          // ignore: cast_nullable_to_non_nullable
          : lastLoginRole as RoomLastLoginRoleEnum?,
      muted: muted == const $CopyWithPlaceholder()
          ? _value.muted
          // ignore: cast_nullable_to_non_nullable
          : muted as bool?,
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
          : session as RoomSession?,
      viewers: viewers == const $CopyWithPlaceholder()
          ? _value.viewers
          // ignore: cast_nullable_to_non_nullable
          : viewers as RoomViewersEnum,
    );
  }
}

extension $RoomCopyWith on Room {
  /// Returns a callable class that can be used as follows: `instanceOfRoom.copyWith(...)` or like so:`instanceOfRoom.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomCWProxy get copyWith => _$RoomCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Room _$RoomFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Room',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'can_post',
        'conversation',
        'name',
        'public_key',
        'viewers',
      ],
    );
    final val = Room(
      autoLogin: $checkedConvert('auto_login', (v) => v as bool?),
      canPost: $checkedConvert('can_post', (v) => v as bool),
      conversation: $checkedConvert('conversation', (v) => v as String),
      hasPassword: $checkedConvert('has_password', (v) => v as bool?),
      lastLoginAt: $checkedConvert(
        'last_login_at',
        (v) => (v as num?)?.toInt(),
      ),
      lastLoginRole: $checkedConvert(
        'last_login_role',
        (v) => $enumDecodeNullable(
          _$RoomLastLoginRoleEnumEnumMap,
          v,
          unknownValue: RoomLastLoginRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      muted: $checkedConvert('muted', (v) => v as bool?),
      name: $checkedConvert('name', (v) => v as String),
      publicKey: $checkedConvert('public_key', (v) => v as String),
      session: $checkedConvert(
        'session',
        (v) =>
            v == null ? null : RoomSession.fromJson(v as Map<String, dynamic>),
      ),
      viewers: $checkedConvert(
        'viewers',
        (v) => $enumDecode(
          _$RoomViewersEnumEnumMap,
          v,
          unknownValue: RoomViewersEnum.unknownDefaultOpenApi,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'autoLogin': 'auto_login',
    'canPost': 'can_post',
    'hasPassword': 'has_password',
    'lastLoginAt': 'last_login_at',
    'lastLoginRole': 'last_login_role',
    'publicKey': 'public_key',
  },
);

Map<String, dynamic> _$RoomToJson(Room instance) => <String, dynamic>{
  'auto_login': ?instance.autoLogin,
  'can_post': instance.canPost,
  'conversation': instance.conversation,
  'has_password': ?instance.hasPassword,
  'last_login_at': ?instance.lastLoginAt,
  'last_login_role': ?_$RoomLastLoginRoleEnumEnumMap[instance.lastLoginRole],
  'muted': ?instance.muted,
  'name': instance.name,
  'public_key': instance.publicKey,
  'session': ?instance.session?.toJson(),
  'viewers': _$RoomViewersEnumEnumMap[instance.viewers]!,
};

const _$RoomLastLoginRoleEnumEnumMap = {
  RoomLastLoginRoleEnum.admin: 'admin',
  RoomLastLoginRoleEnum.readWrite: 'read_write',
  RoomLastLoginRoleEnum.readOnly: 'read_only',
  RoomLastLoginRoleEnum.guest: 'guest',
  RoomLastLoginRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$RoomViewersEnumEnumMap = {
  RoomViewersEnum.hidden: 'hidden',
  RoomViewersEnum.read: 'read',
  RoomViewersEnum.post: 'post',
  RoomViewersEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
