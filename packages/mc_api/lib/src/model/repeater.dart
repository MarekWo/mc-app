//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater_session.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Repeater {
  /// Returns a new [Repeater] instance.
  Repeater({

    required  this.addedAt,

    required  this.conversation,

    required  this.hasPassword,

    required  this.lastLoginAt,

    required  this.lastLoginRole,

    required  this.name,

    required  this.publicKey,

    required  this.session,

    required  this.type,
  });

      /// Unix seconds
  @JsonKey(
    
    name: r'added_at',
    required: true,
    includeIfNull: true,
  )


  final int? addedAt;



      /// d:<public key>
  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: true,
  )


  final String? conversation;



      /// A password is saved (never readable)
  @JsonKey(
    
    name: r'has_password',
    required: true,
    includeIfNull: false,
  )


  final bool hasPassword;



      /// Unix seconds
  @JsonKey(
    
    name: r'last_login_at',
    required: true,
    includeIfNull: true,
  )


  final int? lastLoginAt;



      /// admin or guest only (read-only and read-write are guest here, an enum v1 cannot widen); session.role has the role
  @JsonKey(
    
    name: r'last_login_role',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RepeaterLastLoginRoleEnum.unknownDefaultOpenApi,
  )


  final RepeaterLastLoginRoleEnum? lastLoginRole;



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



  @JsonKey(
    
    name: r'session',
    required: true,
    includeIfNull: false,
  )


  final RepeaterSession session;



      /// 2 repeater, 3 room server; null: the contact is gone or of another type
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RepeaterTypeEnum.unknownDefaultOpenApi,
  )


  final RepeaterTypeEnum? type;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Repeater &&
      other.addedAt == addedAt &&
      other.conversation == conversation &&
      other.hasPassword == hasPassword &&
      other.lastLoginAt == lastLoginAt &&
      other.lastLoginRole == lastLoginRole &&
      other.name == name &&
      other.publicKey == publicKey &&
      other.session == session &&
      other.type == type;

    @override
    int get hashCode =>
        (addedAt == null ? 0 : addedAt.hashCode) +
        (conversation == null ? 0 : conversation.hashCode) +
        hasPassword.hashCode +
        (lastLoginAt == null ? 0 : lastLoginAt.hashCode) +
        (lastLoginRole == null ? 0 : lastLoginRole.hashCode) +
        name.hashCode +
        publicKey.hashCode +
        session.hashCode +
        (type == null ? 0 : type.hashCode);

  factory Repeater.fromJson(Map<String, dynamic> json) => _$RepeaterFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// admin or guest only (read-only and read-write are guest here, an enum v1 cannot widen); session.role has the role
enum RepeaterLastLoginRoleEnum {
@JsonValue(r'admin')
admin(r'admin'),
@JsonValue(r'guest')
guest(r'guest'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterLastLoginRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


/// 2 repeater, 3 room server; null: the contact is gone or of another type
enum RepeaterTypeEnum {
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const RepeaterTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


