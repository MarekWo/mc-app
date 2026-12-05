// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomSessionCWProxy {
  RoomSession lastHeard(num? lastHeard);

  RoomSession loggedIn(bool loggedIn);

  RoomSession loggedInAt(num? loggedInAt);

  RoomSession role(RoomSessionRoleEnum? role);

  RoomSession stale(bool stale);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomSession(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomSession call({
    num? lastHeard,
    bool loggedIn,
    num? loggedInAt,
    RoomSessionRoleEnum? role,
    bool stale,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomSession.copyWith.fieldName(...)`
class _$RoomSessionCWProxyImpl implements _$RoomSessionCWProxy {
  const _$RoomSessionCWProxyImpl(this._value);

  final RoomSession _value;

  @override
  RoomSession lastHeard(num? lastHeard) => this(lastHeard: lastHeard);

  @override
  RoomSession loggedIn(bool loggedIn) => this(loggedIn: loggedIn);

  @override
  RoomSession loggedInAt(num? loggedInAt) => this(loggedInAt: loggedInAt);

  @override
  RoomSession role(RoomSessionRoleEnum? role) => this(role: role);

  @override
  RoomSession stale(bool stale) => this(stale: stale);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomSession(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomSession call({
    Object? lastHeard = const $CopyWithPlaceholder(),
    Object? loggedIn = const $CopyWithPlaceholder(),
    Object? loggedInAt = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? stale = const $CopyWithPlaceholder(),
  }) {
    return RoomSession(
      lastHeard: lastHeard == const $CopyWithPlaceholder()
          ? _value.lastHeard
          // ignore: cast_nullable_to_non_nullable
          : lastHeard as num?,
      loggedIn: loggedIn == const $CopyWithPlaceholder()
          ? _value.loggedIn
          // ignore: cast_nullable_to_non_nullable
          : loggedIn as bool,
      loggedInAt: loggedInAt == const $CopyWithPlaceholder()
          ? _value.loggedInAt
          // ignore: cast_nullable_to_non_nullable
          : loggedInAt as num?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as RoomSessionRoleEnum?,
      stale: stale == const $CopyWithPlaceholder()
          ? _value.stale
          // ignore: cast_nullable_to_non_nullable
          : stale as bool,
    );
  }
}

extension $RoomSessionCopyWith on RoomSession {
  /// Returns a callable class that can be used as follows: `instanceOfRoomSession.copyWith(...)` or like so:`instanceOfRoomSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomSessionCWProxy get copyWith => _$RoomSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomSession _$RoomSessionFromJson(Map<String, dynamic> json) => $checkedCreate(
  'RoomSession',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'last_heard',
        'logged_in',
        'logged_in_at',
        'role',
        'stale',
      ],
    );
    final val = RoomSession(
      lastHeard: $checkedConvert('last_heard', (v) => v as num?),
      loggedIn: $checkedConvert('logged_in', (v) => v as bool),
      loggedInAt: $checkedConvert('logged_in_at', (v) => v as num?),
      role: $checkedConvert(
        'role',
        (v) => $enumDecodeNullable(
          _$RoomSessionRoleEnumEnumMap,
          v,
          unknownValue: RoomSessionRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      stale: $checkedConvert('stale', (v) => v as bool),
    );
    return val;
  },
  fieldKeyMap: const {
    'lastHeard': 'last_heard',
    'loggedIn': 'logged_in',
    'loggedInAt': 'logged_in_at',
  },
);

Map<String, dynamic> _$RoomSessionToJson(RoomSession instance) =>
    <String, dynamic>{
      'last_heard': instance.lastHeard,
      'logged_in': instance.loggedIn,
      'logged_in_at': instance.loggedInAt,
      'role': _$RoomSessionRoleEnumEnumMap[instance.role],
      'stale': instance.stale,
    };

const _$RoomSessionRoleEnumEnumMap = {
  RoomSessionRoleEnum.admin: 'admin',
  RoomSessionRoleEnum.readWrite: 'read_write',
  RoomSessionRoleEnum.readOnly: 'read_only',
  RoomSessionRoleEnum.guest: 'guest',
  RoomSessionRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
