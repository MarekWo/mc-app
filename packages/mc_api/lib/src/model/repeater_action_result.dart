//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_action_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterActionResult {
  /// Returns a new [RepeaterActionResult] instance.
  RepeaterActionResult({

    required  this.action,

    required  this.message,

    required  this.outcome,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  )


  final String action;



      /// What the node said, for people
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: true,
  )


  final String? message;



      /// sent: reboot and poweroff are not answered
  @JsonKey(
    
    name: r'outcome',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterActionResultOutcomeEnum.unknownDefaultOpenApi,
  )


  final RepeaterActionResultOutcomeEnum outcome;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterActionResult &&
      other.action == action &&
      other.message == message &&
      other.outcome == outcome;

    @override
    int get hashCode =>
        action.hashCode +
        (message == null ? 0 : message.hashCode) +
        outcome.hashCode;

  factory RepeaterActionResult.fromJson(Map<String, dynamic> json) => _$RepeaterActionResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterActionResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// sent: reboot and poweroff are not answered
enum RepeaterActionResultOutcomeEnum {
@JsonValue(r'applied')
applied(r'applied'),
@JsonValue(r'refused')
refused(r'refused'),
@JsonValue(r'unsupported')
unsupported(r'unsupported'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'sent')
sent(r'sent'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterActionResultOutcomeEnum(this.value);

final String value;

@override
String toString() => value;
}


