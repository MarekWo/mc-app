//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_login_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterLoginResult {
  /// Returns a new [RepeaterLoginResult] instance.
  RepeaterLoginResult({

     this.fwVerLevel,

    required  this.isAdmin,

    required  this.loggedInAt,

    required  this.nodeTime,

    required  this.passwordSaved,

    required  this.permissions,

    required  this.role,

    required  this.warning,
  });

      /// Revision 11: FIRMWARE_VER_LEVEL of the node; null: old firmware
  @JsonKey(
    
    name: r'fw_ver_level',
    required: false,
    includeIfNull: false,
  )


  final int? fwVerLevel;



  @JsonKey(
    
    name: r'is_admin',
    required: true,
    includeIfNull: false,
  )


  final bool isAdmin;



      /// Unix seconds (server clock)
  @JsonKey(
    
    name: r'logged_in_at',
    required: true,
    includeIfNull: true,
  )


  final num? loggedInAt;



      /// The node's clock at the login, unix seconds
  @JsonKey(
    
    name: r'node_time',
    required: true,
    includeIfNull: true,
  )


  final num? nodeTime;



  @JsonKey(
    
    name: r'password_saved',
    required: true,
    includeIfNull: false,
  )


  final bool passwordSaved;



  @JsonKey(
    
    name: r'permissions',
    required: true,
    includeIfNull: true,
  )


  final int? permissions;



      /// Revision 11: of a repeater too from the ACL byte (admin, read_write, read_only, guest); before it, and with old firmware, admin or guest
  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterLoginResultRoleEnum.unknownDefaultOpenApi,
  )


  final RepeaterLoginResultRoleEnum role;



      /// not_saved: save was asked for and not done: only the guest role of a room, or a login with another password went unanswered in the last two minutes, so this answer may be its. Log in again later to save
  @JsonKey(
    
    name: r'warning',
    required: true,
    includeIfNull: true,
  )


  final String? warning;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterLoginResult &&
      other.fwVerLevel == fwVerLevel &&
      other.isAdmin == isAdmin &&
      other.loggedInAt == loggedInAt &&
      other.nodeTime == nodeTime &&
      other.passwordSaved == passwordSaved &&
      other.permissions == permissions &&
      other.role == role &&
      other.warning == warning;

    @override
    int get hashCode =>
        (fwVerLevel == null ? 0 : fwVerLevel.hashCode) +
        isAdmin.hashCode +
        (loggedInAt == null ? 0 : loggedInAt.hashCode) +
        (nodeTime == null ? 0 : nodeTime.hashCode) +
        passwordSaved.hashCode +
        (permissions == null ? 0 : permissions.hashCode) +
        role.hashCode +
        (warning == null ? 0 : warning.hashCode);

  factory RepeaterLoginResult.fromJson(Map<String, dynamic> json) => _$RepeaterLoginResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterLoginResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Revision 11: of a repeater too from the ACL byte (admin, read_write, read_only, guest); before it, and with old firmware, admin or guest
enum RepeaterLoginResultRoleEnum {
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

const RepeaterLoginResultRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


