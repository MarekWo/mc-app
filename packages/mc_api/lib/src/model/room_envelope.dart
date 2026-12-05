//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/room.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomEnvelope {
  /// Returns a new [RoomEnvelope] instance.
  RoomEnvelope({

    required  this.room,
  });

  @JsonKey(
    
    name: r'room',
    required: true,
    includeIfNull: false,
  )


  final Room room;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RoomEnvelope &&
      other.room == room;

    @override
    int get hashCode =>
        room.hashCode;

  factory RoomEnvelope.fromJson(Map<String, dynamic> json) => _$RoomEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$RoomEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

