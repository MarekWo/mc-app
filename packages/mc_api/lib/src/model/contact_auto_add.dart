//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact_auto_add_types.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_auto_add.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactAutoAdd {
  /// Returns a new [ContactAutoAdd] instance.
  ContactAutoAdd({

    required  this.hopLimit,

    required  this.overwriteOldest,

    required  this.supported,

    required  this.types,
  });

      /// Adverts from further away are not added; null: no limit, 0: direct neighbours only
          // minimum: 0
          // maximum: 63
  @JsonKey(
    
    name: r'hop_limit',
    required: true,
    includeIfNull: true,
  )


  final int? hopLimit;



      /// When the radio is full, a new contact replaces the oldest one
  @JsonKey(
    
    name: r'overwrite_oldest',
    required: true,
    includeIfNull: true,
  )


  final bool? overwriteOldest;



      /// False: the firmware has no auto-add config (before 1.18); the other fields are null then
  @JsonKey(
    
    name: r'supported',
    required: true,
    includeIfNull: false,
  )


  final bool supported;



  @JsonKey(
    
    name: r'types',
    required: true,
    includeIfNull: true,
  )


  final ContactAutoAddTypes? types;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactAutoAdd &&
      other.hopLimit == hopLimit &&
      other.overwriteOldest == overwriteOldest &&
      other.supported == supported &&
      other.types == types;

    @override
    int get hashCode =>
        (hopLimit == null ? 0 : hopLimit.hashCode) +
        (overwriteOldest == null ? 0 : overwriteOldest.hashCode) +
        supported.hashCode +
        (types == null ? 0 : types.hashCode);

  factory ContactAutoAdd.fromJson(Map<String, dynamic> json) => _$ContactAutoAddFromJson(json);

  Map<String, dynamic> toJson() => _$ContactAutoAddToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

