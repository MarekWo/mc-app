//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/room.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomList {
  /// Returns a new [RoomList] instance.
  RoomList({

    required  this.rooms,
  });

  @JsonKey(
    
    name: r'rooms',
    required: true,
    includeIfNull: false,
  )


  final List<Room> rooms;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RoomList &&
      other.rooms == rooms;

    @override
    int get hashCode =>
        rooms.hashCode;

  factory RoomList.fromJson(Map<String, dynamic> json) => _$RoomListFromJson(json);

  Map<String, dynamic> toJson() => _$RoomListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

