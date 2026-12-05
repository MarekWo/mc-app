// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_room.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ConversationRoomCWProxy {
  ConversationRoom canPost(bool canPost);

  ConversationRoom loggedIn(bool? loggedIn);

  ConversationRoom role(ConversationRoomRoleEnum? role);

  ConversationRoom viewers(ConversationRoomViewersEnum? viewers);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ConversationRoom(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ConversationRoom(...).copyWith(id: 12, name: "My name")
  /// ````
  ConversationRoom call({
    bool canPost,
    bool? loggedIn,
    ConversationRoomRoleEnum? role,
    ConversationRoomViewersEnum? viewers,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfConversationRoom.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfConversationRoom.copyWith.fieldName(...)`
class _$ConversationRoomCWProxyImpl implements _$ConversationRoomCWProxy {
  const _$ConversationRoomCWProxyImpl(this._value);

  final ConversationRoom _value;

  @override
  ConversationRoom canPost(bool canPost) => this(canPost: canPost);

  @override
  ConversationRoom loggedIn(bool? loggedIn) => this(loggedIn: loggedIn);

  @override
  ConversationRoom role(ConversationRoomRoleEnum? role) => this(role: role);

  @override
  ConversationRoom viewers(ConversationRoomViewersEnum? viewers) =>
      this(viewers: viewers);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ConversationRoom(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ConversationRoom(...).copyWith(id: 12, name: "My name")
  /// ````
  ConversationRoom call({
    Object? canPost = const $CopyWithPlaceholder(),
    Object? loggedIn = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? viewers = const $CopyWithPlaceholder(),
  }) {
    return ConversationRoom(
      canPost: canPost == const $CopyWithPlaceholder()
          ? _value.canPost
          // ignore: cast_nullable_to_non_nullable
          : canPost as bool,
      loggedIn: loggedIn == const $CopyWithPlaceholder()
          ? _value.loggedIn
          // ignore: cast_nullable_to_non_nullable
          : loggedIn as bool?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as ConversationRoomRoleEnum?,
      viewers: viewers == const $CopyWithPlaceholder()
          ? _value.viewers
          // ignore: cast_nullable_to_non_nullable
          : viewers as ConversationRoomViewersEnum?,
    );
  }
}

extension $ConversationRoomCopyWith on ConversationRoom {
  /// Returns a callable class that can be used as follows: `instanceOfConversationRoom.copyWith(...)` or like so:`instanceOfConversationRoom.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ConversationRoomCWProxy get copyWith => _$ConversationRoomCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationRoom _$ConversationRoomFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ConversationRoom',
      json,
      ($checkedConvert) {
        $checkKeys(json, requiredKeys: const ['can_post']);
        final val = ConversationRoom(
          canPost: $checkedConvert('can_post', (v) => v as bool),
          loggedIn: $checkedConvert('logged_in', (v) => v as bool?),
          role: $checkedConvert(
            'role',
            (v) => $enumDecodeNullable(
              _$ConversationRoomRoleEnumEnumMap,
              v,
              unknownValue: ConversationRoomRoleEnum.unknownDefaultOpenApi,
            ),
          ),
          viewers: $checkedConvert(
            'viewers',
            (v) => $enumDecodeNullable(
              _$ConversationRoomViewersEnumEnumMap,
              v,
              unknownValue: ConversationRoomViewersEnum.unknownDefaultOpenApi,
            ),
          ),
        );
        return val;
      },
      fieldKeyMap: const {'canPost': 'can_post', 'loggedIn': 'logged_in'},
    );

Map<String, dynamic> _$ConversationRoomToJson(ConversationRoom instance) =>
    <String, dynamic>{
      'can_post': instance.canPost,
      'logged_in': ?instance.loggedIn,
      'role': ?_$ConversationRoomRoleEnumEnumMap[instance.role],
      'viewers': ?_$ConversationRoomViewersEnumEnumMap[instance.viewers],
    };

const _$ConversationRoomRoleEnumEnumMap = {
  ConversationRoomRoleEnum.admin: 'admin',
  ConversationRoomRoleEnum.readWrite: 'read_write',
  ConversationRoomRoleEnum.readOnly: 'read_only',
  ConversationRoomRoleEnum.guest: 'guest',
  ConversationRoomRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$ConversationRoomViewersEnumEnumMap = {
  ConversationRoomViewersEnum.hidden: 'hidden',
  ConversationRoomViewersEnum.read: 'read',
  ConversationRoomViewersEnum.post: 'post',
  ConversationRoomViewersEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
