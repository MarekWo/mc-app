// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomUpdateCWProxy {
  RoomUpdate autoLogin(bool? autoLogin);

  RoomUpdate muted(bool? muted);

  RoomUpdate password(String? password);

  RoomUpdate viewers(RoomUpdateViewersEnum? viewers);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomUpdate call({
    bool? autoLogin,
    bool? muted,
    String? password,
    RoomUpdateViewersEnum? viewers,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomUpdate.copyWith.fieldName(...)`
class _$RoomUpdateCWProxyImpl implements _$RoomUpdateCWProxy {
  const _$RoomUpdateCWProxyImpl(this._value);

  final RoomUpdate _value;

  @override
  RoomUpdate autoLogin(bool? autoLogin) => this(autoLogin: autoLogin);

  @override
  RoomUpdate muted(bool? muted) => this(muted: muted);

  @override
  RoomUpdate password(String? password) => this(password: password);

  @override
  RoomUpdate viewers(RoomUpdateViewersEnum? viewers) => this(viewers: viewers);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomUpdate call({
    Object? autoLogin = const $CopyWithPlaceholder(),
    Object? muted = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? viewers = const $CopyWithPlaceholder(),
  }) {
    return RoomUpdate(
      autoLogin: autoLogin == const $CopyWithPlaceholder()
          ? _value.autoLogin
          // ignore: cast_nullable_to_non_nullable
          : autoLogin as bool?,
      muted: muted == const $CopyWithPlaceholder()
          ? _value.muted
          // ignore: cast_nullable_to_non_nullable
          : muted as bool?,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      viewers: viewers == const $CopyWithPlaceholder()
          ? _value.viewers
          // ignore: cast_nullable_to_non_nullable
          : viewers as RoomUpdateViewersEnum?,
    );
  }
}

extension $RoomUpdateCopyWith on RoomUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfRoomUpdate.copyWith(...)` or like so:`instanceOfRoomUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomUpdateCWProxy get copyWith => _$RoomUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomUpdate _$RoomUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomUpdate', json, ($checkedConvert) {
      final val = RoomUpdate(
        autoLogin: $checkedConvert('auto_login', (v) => v as bool?),
        muted: $checkedConvert('muted', (v) => v as bool?),
        password: $checkedConvert('password', (v) => v as String?),
        viewers: $checkedConvert(
          'viewers',
          (v) => $enumDecodeNullable(
            _$RoomUpdateViewersEnumEnumMap,
            v,
            unknownValue: RoomUpdateViewersEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'autoLogin': 'auto_login'});

Map<String, dynamic> _$RoomUpdateToJson(RoomUpdate instance) =>
    <String, dynamic>{
      'auto_login': ?instance.autoLogin,
      'muted': ?instance.muted,
      'password': ?instance.password,
      'viewers': ?_$RoomUpdateViewersEnumEnumMap[instance.viewers],
    };

const _$RoomUpdateViewersEnumEnumMap = {
  RoomUpdateViewersEnum.hidden: 'hidden',
  RoomUpdateViewersEnum.read: 'read',
  RoomUpdateViewersEnum.post: 'post',
  RoomUpdateViewersEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
