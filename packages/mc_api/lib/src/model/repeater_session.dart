//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_session.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSession {
  /// Returns a new [RepeaterSession] instance.
  RepeaterSession({

     this.fwVerLevel,

    required  this.isAdmin,

     this.lastAnswerAt,

    required  this.loggedIn,

    required  this.loggedInAt,

    required  this.permissions,

     this.role,

    required  this.stale,

     this.unanswered,
  });

      /// Revision 11: FIRMWARE_VER_LEVEL the node sent at the login (2: has owner_info); null: old firmware or no session
  @JsonKey(
    
    name: r'fw_ver_level',
    required: false,
    includeIfNull: false,
  )


  final int? fwVerLevel;



      /// CLI, settings and regions need it
  @JsonKey(
    
    name: r'is_admin',
    required: true,
    includeIfNull: false,
  )


  final bool isAdmin;



      /// Revision 11: unix seconds of the last answer to a request of this session (the login counts); anonymous ones (clock, owner, regions) do not count
  @JsonKey(
    
    name: r'last_answer_at',
    required: false,
    includeIfNull: false,
  )


  final num? lastAnswerAt;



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



      /// ACL byte the node granted; null: old firmware
  @JsonKey(
    
    name: r'permissions',
    required: true,
    includeIfNull: true,
  )


  final int? permissions;



      /// Revision 11: from the ACL byte (permissions & 3); null: old firmware or no session
  @JsonKey(
    
    name: r'role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: RepeaterSessionRoleEnum.unknownDefaultOpenApi,
  )


  final RepeaterSessionRoleEnum? role;



      /// The radio reconnected since. The node usually still knows us; log in again when it does not answer
  @JsonKey(
    
    name: r'stale',
    required: true,
    includeIfNull: false,
  )


  final bool stale;



      /// Revision 11: requests of this session unanswered since that answer. A node that dropped us (a guest evicted from a full ACL, a reboot) answers none: log in again
  @JsonKey(
    
    name: r'unanswered',
    required: false,
    includeIfNull: false,
  )


  final int? unanswered;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSession &&
      other.fwVerLevel == fwVerLevel &&
      other.isAdmin == isAdmin &&
      other.lastAnswerAt == lastAnswerAt &&
      other.loggedIn == loggedIn &&
      other.loggedInAt == loggedInAt &&
      other.permissions == permissions &&
      other.role == role &&
      other.stale == stale &&
      other.unanswered == unanswered;

    @override
    int get hashCode =>
        (fwVerLevel == null ? 0 : fwVerLevel.hashCode) +
        isAdmin.hashCode +
        (lastAnswerAt == null ? 0 : lastAnswerAt.hashCode) +
        loggedIn.hashCode +
        (loggedInAt == null ? 0 : loggedInAt.hashCode) +
        (permissions == null ? 0 : permissions.hashCode) +
        (role == null ? 0 : role.hashCode) +
        stale.hashCode +
        (unanswered == null ? 0 : unanswered.hashCode);

  factory RepeaterSession.fromJson(Map<String, dynamic> json) => _$RepeaterSessionFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Revision 11: from the ACL byte (permissions & 3); null: old firmware or no session
enum RepeaterSessionRoleEnum {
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

const RepeaterSessionRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


