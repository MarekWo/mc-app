//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/device.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeviceEnvelope {
  /// Returns a new [DeviceEnvelope] instance.
  DeviceEnvelope({

    required  this.device,
  });

  @JsonKey(
    
    name: r'device',
    required: true,
    includeIfNull: false,
  )


  final Device device;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeviceEnvelope &&
      other.device == device;

    @override
    int get hashCode =>
        device.hashCode;

  factory DeviceEnvelope.fromJson(Map<String, dynamic> json) => _$DeviceEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

