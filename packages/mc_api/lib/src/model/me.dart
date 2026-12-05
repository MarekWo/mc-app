//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'me.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Me {
  /// Returns a new [Me] instance.
  Me({

    required  this.auth,

    required  this.deviceId,

    required  this.kind,

    required  this.name,

    required  this.role,

    required  this.viewerCanSend,
  });

  @JsonKey(
    
    name: r'auth',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MeAuthEnum.unknownDefaultOpenApi,
  )


  final MeAuthEnum auth;



  @JsonKey(
    
    name: r'device_id',
    required: true,
    includeIfNull: true,
  )


  final int? deviceId;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MeKindEnum.unknownDefaultOpenApi,
  )


  final MeKindEnum kind;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MeRoleEnum.unknownDefaultOpenApi,
  )


  final MeRoleEnum role;



  @JsonKey(
    
    name: r'viewer_can_send',
    required: true,
    includeIfNull: false,
  )


  final bool viewerCanSend;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Me &&
      other.auth == auth &&
      other.deviceId == deviceId &&
      other.kind == kind &&
      other.name == name &&
      other.role == role &&
      other.viewerCanSend == viewerCanSend;

    @override
    int get hashCode =>
        auth.hashCode +
        (deviceId == null ? 0 : deviceId.hashCode) +
        kind.hashCode +
        (name == null ? 0 : name.hashCode) +
        role.hashCode +
        viewerCanSend.hashCode;

  factory Me.fromJson(Map<String, dynamic> json) => _$MeFromJson(json);

  Map<String, dynamic> toJson() => _$MeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum MeAuthEnum {
@JsonValue(r'on')
on_(r'on'),
@JsonValue(r'off')
off(r'off'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MeAuthEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MeKindEnum {
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'token')
token(r'token'),
@JsonValue(r'anonymous')
anonymous(r'anonymous'),
@JsonValue(r'auth_off')
authOff(r'auth_off'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MeKindEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MeRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MeRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


