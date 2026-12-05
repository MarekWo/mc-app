//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_deleted.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactDeleted {
  /// Returns a new [ContactDeleted] instance.
  ContactDeleted({

    required  this.contact,

    required  this.deleted,

    required  this.scope,
  });

      /// What is left of it here
  @JsonKey(
    
    name: r'contact',
    required: true,
    includeIfNull: true,
  )


  final Contact? contact;



      /// The public key
  @JsonKey(
    
    name: r'deleted',
    required: true,
    includeIfNull: false,
  )


  final String deleted;



  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  )


  final String scope;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactDeleted &&
      other.contact == contact &&
      other.deleted == deleted &&
      other.scope == scope;

    @override
    int get hashCode =>
        (contact == null ? 0 : contact.hashCode) +
        deleted.hashCode +
        scope.hashCode;

  factory ContactDeleted.fromJson(Map<String, dynamic> json) => _$ContactDeletedFromJson(json);

  Map<String, dynamic> toJson() => _$ContactDeletedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

