// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_login_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterLoginResultCWProxy {
  RepeaterLoginResult fwVerLevel(int? fwVerLevel);

  RepeaterLoginResult isAdmin(bool isAdmin);

  RepeaterLoginResult loggedInAt(num? loggedInAt);

  RepeaterLoginResult nodeTime(num? nodeTime);

  RepeaterLoginResult passwordSaved(bool passwordSaved);

  RepeaterLoginResult permissions(int? permissions);

  RepeaterLoginResult role(RepeaterLoginResultRoleEnum role);

  RepeaterLoginResult warning(String? warning);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterLoginResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterLoginResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterLoginResult call({
    int? fwVerLevel,
    bool isAdmin,
    num? loggedInAt,
    num? nodeTime,
    bool passwordSaved,
    int? permissions,
    RepeaterLoginResultRoleEnum role,
    String? warning,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterLoginResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterLoginResult.copyWith.fieldName(...)`
class _$RepeaterLoginResultCWProxyImpl implements _$RepeaterLoginResultCWProxy {
  const _$RepeaterLoginResultCWProxyImpl(this._value);

  final RepeaterLoginResult _value;

  @override
  RepeaterLoginResult fwVerLevel(int? fwVerLevel) =>
      this(fwVerLevel: fwVerLevel);

  @override
  RepeaterLoginResult isAdmin(bool isAdmin) => this(isAdmin: isAdmin);

  @override
  RepeaterLoginResult loggedInAt(num? loggedInAt) =>
      this(loggedInAt: loggedInAt);

  @override
  RepeaterLoginResult nodeTime(num? nodeTime) => this(nodeTime: nodeTime);

  @override
  RepeaterLoginResult passwordSaved(bool passwordSaved) =>
      this(passwordSaved: passwordSaved);

  @override
  RepeaterLoginResult permissions(int? permissions) =>
      this(permissions: permissions);

  @override
  RepeaterLoginResult role(RepeaterLoginResultRoleEnum role) =>
      this(role: role);

  @override
  RepeaterLoginResult warning(String? warning) => this(warning: warning);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterLoginResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterLoginResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterLoginResult call({
    Object? fwVerLevel = const $CopyWithPlaceholder(),
    Object? isAdmin = const $CopyWithPlaceholder(),
    Object? loggedInAt = const $CopyWithPlaceholder(),
    Object? nodeTime = const $CopyWithPlaceholder(),
    Object? passwordSaved = const $CopyWithPlaceholder(),
    Object? permissions = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? warning = const $CopyWithPlaceholder(),
  }) {
    return RepeaterLoginResult(
      fwVerLevel: fwVerLevel == const $CopyWithPlaceholder()
          ? _value.fwVerLevel
          // ignore: cast_nullable_to_non_nullable
          : fwVerLevel as int?,
      isAdmin: isAdmin == const $CopyWithPlaceholder()
          ? _value.isAdmin
          // ignore: cast_nullable_to_non_nullable
          : isAdmin as bool,
      loggedInAt: loggedInAt == const $CopyWithPlaceholder()
          ? _value.loggedInAt
          // ignore: cast_nullable_to_non_nullable
          : loggedInAt as num?,
      nodeTime: nodeTime == const $CopyWithPlaceholder()
          ? _value.nodeTime
          // ignore: cast_nullable_to_non_nullable
          : nodeTime as num?,
      passwordSaved: passwordSaved == const $CopyWithPlaceholder()
          ? _value.passwordSaved
          // ignore: cast_nullable_to_non_nullable
          : passwordSaved as bool,
      permissions: permissions == const $CopyWithPlaceholder()
          ? _value.permissions
          // ignore: cast_nullable_to_non_nullable
          : permissions as int?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as RepeaterLoginResultRoleEnum,
      warning: warning == const $CopyWithPlaceholder()
          ? _value.warning
          // ignore: cast_nullable_to_non_nullable
          : warning as String?,
    );
  }
}

extension $RepeaterLoginResultCopyWith on RepeaterLoginResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterLoginResult.copyWith(...)` or like so:`instanceOfRepeaterLoginResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterLoginResultCWProxy get copyWith =>
      _$RepeaterLoginResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterLoginResult _$RepeaterLoginResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterLoginResult',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'is_admin',
        'logged_in_at',
        'node_time',
        'password_saved',
        'permissions',
        'role',
        'warning',
      ],
    );
    final val = RepeaterLoginResult(
      fwVerLevel: $checkedConvert('fw_ver_level', (v) => (v as num?)?.toInt()),
      isAdmin: $checkedConvert('is_admin', (v) => v as bool),
      loggedInAt: $checkedConvert('logged_in_at', (v) => v as num?),
      nodeTime: $checkedConvert('node_time', (v) => v as num?),
      passwordSaved: $checkedConvert('password_saved', (v) => v as bool),
      permissions: $checkedConvert('permissions', (v) => (v as num?)?.toInt()),
      role: $checkedConvert(
        'role',
        (v) => $enumDecode(
          _$RepeaterLoginResultRoleEnumEnumMap,
          v,
          unknownValue: RepeaterLoginResultRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      warning: $checkedConvert('warning', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'fwVerLevel': 'fw_ver_level',
    'isAdmin': 'is_admin',
    'loggedInAt': 'logged_in_at',
    'nodeTime': 'node_time',
    'passwordSaved': 'password_saved',
  },
);

Map<String, dynamic> _$RepeaterLoginResultToJson(
  RepeaterLoginResult instance,
) => <String, dynamic>{
  'fw_ver_level': ?instance.fwVerLevel,
  'is_admin': instance.isAdmin,
  'logged_in_at': instance.loggedInAt,
  'node_time': instance.nodeTime,
  'password_saved': instance.passwordSaved,
  'permissions': instance.permissions,
  'role': _$RepeaterLoginResultRoleEnumEnumMap[instance.role]!,
  'warning': instance.warning,
};

const _$RepeaterLoginResultRoleEnumEnumMap = {
  RepeaterLoginResultRoleEnum.admin: 'admin',
  RepeaterLoginResultRoleEnum.readWrite: 'read_write',
  RepeaterLoginResultRoleEnum.readOnly: 'read_only',
  RepeaterLoginResultRoleEnum.guest: 'guest',
  RepeaterLoginResultRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
