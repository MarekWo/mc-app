//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/cleanup_filters.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_settings_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupSettingsUpdate {
  /// Returns a new [CleanupSettingsUpdate] instance.
  CleanupSettingsUpdate({

     this.enabled,

     this.filters,

     this.hour,

     this.scope,
  });

  @JsonKey(
    
    name: r'enabled',
    required: false,
    includeIfNull: false,
  )


  final bool? enabled;



  @JsonKey(
    
    name: r'filters',
    required: false,
    includeIfNull: false,
  )


  final CleanupFilters? filters;



      /// When it runs, in the time zone of the server
          // minimum: 0
          // maximum: 23
  @JsonKey(
    
    name: r'hour',
    required: false,
    includeIfNull: false,
  )


  final int? hour;



      /// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
  @JsonKey(
    
    name: r'scope',
    required: false,
    includeIfNull: false,
  unknownEnumValue: CleanupSettingsUpdateScopeEnum.unknownDefaultOpenApi,
  )


  final CleanupSettingsUpdateScopeEnum? scope;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupSettingsUpdate &&
      other.enabled == enabled &&
      other.filters == filters &&
      other.hour == hour &&
      other.scope == scope;

    @override
    int get hashCode =>
        enabled.hashCode +
        filters.hashCode +
        hour.hashCode +
        scope.hashCode;

  factory CleanupSettingsUpdate.fromJson(Map<String, dynamic> json) => _$CleanupSettingsUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupSettingsUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
enum CleanupSettingsUpdateScopeEnum {
@JsonValue(r'device')
device(r'device'),
@JsonValue(r'cache')
cache(r'cache'),
@JsonValue(r'all')
all(r'all'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CleanupSettingsUpdateScopeEnum(this.value);

final String value;

@override
String toString() => value;
}


