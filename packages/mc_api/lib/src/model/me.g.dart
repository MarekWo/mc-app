// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeCWProxy {
  Me auth(MeAuthEnum auth);

  Me deviceId(int? deviceId);

  Me kind(MeKindEnum kind);

  Me name(String? name);

  Me role(MeRoleEnum role);

  Me viewerCanSend(bool viewerCanSend);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Me(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Me(...).copyWith(id: 12, name: "My name")
  /// ````
  Me call({
    MeAuthEnum auth,
    int? deviceId,
    MeKindEnum kind,
    String? name,
    MeRoleEnum role,
    bool viewerCanSend,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMe.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMe.copyWith.fieldName(...)`
class _$MeCWProxyImpl implements _$MeCWProxy {
  const _$MeCWProxyImpl(this._value);

  final Me _value;

  @override
  Me auth(MeAuthEnum auth) => this(auth: auth);

  @override
  Me deviceId(int? deviceId) => this(deviceId: deviceId);

  @override
  Me kind(MeKindEnum kind) => this(kind: kind);

  @override
  Me name(String? name) => this(name: name);

  @override
  Me role(MeRoleEnum role) => this(role: role);

  @override
  Me viewerCanSend(bool viewerCanSend) => this(viewerCanSend: viewerCanSend);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Me(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Me(...).copyWith(id: 12, name: "My name")
  /// ````
  Me call({
    Object? auth = const $CopyWithPlaceholder(),
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? viewerCanSend = const $CopyWithPlaceholder(),
  }) {
    return Me(
      auth: auth == const $CopyWithPlaceholder()
          ? _value.auth
          // ignore: cast_nullable_to_non_nullable
          : auth as MeAuthEnum,
      deviceId: deviceId == const $CopyWithPlaceholder()
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as int?,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as MeKindEnum,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as MeRoleEnum,
      viewerCanSend: viewerCanSend == const $CopyWithPlaceholder()
          ? _value.viewerCanSend
          // ignore: cast_nullable_to_non_nullable
          : viewerCanSend as bool,
    );
  }
}

extension $MeCopyWith on Me {
  /// Returns a callable class that can be used as follows: `instanceOfMe.copyWith(...)` or like so:`instanceOfMe.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeCWProxy get copyWith => _$MeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Me _$MeFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Me',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'auth',
        'device_id',
        'kind',
        'name',
        'role',
        'viewer_can_send',
      ],
    );
    final val = Me(
      auth: $checkedConvert(
        'auth',
        (v) => $enumDecode(
          _$MeAuthEnumEnumMap,
          v,
          unknownValue: MeAuthEnum.unknownDefaultOpenApi,
        ),
      ),
      deviceId: $checkedConvert('device_id', (v) => (v as num?)?.toInt()),
      kind: $checkedConvert(
        'kind',
        (v) => $enumDecode(
          _$MeKindEnumEnumMap,
          v,
          unknownValue: MeKindEnum.unknownDefaultOpenApi,
        ),
      ),
      name: $checkedConvert('name', (v) => v as String?),
      role: $checkedConvert(
        'role',
        (v) => $enumDecode(
          _$MeRoleEnumEnumMap,
          v,
          unknownValue: MeRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      viewerCanSend: $checkedConvert('viewer_can_send', (v) => v as bool),
    );
    return val;
  },
  fieldKeyMap: const {
    'deviceId': 'device_id',
    'viewerCanSend': 'viewer_can_send',
  },
);

Map<String, dynamic> _$MeToJson(Me instance) => <String, dynamic>{
  'auth': _$MeAuthEnumEnumMap[instance.auth]!,
  'device_id': instance.deviceId,
  'kind': _$MeKindEnumEnumMap[instance.kind]!,
  'name': instance.name,
  'role': _$MeRoleEnumEnumMap[instance.role]!,
  'viewer_can_send': instance.viewerCanSend,
};

const _$MeAuthEnumEnumMap = {
  MeAuthEnum.on_: 'on',
  MeAuthEnum.off: 'off',
  MeAuthEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$MeKindEnumEnumMap = {
  MeKindEnum.session: 'session',
  MeKindEnum.token: 'token',
  MeKindEnum.anonymous: 'anonymous',
  MeKindEnum.authOff: 'auth_off',
  MeKindEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$MeRoleEnumEnumMap = {
  MeRoleEnum.owner: 'owner',
  MeRoleEnum.viewer: 'viewer',
  MeRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
