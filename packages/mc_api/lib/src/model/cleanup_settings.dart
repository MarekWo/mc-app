//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/cleanup_filters.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupSettings {
  /// Returns a new [CleanupSettings] instance.
  CleanupSettings({

    required  this.enabled,

    required  this.filters,

    required  this.hour,

    required  this.paused,

    required  this.scope,

    required  this.timezone,
  });

  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



  @JsonKey(
    
    name: r'filters',
    required: true,
    includeIfNull: false,
  )


  final CleanupFilters filters;



      /// When it runs, in the time zone of the server
          // minimum: 0
          // maximum: 23
  @JsonKey(
    
    name: r'hour',
    required: true,
    includeIfNull: false,
  )


  final int hour;



      /// It was on, and the upgrade to 3.0 switched it off: its old settings cannot be carried over safely. Sending enabled clears it
  @JsonKey(
    
    name: r'paused',
    required: true,
    includeIfNull: false,
  )


  final bool paused;



      /// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CleanupSettingsScopeEnum.unknownDefaultOpenApi,
  )


  final CleanupSettingsScopeEnum scope;



      /// Of the server, e.g. Europe/Warsaw
  @JsonKey(
    
    name: r'timezone',
    required: true,
    includeIfNull: false,
  )


  final String timezone;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupSettings &&
      other.enabled == enabled &&
      other.filters == filters &&
      other.hour == hour &&
      other.paused == paused &&
      other.scope == scope &&
      other.timezone == timezone;

    @override
    int get hashCode =>
        enabled.hashCode +
        filters.hashCode +
        hour.hashCode +
        paused.hashCode +
        scope.hashCode +
        timezone.hashCode;

  factory CleanupSettings.fromJson(Map<String, dynamic> json) => _$CleanupSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
enum CleanupSettingsScopeEnum {
@JsonValue(r'device')
device(r'device'),
@JsonValue(r'cache')
cache(r'cache'),
@JsonValue(r'all')
all(r'all'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CleanupSettingsScopeEnum(this.value);

final String value;

@override
String toString() => value;
}


