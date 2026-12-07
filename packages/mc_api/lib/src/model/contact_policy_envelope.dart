//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact_policy.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_policy_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactPolicyEnvelope {
  /// Returns a new [ContactPolicyEnvelope] instance.
  ContactPolicyEnvelope({

    required  this.policy,
  });

  @JsonKey(
    
    name: r'policy',
    required: true,
    includeIfNull: false,
  )


  final ContactPolicy policy;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactPolicyEnvelope &&
      other.policy == policy;

    @override
    int get hashCode =>
        policy.hashCode;

  factory ContactPolicyEnvelope.fromJson(Map<String, dynamic> json) => _$ContactPolicyEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$ContactPolicyEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

