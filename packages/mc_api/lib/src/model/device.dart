//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Device {
  /// Returns a new [Device] instance.
  Device({

    required  this.createdAt,

    required  this.id,

    required  this.lastSeenAt,

    required  this.lastSeenIp,

    required  this.name,

    required  this.notifyEnabled,

    required  this.notifySound,

    required  this.pairedVia,

    required  this.role,

    required  this.userAgent,
  });

      /// Unix seconds
  @JsonKey(
    
    name: r'created_at',
    required: true,
    includeIfNull: false,
  )


  final int createdAt;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final int id;



      /// Unix seconds (updated at most every few minutes)
  @JsonKey(
    
    name: r'last_seen_at',
    required: true,
    includeIfNull: true,
  )


  final int? lastSeenAt;



  @JsonKey(
    
    name: r'last_seen_ip',
    required: true,
    includeIfNull: true,
  )


  final String? lastSeenIp;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Notifications for this device (R17)
  @JsonKey(
    
    name: r'notify_enabled',
    required: true,
    includeIfNull: false,
  )


  final bool notifyEnabled;



      /// Play a sound with them
  @JsonKey(
    
    name: r'notify_sound',
    required: true,
    includeIfNull: false,
  )


  final bool notifySound;



      /// demo: joined the public demo (revision 6)
  @JsonKey(
    
    name: r'paired_via',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DevicePairedViaEnum.unknownDefaultOpenApi,
  )


  final DevicePairedViaEnum pairedVia;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DeviceRoleEnum.unknownDefaultOpenApi,
  )


  final DeviceRoleEnum role;



  @JsonKey(
    
    name: r'user_agent',
    required: true,
    includeIfNull: true,
  )


  final String? userAgent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Device &&
      other.createdAt == createdAt &&
      other.id == id &&
      other.lastSeenAt == lastSeenAt &&
      other.lastSeenIp == lastSeenIp &&
      other.name == name &&
      other.notifyEnabled == notifyEnabled &&
      other.notifySound == notifySound &&
      other.pairedVia == pairedVia &&
      other.role == role &&
      other.userAgent == userAgent;

    @override
    int get hashCode =>
        createdAt.hashCode +
        id.hashCode +
        (lastSeenAt == null ? 0 : lastSeenAt.hashCode) +
        (lastSeenIp == null ? 0 : lastSeenIp.hashCode) +
        name.hashCode +
        notifyEnabled.hashCode +
        notifySound.hashCode +
        pairedVia.hashCode +
        role.hashCode +
        (userAgent == null ? 0 : userAgent.hashCode);

  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// demo: joined the public demo (revision 6)
enum DevicePairedViaEnum {
@JsonValue(r'code')
code(r'code'),
@JsonValue(r'password')
password(r'password'),
@JsonValue(r'demo')
demo(r'demo'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DevicePairedViaEnum(this.value);

final String value;

@override
String toString() => value;
}


enum DeviceRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeviceRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


