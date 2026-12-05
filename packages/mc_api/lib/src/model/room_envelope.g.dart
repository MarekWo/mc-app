// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomEnvelopeCWProxy {
  RoomEnvelope room(Room room);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomEnvelope call({Room room});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomEnvelope.copyWith.fieldName(...)`
class _$RoomEnvelopeCWProxyImpl implements _$RoomEnvelopeCWProxy {
  const _$RoomEnvelopeCWProxyImpl(this._value);

  final RoomEnvelope _value;

  @override
  RoomEnvelope room(Room room) => this(room: room);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomEnvelope call({Object? room = const $CopyWithPlaceholder()}) {
    return RoomEnvelope(
      room: room == const $CopyWithPlaceholder()
          ? _value.room
          // ignore: cast_nullable_to_non_nullable
          : room as Room,
    );
  }
}

extension $RoomEnvelopeCopyWith on RoomEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfRoomEnvelope.copyWith(...)` or like so:`instanceOfRoomEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomEnvelopeCWProxy get copyWith => _$RoomEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomEnvelope _$RoomEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['room']);
      final val = RoomEnvelope(
        room: $checkedConvert(
          'room',
          (v) => Room.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RoomEnvelopeToJson(RoomEnvelope instance) =>
    <String, dynamic>{'room': instance.room.toJson()};
