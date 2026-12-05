//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blocked_contact.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlockedContact {
  /// Returns a new [BlockedContact] instance.
  BlockedContact({

    required  this.name,

    required  this.publicKey,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BlockedContact &&
      other.name == name &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        name.hashCode +
        publicKey.hashCode;

  factory BlockedContact.fromJson(Map<String, dynamic> json) => _$BlockedContactFromJson(json);

  Map<String, dynamic> toJson() => _$BlockedContactToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

