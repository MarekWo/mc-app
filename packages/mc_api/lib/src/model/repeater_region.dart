//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_region.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterRegion {
  /// Returns a new [RepeaterRegion] instance.
  RepeaterRegion({

    required  this.depth,

    required  this.floodAllowed,

    required  this.isHome,

    required  this.isRoot,

    required  this.name,

    required  this.parent,
  });

  @JsonKey(
    
    name: r'depth',
    required: true,
    includeIfNull: false,
  )


  final int depth;



  @JsonKey(
    
    name: r'flood_allowed',
    required: true,
    includeIfNull: false,
  )


  final bool floodAllowed;



  @JsonKey(
    
    name: r'is_home',
    required: true,
    includeIfNull: false,
  )


  final bool isHome;



  @JsonKey(
    
    name: r'is_root',
    required: true,
    includeIfNull: false,
  )


  final bool isRoot;



      /// * is the root
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'parent',
    required: true,
    includeIfNull: true,
  )


  final String? parent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterRegion &&
      other.depth == depth &&
      other.floodAllowed == floodAllowed &&
      other.isHome == isHome &&
      other.isRoot == isRoot &&
      other.name == name &&
      other.parent == parent;

    @override
    int get hashCode =>
        depth.hashCode +
        floodAllowed.hashCode +
        isHome.hashCode +
        isRoot.hashCode +
        name.hashCode +
        (parent == null ? 0 : parent.hashCode);

  factory RepeaterRegion.fromJson(Map<String, dynamic> json) => _$RepeaterRegionFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterRegionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

