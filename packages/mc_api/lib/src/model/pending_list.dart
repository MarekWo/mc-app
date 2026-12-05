//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/pending_contact.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pending_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PendingList {
  /// Returns a new [PendingList] instance.
  PendingList({

    required  this.contacts,
  });

      /// At most 500, the newest adverts first
  @JsonKey(
    
    name: r'contacts',
    required: true,
    includeIfNull: false,
  )


  final List<PendingContact> contacts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PendingList &&
      other.contacts == contacts;

    @override
    int get hashCode =>
        contacts.hashCode;

  factory PendingList.fromJson(Map<String, dynamic> json) => _$PendingListFromJson(json);

  Map<String, dynamic> toJson() => _$PendingListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

