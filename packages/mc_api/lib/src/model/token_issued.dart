//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'token_issued.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TokenIssued {
  /// Returns a new [TokenIssued] instance.
  TokenIssued({

    required  this.deviceId,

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



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: TokenIssuedRoleEnum.unknownDefaultOpenApi,
  )


  final TokenIssuedRoleEnum role;



      /// Send as X-MC-Token
  @JsonKey(
    
    name: r'token',
    required: true,
    includeIfNull: false,
  )


  final String token;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TokenIssued &&
      other.deviceId == deviceId &&
      other.name == name &&
      other.role == role &&
      other.token == token;

    @override
    int get hashCode =>
        deviceId.hashCode +
        name.hashCode +
        role.hashCode +
        token.hashCode;

  factory TokenIssued.fromJson(Map<String, dynamic> json) => _$TokenIssuedFromJson(json);

  Map<String, dynamic> toJson() => _$TokenIssuedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum TokenIssuedRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const TokenIssuedRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


