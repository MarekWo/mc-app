//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater_setting_written.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_settings_write_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSettingsWriteResult {
  /// Returns a new [RepeaterSettingsWriteResult] instance.
  RepeaterSettingsWriteResult({

    required  this.fields,

    required  this.roomPassword,

    required  this.savedPassword,

    required  this.warning,
  });

  @JsonKey(
    
    name: r'fields',
    required: true,
    includeIfNull: false,
  )


  final Map<String, RepeaterSettingWritten> fields;



      /// A room's own saved password, when it is the one in use
  @JsonKey(
    
    name: r'room_password',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RepeaterSettingsWriteResultRoomPasswordEnum.unknownDefaultOpenApi,
  )


  final RepeaterSettingsWriteResultRoomPasswordEnum? roomPassword;



      /// A saved password follows a changed admin password
  @JsonKey(
    
    name: r'saved_password',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RepeaterSettingsWriteResultSavedPasswordEnum.unknownDefaultOpenApi,
  )


  final RepeaterSettingsWriteResultSavedPasswordEnum? savedPassword;



      /// room_password not_stored: auto-login was (or could not be) switched off
  @JsonKey(
    
    name: r'warning',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RepeaterSettingsWriteResultWarningEnum.unknownDefaultOpenApi,
  )


  final RepeaterSettingsWriteResultWarningEnum? warning;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSettingsWriteResult &&
      other.fields == fields &&
      other.roomPassword == roomPassword &&
      other.savedPassword == savedPassword &&
      other.warning == warning;

    @override
    int get hashCode =>
        fields.hashCode +
        (roomPassword == null ? 0 : roomPassword.hashCode) +
        (savedPassword == null ? 0 : savedPassword.hashCode) +
        (warning == null ? 0 : warning.hashCode);

  factory RepeaterSettingsWriteResult.fromJson(Map<String, dynamic> json) => _$RepeaterSettingsWriteResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSettingsWriteResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// A room's own saved password, when it is the one in use
enum RepeaterSettingsWriteResultRoomPasswordEnum {
@JsonValue(r'updated')
updated(r'updated'),
@JsonValue(r'not_stored')
notStored(r'not_stored'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterSettingsWriteResultRoomPasswordEnum(this.value);

final String value;

@override
String toString() => value;
}


/// A saved password follows a changed admin password
enum RepeaterSettingsWriteResultSavedPasswordEnum {
@JsonValue(r'updated')
updated(r'updated'),
@JsonValue(r'not_stored')
notStored(r'not_stored'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterSettingsWriteResultSavedPasswordEnum(this.value);

final String value;

@override
String toString() => value;
}


/// room_password not_stored: auto-login was (or could not be) switched off
enum RepeaterSettingsWriteResultWarningEnum {
@JsonValue(r'auto_login_off')
autoLoginOff(r'auto_login_off'),
@JsonValue(r'auto_login_left_on')
autoLoginLeftOn(r'auto_login_left_on'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterSettingsWriteResultWarningEnum(this.value);

final String value;

@override
String toString() => value;
}


