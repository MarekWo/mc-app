//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater_neighbour.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_neighbours_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterNeighboursResult {
  /// Returns a new [RepeaterNeighboursResult] instance.
  RepeaterNeighboursResult({

    required  this.fetched,

    required  this.neighbours,

    required  this.total,
  });

      /// What was read: fewer when answers were lost
  @JsonKey(
    
    name: r'fetched',
    required: true,
    includeIfNull: false,
  )


  final int fetched;



  @JsonKey(
    
    name: r'neighbours',
    required: true,
    includeIfNull: false,
  )


  final List<RepeaterNeighbour> neighbours;



      /// What the repeater has
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterNeighboursResult &&
      other.fetched == fetched &&
      other.neighbours == neighbours &&
      other.total == total;

    @override
    int get hashCode =>
        fetched.hashCode +
        neighbours.hashCode +
        total.hashCode;

  factory RepeaterNeighboursResult.fromJson(Map<String, dynamic> json) => _$RepeaterNeighboursResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterNeighboursResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

