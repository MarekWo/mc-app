//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_uri.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactUri {
  /// Returns a new [ContactUri] instance.
  ContactUri({

    required  this.card,

    required  this.uri,
  });

      /// <public key:type:name>, the share card in the text of a message; null for a contact without a name
  @JsonKey(
    
    name: r'card',
    required: true,
    includeIfNull: true,
  )


  final String? card;



      /// meshcore://contact/add?name=...&public_key=...&type=..., for a QR code
  @JsonKey(
    
    name: r'uri',
    required: true,
    includeIfNull: false,
  )


  final String uri;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactUri &&
      other.card == card &&
      other.uri == uri;

    @override
    int get hashCode =>
        (card == null ? 0 : card.hashCode) +
        uri.hashCode;

  factory ContactUri.fromJson(Map<String, dynamic> json) => _$ContactUriFromJson(json);

  Map<String, dynamic> toJson() => _$ContactUriToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

