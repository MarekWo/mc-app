//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'demo_device_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DemoDeviceRequest {
  /// Returns a new [DemoDeviceRequest] instance.
  DemoDeviceRequest({

     this.deviceName,
  });

  @JsonKey(
    
    name: r'device_name',
    required: false,
    includeIfNull: false,
  )


  final String? deviceName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DemoDeviceRequest &&
      other.deviceName == deviceName;

    @override
    int get hashCode =>
        deviceName.hashCode;

  factory DemoDeviceRequest.fromJson(Map<String, dynamic> json) => _$DemoDeviceRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DemoDeviceRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

