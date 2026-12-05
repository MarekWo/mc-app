//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'region_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RegionCreate {
  /// Returns a new [RegionCreate] instance.
  RegionCreate({

    required  this.name,
  });

      /// At most 30 bytes: letters, digits, -, $, #, _ and any non-ASCII character
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RegionCreate &&
      other.name == name;

    @override
    int get hashCode =>
        name.hashCode;

  factory RegionCreate.fromJson(Map<String, dynamic> json) => _$RegionCreateFromJson(json);

  Map<String, dynamic> toJson() => _$RegionCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

