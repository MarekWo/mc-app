//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pairing_state.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PairingState {
  /// Returns a new [PairingState] instance.
  PairingState({

    required  this.deviceId,

    required  this.deviceName,

    required  this.expiresAt,

    required  this.role,

    required  this.state,
  });

  @JsonKey(
    
    name: r'device_id',
    required: true,
    includeIfNull: true,
  )


  final int? deviceId;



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



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: PairingStateRoleEnum.unknownDefaultOpenApi,
  )


  final PairingStateRoleEnum role;



  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  unknownEnumValue: PairingStateStateEnum.unknownDefaultOpenApi,
  )


  final PairingStateStateEnum state;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PairingState &&
      other.deviceId == deviceId &&
      other.deviceName == deviceName &&
      other.expiresAt == expiresAt &&
      other.role == role &&
      other.state == state;

    @override
    int get hashCode =>
        (deviceId == null ? 0 : deviceId.hashCode) +
        (deviceName == null ? 0 : deviceName.hashCode) +
        expiresAt.hashCode +
        role.hashCode +
        state.hashCode;

  factory PairingState.fromJson(Map<String, dynamic> json) => _$PairingStateFromJson(json);

  Map<String, dynamic> toJson() => _$PairingStateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum PairingStateRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const PairingStateRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


enum PairingStateStateEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'used')
used(r'used'),
@JsonValue(r'expired')
expired(r'expired'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const PairingStateStateEnum(this.value);

final String value;

@override
String toString() => value;
}


