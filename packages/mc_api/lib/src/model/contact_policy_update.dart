//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact_policy_update_auto_add.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_policy_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactPolicyUpdate {
  /// Returns a new [ContactPolicyUpdate] instance.
  ContactPolicyUpdate({

     this.autoAdd,

     this.autoIgnoreNewAdverts,

     this.manualApproval,
  });

  @JsonKey(
    
    name: r'auto_add',
    required: false,
    includeIfNull: false,
  )


  final ContactPolicyUpdateAutoAdd? autoAdd;



  @JsonKey(
    
    name: r'auto_ignore_new_adverts',
    required: false,
    includeIfNull: false,
  )


  final bool? autoIgnoreNewAdverts;



  @JsonKey(
    
    name: r'manual_approval',
    required: false,
    includeIfNull: false,
  )


  final bool? manualApproval;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactPolicyUpdate &&
      other.autoAdd == autoAdd &&
      other.autoIgnoreNewAdverts == autoIgnoreNewAdverts &&
      other.manualApproval == manualApproval;

    @override
    int get hashCode =>
        autoAdd.hashCode +
        autoIgnoreNewAdverts.hashCode +
        manualApproval.hashCode;

  factory ContactPolicyUpdate.fromJson(Map<String, dynamic> json) => _$ContactPolicyUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ContactPolicyUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

