//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/blocked_name.dart';
import 'package:mc_api/src/model/blocked_contact.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blocklist.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Blocklist {
  /// Returns a new [Blocklist] instance.
  Blocklist({

    required  this.contacts,

    required  this.names,
  });

      /// Blocked contacts (PATCH /contacts/{public_key}); channel messages under their names are hidden too
  @JsonKey(
    
    name: r'contacts',
    required: true,
    includeIfNull: false,
  )


  final List<BlockedContact> contacts;



      /// Sender names, blocked as such
  @JsonKey(
    
    name: r'names',
    required: true,
    includeIfNull: false,
  )


  final List<BlockedName> names;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Blocklist &&
      other.contacts == contacts &&
      other.names == names;

    @override
    int get hashCode =>
        contacts.hashCode +
        names.hashCode;

  factory Blocklist.fromJson(Map<String, dynamic> json) => _$BlocklistFromJson(json);

  Map<String, dynamic> toJson() => _$BlocklistToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

