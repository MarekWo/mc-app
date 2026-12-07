//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_policy_update_auto_add_types.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactPolicyUpdateAutoAddTypes {
  /// Returns a new [ContactPolicyUpdateAutoAddTypes] instance.
  ContactPolicyUpdateAutoAddTypes({

     this.chat,

     this.repeater,

     this.room,

     this.sensor,
  });

  @JsonKey(
    
    name: r'chat',
    required: false,
    includeIfNull: false,
  )


  final bool? chat;



  @JsonKey(
    
    name: r'repeater',
    required: false,
    includeIfNull: false,
  )


  final bool? repeater;



  @JsonKey(
    
    name: r'room',
    required: false,
    includeIfNull: false,
  )


  final bool? room;



  @JsonKey(
    
    name: r'sensor',
    required: false,
    includeIfNull: false,
  )


  final bool? sensor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactPolicyUpdateAutoAddTypes &&
      other.chat == chat &&
      other.repeater == repeater &&
      other.room == room &&
      other.sensor == sensor;

    @override
    int get hashCode =>
        chat.hashCode +
        repeater.hashCode +
        room.hashCode +
        sensor.hashCode;

  factory ContactPolicyUpdateAutoAddTypes.fromJson(Map<String, dynamic> json) => _$ContactPolicyUpdateAutoAddTypesFromJson(json);

  Map<String, dynamic> toJson() => _$ContactPolicyUpdateAutoAddTypesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

