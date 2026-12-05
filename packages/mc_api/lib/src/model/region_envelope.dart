//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/region.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'region_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegionEnvelope {
  /// Returns a new [RegionEnvelope] instance.
  RegionEnvelope({

    required  this.region,
  });

  @JsonKey(
    
    name: r'region',
    required: true,
    includeIfNull: false,
  )


  final Region region;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RegionEnvelope &&
      other.region == region;

    @override
    int get hashCode =>
        region.hashCode;

  factory RegionEnvelope.fromJson(Map<String, dynamic> json) => _$RegionEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$RegionEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

