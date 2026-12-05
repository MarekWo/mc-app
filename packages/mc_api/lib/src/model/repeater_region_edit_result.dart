//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_region_edit_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterRegionEditResult {
  /// Returns a new [RepeaterRegionEditResult] instance.
  RepeaterRegionEditResult({

    required  this.action,

    required  this.floodRestored,

    required  this.message,

    required  this.name,

    required  this.outcome,

    required  this.parent,

    required  this.unsaved,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  )


  final String action;



      /// move of a region that denies flood: the firmware allows it again; whether that was undone
  @JsonKey(
    
    name: r'flood_restored',
    required: true,
    includeIfNull: true,
  )


  final bool? floodRestored;



      /// What the node said, for people
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: true,
  )


  final String? message;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



      /// By the reply; nothing is read back. unsupported: the node does not know the command; failed: a reply that means nothing known
  @JsonKey(
    
    name: r'outcome',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterRegionEditResultOutcomeEnum.unknownDefaultOpenApi,
  )


  final RepeaterRegionEditResultOutcomeEnum outcome;



  @JsonKey(
    
    name: r'parent',
    required: true,
    includeIfNull: true,
  )


  final String? parent;



      /// In memory only: save keeps it over a reboot (the default scope is saved at once)
  @JsonKey(
    
    name: r'unsaved',
    required: true,
    includeIfNull: false,
  )


  final bool unsaved;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterRegionEditResult &&
      other.action == action &&
      other.floodRestored == floodRestored &&
      other.message == message &&
      other.name == name &&
      other.outcome == outcome &&
      other.parent == parent &&
      other.unsaved == unsaved;

    @override
    int get hashCode =>
        action.hashCode +
        (floodRestored == null ? 0 : floodRestored.hashCode) +
        (message == null ? 0 : message.hashCode) +
        (name == null ? 0 : name.hashCode) +
        outcome.hashCode +
        (parent == null ? 0 : parent.hashCode) +
        unsaved.hashCode;

  factory RepeaterRegionEditResult.fromJson(Map<String, dynamic> json) => _$RepeaterRegionEditResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterRegionEditResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// By the reply; nothing is read back. unsupported: the node does not know the command; failed: a reply that means nothing known
enum RepeaterRegionEditResultOutcomeEnum {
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

const RepeaterRegionEditResultOutcomeEnum(this.value);

final String value;

@override
String toString() => value;
}


