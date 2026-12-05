// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_login.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomLoginCWProxy {
  RoomLogin password(String? password);

  RoomLogin save(bool? save);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomLogin(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomLogin(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomLogin call({String? password, bool? save});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomLogin.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomLogin.copyWith.fieldName(...)`
class _$RoomLoginCWProxyImpl implements _$RoomLoginCWProxy {
  const _$RoomLoginCWProxyImpl(this._value);

  final RoomLogin _value;

  @override
  RoomLogin password(String? password) => this(password: password);

  @override
  RoomLogin save(bool? save) => this(save: save);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomLogin(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomLogin(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomLogin call({
    Object? password = const $CopyWithPlaceholder(),
    Object? save = const $CopyWithPlaceholder(),
  }) {
    return RoomLogin(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      save: save == const $CopyWithPlaceholder()
          ? _value.save
          // ignore: cast_nullable_to_non_nullable
          : save as bool?,
    );
  }
}

extension $RoomLoginCopyWith on RoomLogin {
  /// Returns a callable class that can be used as follows: `instanceOfRoomLogin.copyWith(...)` or like so:`instanceOfRoomLogin.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomLoginCWProxy get copyWith => _$RoomLoginCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomLogin _$RoomLoginFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomLogin', json, ($checkedConvert) {
      final val = RoomLogin(
        password: $checkedConvert('password', (v) => v as String?),
        save: $checkedConvert('save', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$RoomLoginToJson(RoomLogin instance) => <String, dynamic>{
  'password': ?instance.password,
  'save': ?instance.save,
};
