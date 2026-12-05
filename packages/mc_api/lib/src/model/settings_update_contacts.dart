//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_update_contacts.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsUpdateContacts {
  /// Returns a new [SettingsUpdateContacts] instance.
  SettingsUpdateContacts({

     this.autoIgnoreNewAdverts,

     this.manualApproval,
  });

      /// With manual approval: adverts of unknown nodes are marked ignored, none waits
  @JsonKey(
    
    name: r'auto_ignore_new_adverts',
    required: false,
    includeIfNull: false,
  )


  final bool? autoIgnoreNewAdverts;



      /// New contacts wait for approval (GET /contacts/pending). Kept by the radio as well, so changing it needs the radio. After a 504 (the radio may have taken it) the old value is shown until the radio is read again, then what it has
  @JsonKey(
    
    name: r'manual_approval',
    required: false,
    includeIfNull: false,
  )


  final bool? manualApproval;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SettingsUpdateContacts &&
      other.autoIgnoreNewAdverts == autoIgnoreNewAdverts &&
      other.manualApproval == manualApproval;

    @override
    int get hashCode =>
        autoIgnoreNewAdverts.hashCode +
        manualApproval.hashCode;

  factory SettingsUpdateContacts.fromJson(Map<String, dynamic> json) => _$SettingsUpdateContactsFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsUpdateContactsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

