//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'token_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TokenRequest {
  /// Returns a new [TokenRequest] instance.
  TokenRequest({

     this.deviceName,

    required  this.password,

     this.role,
  });

  @JsonKey(
    
    name: r'device_name',
    required: false,
    includeIfNull: false,
  )


  final String? deviceName;



  @JsonKey(
    
    name: r'password',
    required: true,
    includeIfNull: false,
  )


  final String password;



  @JsonKey(
    
    name: r'role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: TokenRequestRoleEnum.unknownDefaultOpenApi,
  )


  final TokenRequestRoleEnum? role;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TokenRequest &&
      other.deviceName == deviceName &&
      other.password == password &&
      other.role == role;

    @override
    int get hashCode =>
        deviceName.hashCode +
        password.hashCode +
        role.hashCode;

  factory TokenRequest.fromJson(Map<String, dynamic> json) => _$TokenRequestFromJson(json);

  Map<String, dynamic> toJson() => _$TokenRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum TokenRequestRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const TokenRequestRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


