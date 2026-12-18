//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/settings_update_contacts.dart';
import 'package:mc_api/src/model/settings_update_dm_retry.dart';
import 'package:mc_api/src/model/settings_update_channel_resend.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsUpdate {
  /// Returns a new [SettingsUpdate] instance.
  SettingsUpdate({

     this.channelResend,

     this.contacts,

     this.dmRetry,
  });

  @JsonKey(
    
    name: r'channel_resend',
    required: false,
    includeIfNull: false,
  )


  final SettingsUpdateChannelResend? channelResend;



  @JsonKey(
    
    name: r'contacts',
    required: false,
    includeIfNull: false,
  )


  final SettingsUpdateContacts? contacts;



  @JsonKey(
    
    name: r'dm_retry',
    required: false,
    includeIfNull: false,
  )


  final SettingsUpdateDmRetry? dmRetry;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SettingsUpdate &&
      other.channelResend == channelResend &&
      other.contacts == contacts &&
      other.dmRetry == dmRetry;

    @override
    int get hashCode =>
        channelResend.hashCode +
        contacts.hashCode +
        dmRetry.hashCode;

  factory SettingsUpdate.fromJson(Map<String, dynamic> json) => _$SettingsUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

