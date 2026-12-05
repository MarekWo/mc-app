//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/region.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'region_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegionResult {
  /// Returns a new [RegionResult] instance.
  RegionResult({

    required  this.regions,

    required  this.warning,
  });

      /// As they are now, by name
  @JsonKey(
    
    name: r'regions',
    required: true,
    includeIfNull: false,
  )


  final List<Region> regions;



      /// Human-readable: the change is stored here, but the radio did not take it (not connected, refused, no answer)
  @JsonKey(
    
    name: r'warning',
    required: true,
    includeIfNull: true,
  )


  final String? warning;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RegionResult &&
      other.regions == regions &&
      other.warning == warning;

    @override
    int get hashCode =>
        regions.hashCode +
        (warning == null ? 0 : warning.hashCode);

  factory RegionResult.fromJson(Map<String, dynamic> json) => _$RegionResultFromJson(json);

  Map<String, dynamic> toJson() => _$RegionResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

