//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeviceUpdate {
  /// Returns a new [DeviceUpdate] instance.
  DeviceUpdate({

     this.name,

     this.notifyEnabled,

     this.notifySound,

     this.role,
  });

  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



  @JsonKey(
    
    name: r'notify_enabled',
    required: false,
    includeIfNull: false,
  )


  final bool? notifyEnabled;



  @JsonKey(
    
    name: r'notify_sound',
    required: false,
    includeIfNull: false,
  )


  final bool? notifySound;



  @JsonKey(
    
    name: r'role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: DeviceUpdateRoleEnum.unknownDefaultOpenApi,
  )


  final DeviceUpdateRoleEnum? role;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeviceUpdate &&
      other.name == name &&
      other.notifyEnabled == notifyEnabled &&
      other.notifySound == notifySound &&
      other.role == role;

    @override
    int get hashCode =>
        name.hashCode +
        notifyEnabled.hashCode +
        notifySound.hashCode +
        role.hashCode;

  factory DeviceUpdate.fromJson(Map<String, dynamic> json) => _$DeviceUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum DeviceUpdateRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'viewer')
viewer(r'viewer'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DeviceUpdateRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


