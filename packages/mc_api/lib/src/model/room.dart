//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/room_session.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Room {
  /// Returns a new [Room] instance.
  Room({

     this.autoLogin,

    required  this.canPost,

    required  this.conversation,

     this.hasPassword,

     this.lastLoginAt,

     this.lastLoginRole,

     this.muted,

    required  this.name,

    required  this.publicKey,

     this.session,

    required  this.viewers,
  });

      /// Owners only: logged in again after a connect and periodically (needs a saved password)
  @JsonKey(
    
    name: r'auto_login',
    required: false,
    includeIfNull: false,
  )


  final bool? autoLogin;



      /// The caller may post now
  @JsonKey(
    
    name: r'can_post',
    required: true,
    includeIfNull: false,
  )


  final bool canPost;



      /// d:<public key>: its posts
  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: false,
  )


  final String conversation;



      /// Owners only: a password is saved
  @JsonKey(
    
    name: r'has_password',
    required: false,
    includeIfNull: false,
  )


  final bool? hasPassword;



      /// Unix seconds. Owners only
  @JsonKey(
    
    name: r'last_login_at',
    required: false,
    includeIfNull: false,
  )


  final int? lastLoginAt;



      /// Owners only
  @JsonKey(
    
    name: r'last_login_role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: RoomLastLoginRoleEnum.unknownDefaultOpenApi,
  )


  final RoomLastLoginRoleEnum? lastLoginRole;



      /// Owners only: posts do not notify
  @JsonKey(
    
    name: r'muted',
    required: false,
    includeIfNull: false,
  )


  final bool? muted;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;



      /// Owners only
  @JsonKey(
    
    name: r'session',
    required: false,
    includeIfNull: false,
  )


  final RoomSession? session;



      /// What viewers may do: hidden (nothing), read, post
  @JsonKey(
    
    name: r'viewers',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RoomViewersEnum.unknownDefaultOpenApi,
  )


  final RoomViewersEnum viewers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Room &&
      other.autoLogin == autoLogin &&
      other.canPost == canPost &&
      other.conversation == conversation &&
      other.hasPassword == hasPassword &&
      other.lastLoginAt == lastLoginAt &&
      other.lastLoginRole == lastLoginRole &&
      other.muted == muted &&
      other.name == name &&
      other.publicKey == publicKey &&
      other.session == session &&
      other.viewers == viewers;

    @override
    int get hashCode =>
        autoLogin.hashCode +
        canPost.hashCode +
        conversation.hashCode +
        hasPassword.hashCode +
        (lastLoginAt == null ? 0 : lastLoginAt.hashCode) +
        (lastLoginRole == null ? 0 : lastLoginRole.hashCode) +
        muted.hashCode +
        name.hashCode +
        publicKey.hashCode +
        session.hashCode +
        viewers.hashCode;

  factory Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);

  Map<String, dynamic> toJson() => _$RoomToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Owners only
enum RoomLastLoginRoleEnum {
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

const RoomLastLoginRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


/// What viewers may do: hidden (nothing), read, post
enum RoomViewersEnum {
@JsonValue(r'hidden')
hidden(r'hidden'),
@JsonValue(r'read')
read(r'read'),
@JsonValue(r'post')
post(r'post'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RoomViewersEnum(this.value);

final String value;

@override
String toString() => value;
}


