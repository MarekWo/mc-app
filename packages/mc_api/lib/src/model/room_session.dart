//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_session.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomSession {
  /// Returns a new [RoomSession] instance.
  RoomSession({

    required  this.lastHeard,

    required  this.loggedIn,

    required  this.loggedInAt,

    required  this.role,

    required  this.stale,
  });

      /// Last text from the room (unix seconds)
  @JsonKey(
    
    name: r'last_heard',
    required: true,
    includeIfNull: true,
  )


  final num? lastHeard;



  @JsonKey(
    
    name: r'logged_in',
    required: true,
    includeIfNull: false,
  )


  final bool loggedIn;



      /// Unix seconds
  @JsonKey(
    
    name: r'logged_in_at',
    required: true,
    includeIfNull: true,
  )


  final num? loggedInAt;



      /// guest cannot post (the room drops it without an ACK)
  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RoomSessionRoleEnum.unknownDefaultOpenApi,
  )


  final RoomSessionRoleEnum? role;



      /// The radio reconnected since the login: the room may have stopped pushing posts; log in again
  @JsonKey(
    
    name: r'stale',
    required: true,
    includeIfNull: false,
  )


  final bool stale;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RoomSession &&
      other.lastHeard == lastHeard &&
      other.loggedIn == loggedIn &&
      other.loggedInAt == loggedInAt &&
      other.role == role &&
      other.stale == stale;

    @override
    int get hashCode =>
        (lastHeard == null ? 0 : lastHeard.hashCode) +
        loggedIn.hashCode +
        (loggedInAt == null ? 0 : loggedInAt.hashCode) +
        (role == null ? 0 : role.hashCode) +
        stale.hashCode;

  factory RoomSession.fromJson(Map<String, dynamic> json) => _$RoomSessionFromJson(json);

  Map<String, dynamic> toJson() => _$RoomSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// guest cannot post (the room drops it without an ACK)
enum RoomSessionRoleEnum {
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

const RoomSessionRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


