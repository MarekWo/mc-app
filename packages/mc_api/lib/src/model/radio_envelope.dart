//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/radio.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioEnvelope {
  /// Returns a new [RadioEnvelope] instance.
  RadioEnvelope({

    required  this.device,
  });

  @JsonKey(
    
    name: r'device',
    required: true,
    includeIfNull: false,
  )


  final Radio device;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioEnvelope &&
      other.device == device;

    @override
    int get hashCode =>
        device.hashCode;

  factory RadioEnvelope.fromJson(Map<String, dynamic> json) => _$RadioEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$RadioEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

