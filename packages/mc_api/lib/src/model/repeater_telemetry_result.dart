//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_telemetry_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterTelemetryResult {
  /// Returns a new [RepeaterTelemetryResult] instance.
  RepeaterTelemetryResult({

    required  this.lpp,
  });

  @JsonKey(
    
    name: r'lpp',
    required: true,
    includeIfNull: false,
  )


  final List<Map<String, Object?>> lpp;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterTelemetryResult &&
      other.lpp == lpp;

    @override
    int get hashCode =>
        lpp.hashCode;

  factory RepeaterTelemetryResult.fromJson(Map<String, dynamic> json) => _$RepeaterTelemetryResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterTelemetryResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

