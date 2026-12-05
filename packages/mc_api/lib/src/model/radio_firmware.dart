//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_firmware.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioFirmware {
  /// Returns a new [RadioFirmware] instance.
  RadioFirmware({

    required  this.code,

    required  this.version,
  });

      /// FIRMWARE_VER_CODE: what the firmware can do
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: true,
  )


  final int? code;



  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: true,
  )


  final String? version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioFirmware &&
      other.code == code &&
      other.version == version;

    @override
    int get hashCode =>
        (code == null ? 0 : code.hashCode) +
        (version == null ? 0 : version.hashCode);

  factory RadioFirmware.fromJson(Map<String, dynamic> json) => _$RadioFirmwareFromJson(json);

  Map<String, dynamic> toJson() => _$RadioFirmwareToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

