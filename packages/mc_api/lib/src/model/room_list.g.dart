// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomListCWProxy {
  RoomList rooms(List<Room> rooms);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomList(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomList call({List<Room> rooms});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomList.copyWith.fieldName(...)`
class _$RoomListCWProxyImpl implements _$RoomListCWProxy {
  const _$RoomListCWProxyImpl(this._value);

  final RoomList _value;

  @override
  RoomList rooms(List<Room> rooms) => this(rooms: rooms);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomList(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomList call({Object? rooms = const $CopyWithPlaceholder()}) {
    return RoomList(
      rooms: rooms == const $CopyWithPlaceholder()
          ? _value.rooms
          // ignore: cast_nullable_to_non_nullable
          : rooms as List<Room>,
    );
  }
}

extension $RoomListCopyWith on RoomList {
  /// Returns a callable class that can be used as follows: `instanceOfRoomList.copyWith(...)` or like so:`instanceOfRoomList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomListCWProxy get copyWith => _$RoomListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomList _$RoomListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['rooms']);
      final val = RoomList(
        rooms: $checkedConvert(
          'rooms',
          (v) => (v as List<dynamic>)
              .map((e) => Room.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RoomListToJson(RoomList instance) => <String, dynamic>{
  'rooms': instance.rooms.map((e) => e.toJson()).toList(),
};
