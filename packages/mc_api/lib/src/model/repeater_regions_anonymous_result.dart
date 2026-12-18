//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_regions_anonymous_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterRegionsAnonymousResult {
  /// Returns a new [RepeaterRegionsAnonymousResult] instance.
  RepeaterRegionsAnonymousResult({

    required  this.regions,

    required  this.repeaterTime,
  });

      /// Names of the regions the node forwards flood for, in its order, without #; * when the wildcard allows flood. Flat: no hierarchy, no deny flags, no home or default marker; names that do not fit in one reply are left out by the node without saying so
  @JsonKey(
    
    name: r'regions',
    required: true,
    includeIfNull: false,
  )


  final List<String> regions;



      /// The node's clock, unix seconds
  @JsonKey(
    
    name: r'repeater_time',
    required: true,
    includeIfNull: false,
  )


  final int repeaterTime;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterRegionsAnonymousResult &&
      other.regions == regions &&
      other.repeaterTime == repeaterTime;

    @override
    int get hashCode =>
        regions.hashCode +
        repeaterTime.hashCode;

  factory RepeaterRegionsAnonymousResult.fromJson(Map<String, dynamic> json) => _$RepeaterRegionsAnonymousResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterRegionsAnonymousResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

