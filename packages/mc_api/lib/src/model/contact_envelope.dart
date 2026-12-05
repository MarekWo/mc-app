//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactEnvelope {
  /// Returns a new [ContactEnvelope] instance.
  ContactEnvelope({

    required  this.contact,
  });

  @JsonKey(
    
    name: r'contact',
    required: true,
    includeIfNull: false,
  )


  final Contact contact;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactEnvelope &&
      other.contact == contact;

    @override
    int get hashCode =>
        contact.hashCode;

  factory ContactEnvelope.fromJson(Map<String, dynamic> json) => _$ContactEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$ContactEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

