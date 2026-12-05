//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_neighbour_remove_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterNeighbourRemoveResult {
  /// Returns a new [RepeaterNeighbourRemoveResult] instance.
  RepeaterNeighbourRemoveResult({

    required  this.all,

    required  this.message,

    required  this.outcome,
  });

  @JsonKey(
    
    name: r'all',
    required: true,
    includeIfNull: false,
  )


  final bool all;



      /// What the node said, for people
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: true,
  )


  final String? message;



      /// By the reply; nothing is read back. unsupported: the node does not know the command; failed: a reply that means nothing known
  @JsonKey(
    
    name: r'outcome',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterNeighbourRemoveResultOutcomeEnum.unknownDefaultOpenApi,
  )


  final RepeaterNeighbourRemoveResultOutcomeEnum outcome;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterNeighbourRemoveResult &&
      other.all == all &&
      other.message == message &&
      other.outcome == outcome;

    @override
    int get hashCode =>
        all.hashCode +
        (message == null ? 0 : message.hashCode) +
        outcome.hashCode;

  factory RepeaterNeighbourRemoveResult.fromJson(Map<String, dynamic> json) => _$RepeaterNeighbourRemoveResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterNeighbourRemoveResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// By the reply; nothing is read back. unsupported: the node does not know the command; failed: a reply that means nothing known
enum RepeaterNeighbourRemoveResultOutcomeEnum {
@JsonValue(r'applied')
applied(r'applied'),
@JsonValue(r'refused')
refused(r'refused'),
@JsonValue(r'unsupported')
unsupported(r'unsupported'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterNeighbourRemoveResultOutcomeEnum(this.value);

final String value;

@override
String toString() => value;
}


