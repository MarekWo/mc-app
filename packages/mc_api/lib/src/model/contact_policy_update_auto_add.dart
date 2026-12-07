//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact_policy_update_auto_add_types.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_policy_update_auto_add.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactPolicyUpdateAutoAdd {
  /// Returns a new [ContactPolicyUpdateAutoAdd] instance.
  ContactPolicyUpdateAutoAdd({

     this.hopLimit,

     this.overwriteOldest,

     this.types,
  });

      /// null: no limit
          // minimum: 0
          // maximum: 63
  @JsonKey(
    
    name: r'hop_limit',
    required: false,
    includeIfNull: false,
  )


  final int? hopLimit;



  @JsonKey(
    
    name: r'overwrite_oldest',
    required: false,
    includeIfNull: false,
  )


  final bool? overwriteOldest;



  @JsonKey(
    
    name: r'types',
    required: false,
    includeIfNull: false,
  )


  final ContactPolicyUpdateAutoAddTypes? types;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactPolicyUpdateAutoAdd &&
      other.hopLimit == hopLimit &&
      other.overwriteOldest == overwriteOldest &&
      other.types == types;

    @override
    int get hashCode =>
        (hopLimit == null ? 0 : hopLimit.hashCode) +
        overwriteOldest.hashCode +
        types.hashCode;

  factory ContactPolicyUpdateAutoAdd.fromJson(Map<String, dynamic> json) => _$ContactPolicyUpdateAutoAddFromJson(json);

  Map<String, dynamic> toJson() => _$ContactPolicyUpdateAutoAddToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

