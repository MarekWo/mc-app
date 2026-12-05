//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactList {
  /// Returns a new [ContactList] instance.
  ContactList({

    required  this.contacts,

    required  this.hasMore,
  });

  @JsonKey(
    
    name: r'contacts',
    required: true,
    includeIfNull: false,
  )


  final List<Contact> contacts;



      /// More follow after the last key (with limit)
  @JsonKey(
    
    name: r'has_more',
    required: true,
    includeIfNull: false,
  )


  final bool hasMore;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactList &&
      other.contacts == contacts &&
      other.hasMore == hasMore;

    @override
    int get hashCode =>
        contacts.hashCode +
        hasMore.hashCode;

  factory ContactList.fromJson(Map<String, dynamic> json) => _$ContactListFromJson(json);

  Map<String, dynamic> toJson() => _$ContactListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

