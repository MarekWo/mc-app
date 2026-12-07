//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact_auto_add.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_policy.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactPolicy {
  /// Returns a new [ContactPolicy] instance.
  ContactPolicy({

    required  this.autoAdd,

    required  this.autoIgnoreNewAdverts,

    required  this.manualApproval,
  });

      /// The auto-add config of the firmware (the operation device.autoadd); null: the radio is not connected or did not answer
  @JsonKey(
    
    name: r'auto_add',
    required: true,
    includeIfNull: true,
  )


  final ContactAutoAdd? autoAdd;



      /// With manual approval: adverts of unknown nodes are marked ignored, none waits. Stored here. Same as PATCH /settings contacts.auto_ignore_new_adverts
  @JsonKey(
    
    name: r'auto_ignore_new_adverts',
    required: true,
    includeIfNull: false,
  )


  final bool autoIgnoreNewAdverts;



      /// New contacts wait for approval (GET /contacts/pending). The value of the radio when it answered, else the stored one. Same as PATCH /settings contacts.manual_approval
  @JsonKey(
    
    name: r'manual_approval',
    required: true,
    includeIfNull: false,
  )


  final bool manualApproval;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactPolicy &&
      other.autoAdd == autoAdd &&
      other.autoIgnoreNewAdverts == autoIgnoreNewAdverts &&
      other.manualApproval == manualApproval;

    @override
    int get hashCode =>
        (autoAdd == null ? 0 : autoAdd.hashCode) +
        autoIgnoreNewAdverts.hashCode +
        manualApproval.hashCode;

  factory ContactPolicy.fromJson(Map<String, dynamic> json) => _$ContactPolicyFromJson(json);

  Map<String, dynamic> toJson() => _$ContactPolicyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

