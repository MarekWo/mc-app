//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pairing_code_issued.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PairingCodeIssued {
  /// Returns a new [PairingCodeIssued] instance.
  PairingCodeIssued({

    required  this.code,

    required  this.deviceName,

    required  this.expiresAt,

    required  this.qrPayload,

    required  this.qrPng,

    required  this.role,

    required  this.serverUrl,
  });

      /// One-time, shown once
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'device_name',
    required: true,
    includeIfNull: true,
  )


  final String? deviceName;



      /// Unix seconds
  @JsonKey(
    
    name: r'expires_at',
    required: true,
    includeIfNull: false,
  )


  final int expiresAt;



      /// mcwebui://pair?v=1&url=...&code=...
  @JsonKey(
    
    name: r'qr_payload',
    required: true,
    includeIfNull: false,
  )


  final String qrPayload;



      /// data: URL of the QR image
  @JsonKey(
    
    name: r'qr_png',
    required: true,
    includeIfNull: false,
  )


  final String qrPng;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: PairingCodeIssuedRoleEnum.unknownDefaultOpenApi,
  )


  final PairingCodeIssuedRoleEnum role;



  @JsonKey(
    
    name: r'server_url',
    required: true,
    includeIfNull: false,
  )


  final String serverUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PairingCodeIssued &&
      other.code == code &&
      other.deviceName == deviceName &&
      other.expiresAt == expiresAt &&
      other.qrPayload == qrPayload &&
      other.qrPng == qrPng &&
      other.role == role &&
      other.serverUrl == serverUrl;

    @override
    int get hashCode =>
        code.hashCode +
        (deviceName == null ? 0 : deviceName.hashCode) +
        expiresAt.hashCode +
        qrPayload.hashCode +
        qrPng.hashCode +
        role.hashCode +
        serverUrl.hashCode;

  factory PairingCodeIssued.fromJson(Map<String, dynamic> json) => _$PairingCodeIssuedFromJson(json);

  Map<String, dynamic> toJson() => _$PairingCodeIssuedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PairingCodeIssuedRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const PairingCodeIssuedRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


