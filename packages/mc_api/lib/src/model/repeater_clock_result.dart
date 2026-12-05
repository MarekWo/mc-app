//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_clock_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterClockResult {
  /// Returns a new [RepeaterClockResult] instance.
  RepeaterClockResult({

    required  this.offset,

    required  this.repeaterTime,

    required  this.serverTime,
  });

      /// Seconds the repeater is ahead, the way back included
  @JsonKey(
    
    name: r'offset',
    required: true,
    includeIfNull: false,
  )


  final int offset;



      /// Unix seconds
  @JsonKey(
    
    name: r'repeater_time',
    required: true,
    includeIfNull: false,
  )


  final int repeaterTime;



      /// Unix seconds, when the answer came
  @JsonKey(
    
    name: r'server_time',
    required: true,
    includeIfNull: false,
  )


  final int serverTime;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterClockResult &&
      other.offset == offset &&
      other.repeaterTime == repeaterTime &&
      other.serverTime == serverTime;

    @override
    int get hashCode =>
        offset.hashCode +
        repeaterTime.hashCode +
        serverTime.hashCode;

  factory RepeaterClockResult.fromJson(Map<String, dynamic> json) => _$RepeaterClockResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterClockResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

