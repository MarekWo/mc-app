//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'default_region.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DefaultRegion {
  /// Returns a new [DefaultRegion] instance.
  DefaultRegion({

    required  this.id,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final int id;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DefaultRegion &&
      other.id == id;

    @override
    int get hashCode =>
        id.hashCode;

  factory DefaultRegion.fromJson(Map<String, dynamic> json) => _$DefaultRegionFromJson(json);

  Map<String, dynamic> toJson() => _$DefaultRegionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

