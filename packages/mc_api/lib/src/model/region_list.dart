//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/region.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'region_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegionList {
  /// Returns a new [RegionList] instance.
  RegionList({

    required  this.regions,
  });

      /// By name
  @JsonKey(
    
    name: r'regions',
    required: true,
    includeIfNull: false,
  )


  final List<Region> regions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RegionList &&
      other.regions == regions;

    @override
    int get hashCode =>
        regions.hashCode;

  factory RegionList.fromJson(Map<String, dynamic> json) => _$RegionListFromJson(json);

  Map<String, dynamic> toJson() => _$RegionListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

