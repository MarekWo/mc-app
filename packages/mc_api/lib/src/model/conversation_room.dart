//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'conversation_room.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConversationRoom {
  /// Returns a new [ConversationRoom] instance.
  ConversationRoom({

    required  this.canPost,

     this.loggedIn,

     this.role,

     this.viewers,
  });

      /// The caller may post now: the radio is logged in with a role that posts (and, for viewers, the room is shared with viewers 'post' and viewers may send)
  @JsonKey(
    
    name: r'can_post',
    required: true,
    includeIfNull: false,
  )


  final bool canPost;



      /// Owners only
  @JsonKey(
    
    name: r'logged_in',
    required: false,
    includeIfNull: false,
  )


  final bool? loggedIn;



      /// Owners only: the role of the session
  @JsonKey(
    
    name: r'role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: ConversationRoomRoleEnum.unknownDefaultOpenApi,
  )


  final ConversationRoomRoleEnum? role;



      /// Owners only
  @JsonKey(
    
    name: r'viewers',
    required: false,
    includeIfNull: false,
  unknownEnumValue: ConversationRoomViewersEnum.unknownDefaultOpenApi,
  )


  final ConversationRoomViewersEnum? viewers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConversationRoom &&
      other.canPost == canPost &&
      other.loggedIn == loggedIn &&
      other.role == role &&
      other.viewers == viewers;

    @override
    int get hashCode =>
        canPost.hashCode +
        loggedIn.hashCode +
        (role == null ? 0 : role.hashCode) +
        viewers.hashCode;

  factory ConversationRoom.fromJson(Map<String, dynamic> json) => _$ConversationRoomFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationRoomToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Owners only: the role of the session
enum ConversationRoomRoleEnum {
@JsonValue(r'admin')
admin(r'admin'),
@JsonValue(r'read_write')
readWrite(r'read_write'),
@JsonValue(r'read_only')
readOnly(r'read_only'),
@JsonValue(r'guest')
guest(r'guest'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationRoomRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


/// Owners only
enum ConversationRoomViewersEnum {
@JsonValue(r'hidden')
hidden(r'hidden'),
@JsonValue(r'read')
read(r'read'),
@JsonValue(r'post')
post(r'post'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationRoomViewersEnum(this.value);

final String value;

@override
String toString() => value;
}


