//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'demo_device_issued.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DemoDeviceIssued {
  /// Returns a new [DemoDeviceIssued] instance.
  DemoDeviceIssued({

    required  this.deviceId,

    required  this.idleExpirySeconds,

    required  this.name,

    required  this.role,

    required  this.token,
  });

  @JsonKey(
    
    name: r'device_id',
    required: true,
    includeIfNull: false,
  )


  final int deviceId;



      /// The token is dropped after this long unused (then 401 invalid_token: join again)
  @JsonKey(
    
    name: r'idle_expiry_seconds',
    required: true,
    includeIfNull: false,
  )


  final int idleExpirySeconds;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Always viewer
  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DemoDeviceIssuedRoleEnum.unknownDefaultOpenApi,
  )


  final DemoDeviceIssuedRoleEnum role;



      /// Send as X-MC-Token
  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DemoDeviceIssued &&
      other.deviceId == deviceId &&
      other.idleExpirySeconds == idleExpirySeconds &&
      other.name == name &&
      other.role == role &&
      other.token == token;

    @override
    int get hashCode =>
        deviceId.hashCode +
        idleExpirySeconds.hashCode +
        name.hashCode +
        role.hashCode +
        token.hashCode;

  factory DemoDeviceIssued.fromJson(Map<String, dynamic> json) => _$DemoDeviceIssuedFromJson(json);

  Map<String, dynamic> toJson() => _$DemoDeviceIssuedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Always viewer
enum DemoDeviceIssuedRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DemoDeviceIssuedRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


