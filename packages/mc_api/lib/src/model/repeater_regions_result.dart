//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater_region.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_regions_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterRegionsResult {
  /// Returns a new [RepeaterRegionsResult] instance.
  RepeaterRegionsResult({

    required  this.defaultKnown,

    required  this.defaultScope,

    required  this.entries,

    required  this.truncated,
  });

      /// False: the second reply was lost
  @JsonKey(
    
    name: r'default_known',
    required: true,
    includeIfNull: false,
  )


  final bool defaultKnown;



      /// Null: none
  @JsonKey(
    
    name: r'default_scope',
    required: true,
    includeIfNull: true,
  )


  final String? defaultScope;



  @JsonKey(
    
    name: r'entries',
    required: true,
    includeIfNull: false,
  )


  final List<RepeaterRegion> entries;



      /// The tree is longer than the 160 bytes of the reply: the end is missing, the last name may be cut
  @JsonKey(
    
    name: r'truncated',
    required: true,
    includeIfNull: false,
  )


  final bool truncated;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterRegionsResult &&
      other.defaultKnown == defaultKnown &&
      other.defaultScope == defaultScope &&
      other.entries == entries &&
      other.truncated == truncated;

    @override
    int get hashCode =>
        defaultKnown.hashCode +
        (defaultScope == null ? 0 : defaultScope.hashCode) +
        entries.hashCode +
        truncated.hashCode;

  factory RepeaterRegionsResult.fromJson(Map<String, dynamic> json) => _$RepeaterRegionsResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterRegionsResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

