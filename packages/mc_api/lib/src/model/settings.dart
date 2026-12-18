//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/settings_dm_retry.dart';
import 'package:mc_api/src/model/settings_channel_resend.dart';
import 'package:mc_api/src/model/settings_contacts.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Settings {
  /// Returns a new [Settings] instance.
  Settings({

     this.channelResend,

    required  this.contacts,

    required  this.dmRetry,
  });

  @JsonKey(
    
    name: r'channel_resend',
    required: false,
    includeIfNull: false,
  )


  final SettingsChannelResend? channelResend;



  @JsonKey(
    
    name: r'contacts',
    required: true,
    includeIfNull: false,
  )


  final SettingsContacts contacts;



  @JsonKey(
    
    name: r'dm_retry',
    required: true,
    includeIfNull: false,
  )


  final SettingsDmRetry dmRetry;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Settings &&
      other.channelResend == channelResend &&
      other.contacts == contacts &&
      other.dmRetry == dmRetry;

    @override
    int get hashCode =>
        channelResend.hashCode +
        contacts.hashCode +
        dmRetry.hashCode;

  factory Settings.fromJson(Map<String, dynamic> json) => _$SettingsFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

