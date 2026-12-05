//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pairing_code_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PairingCodeRequest {
  /// Returns a new [PairingCodeRequest] instance.
  PairingCodeRequest({

     this.deviceName,

     this.role,
  });

  @JsonKey(
    
    name: r'device_name',
    required: false,
    includeIfNull: false,
  )


  final String? deviceName;



  @JsonKey(
    
    name: r'role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: PairingCodeRequestRoleEnum.unknownDefaultOpenApi,
  )


  final PairingCodeRequestRoleEnum? role;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PairingCodeRequest &&
      other.deviceName == deviceName &&
      other.role == role;

    @override
    int get hashCode =>
        deviceName.hashCode +
        role.hashCode;

  factory PairingCodeRequest.fromJson(Map<String, dynamic> json) => _$PairingCodeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PairingCodeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PairingCodeRequestRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const PairingCodeRequestRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


