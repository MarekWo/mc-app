// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSessionCWProxy {
  RepeaterSession fwVerLevel(int? fwVerLevel);

  RepeaterSession isAdmin(bool isAdmin);

  RepeaterSession lastAnswerAt(num? lastAnswerAt);

  RepeaterSession loggedIn(bool loggedIn);

  RepeaterSession loggedInAt(num? loggedInAt);

  RepeaterSession permissions(int? permissions);

  RepeaterSession role(RepeaterSessionRoleEnum? role);

  RepeaterSession stale(bool stale);

  RepeaterSession unanswered(int? unanswered);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSession(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSession call({
    int? fwVerLevel,
    bool isAdmin,
    num? lastAnswerAt,
    bool loggedIn,
    num? loggedInAt,
    int? permissions,
    RepeaterSessionRoleEnum? role,
    bool stale,
    int? unanswered,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSession.copyWith.fieldName(...)`
class _$RepeaterSessionCWProxyImpl implements _$RepeaterSessionCWProxy {
  const _$RepeaterSessionCWProxyImpl(this._value);

  final RepeaterSession _value;

  @override
  RepeaterSession fwVerLevel(int? fwVerLevel) => this(fwVerLevel: fwVerLevel);

  @override
  RepeaterSession isAdmin(bool isAdmin) => this(isAdmin: isAdmin);

  @override
  RepeaterSession lastAnswerAt(num? lastAnswerAt) =>
      this(lastAnswerAt: lastAnswerAt);

  @override
  RepeaterSession loggedIn(bool loggedIn) => this(loggedIn: loggedIn);

  @override
  RepeaterSession loggedInAt(num? loggedInAt) => this(loggedInAt: loggedInAt);

  @override
  RepeaterSession permissions(int? permissions) =>
      this(permissions: permissions);

  @override
  RepeaterSession role(RepeaterSessionRoleEnum? role) => this(role: role);

  @override
  RepeaterSession stale(bool stale) => this(stale: stale);

  @override
  RepeaterSession unanswered(int? unanswered) => this(unanswered: unanswered);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSession(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSession call({
    Object? fwVerLevel = const $CopyWithPlaceholder(),
    Object? isAdmin = const $CopyWithPlaceholder(),
    Object? lastAnswerAt = const $CopyWithPlaceholder(),
    Object? loggedIn = const $CopyWithPlaceholder(),
    Object? loggedInAt = const $CopyWithPlaceholder(),
    Object? permissions = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? stale = const $CopyWithPlaceholder(),
    Object? unanswered = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSession(
      fwVerLevel: fwVerLevel == const $CopyWithPlaceholder()
          ? _value.fwVerLevel
          // ignore: cast_nullable_to_non_nullable
          : fwVerLevel as int?,
      isAdmin: isAdmin == const $CopyWithPlaceholder()
          ? _value.isAdmin
          // ignore: cast_nullable_to_non_nullable
          : isAdmin as bool,
      lastAnswerAt: lastAnswerAt == const $CopyWithPlaceholder()
          ? _value.lastAnswerAt
          // ignore: cast_nullable_to_non_nullable
          : lastAnswerAt as num?,
      loggedIn: loggedIn == const $CopyWithPlaceholder()
          ? _value.loggedIn
          // ignore: cast_nullable_to_non_nullable
          : loggedIn as bool,
      loggedInAt: loggedInAt == const $CopyWithPlaceholder()
          ? _value.loggedInAt
          // ignore: cast_nullable_to_non_nullable
          : loggedInAt as num?,
      permissions: permissions == const $CopyWithPlaceholder()
          ? _value.permissions
          // ignore: cast_nullable_to_non_nullable
          : permissions as int?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as RepeaterSessionRoleEnum?,
      stale: stale == const $CopyWithPlaceholder()
          ? _value.stale
          // ignore: cast_nullable_to_non_nullable
          : stale as bool,
      unanswered: unanswered == const $CopyWithPlaceholder()
          ? _value.unanswered
          // ignore: cast_nullable_to_non_nullable
          : unanswered as int?,
    );
  }
}

extension $RepeaterSessionCopyWith on RepeaterSession {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSession.copyWith(...)` or like so:`instanceOfRepeaterSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSessionCWProxy get copyWith => _$RepeaterSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSession _$RepeaterSessionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterSession',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'is_admin',
        'logged_in',
        'logged_in_at',
        'permissions',
        'stale',
      ],
    );
    final val = RepeaterSession(
      fwVerLevel: $checkedConvert('fw_ver_level', (v) => (v as num?)?.toInt()),
      isAdmin: $checkedConvert('is_admin', (v) => v as bool),
      lastAnswerAt: $checkedConvert('last_answer_at', (v) => v as num?),
      loggedIn: $checkedConvert('logged_in', (v) => v as bool),
      loggedInAt: $checkedConvert('logged_in_at', (v) => v as num?),
      permissions: $checkedConvert('permissions', (v) => (v as num?)?.toInt()),
      role: $checkedConvert(
        'role',
        (v) => $enumDecodeNullable(
          _$RepeaterSessionRoleEnumEnumMap,
          v,
          unknownValue: RepeaterSessionRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      stale: $checkedConvert('stale', (v) => v as bool),
      unanswered: $checkedConvert('unanswered', (v) => (v as num?)?.toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'fwVerLevel': 'fw_ver_level',
    'isAdmin': 'is_admin',
    'lastAnswerAt': 'last_answer_at',
    'loggedIn': 'logged_in',
    'loggedInAt': 'logged_in_at',
  },
);

Map<String, dynamic> _$RepeaterSessionToJson(RepeaterSession instance) =>
    <String, dynamic>{
      'fw_ver_level': ?instance.fwVerLevel,
      'is_admin': instance.isAdmin,
      'last_answer_at': ?instance.lastAnswerAt,
      'logged_in': instance.loggedIn,
      'logged_in_at': instance.loggedInAt,
      'permissions': instance.permissions,
      'role': ?_$RepeaterSessionRoleEnumEnumMap[instance.role],
      'stale': instance.stale,
      'unanswered': ?instance.unanswered,
    };

const _$RepeaterSessionRoleEnumEnumMap = {
  RepeaterSessionRoleEnum.admin: 'admin',
  RepeaterSessionRoleEnum.readWrite: 'read_write',
  RepeaterSessionRoleEnum.readOnly: 'read_only',
  RepeaterSessionRoleEnum.guest: 'guest',
  RepeaterSessionRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
