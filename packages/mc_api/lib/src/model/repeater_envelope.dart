//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterEnvelope {
  /// Returns a new [RepeaterEnvelope] instance.
  RepeaterEnvelope({

    required  this.repeater,
  });

  @JsonKey(
    
    name: r'repeater',
    required: true,
    includeIfNull: false,
  )


  final Repeater repeater;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterEnvelope &&
      other.repeater == repeater;

    @override
    int get hashCode =>
        repeater.hashCode;

  factory RepeaterEnvelope.fromJson(Map<String, dynamic> json) => _$RepeaterEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

