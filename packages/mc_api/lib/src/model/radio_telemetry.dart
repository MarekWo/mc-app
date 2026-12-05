//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_telemetry.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioTelemetry {
  /// Returns a new [RadioTelemetry] instance.
  RadioTelemetry({

    required  this.base_,

    required  this.environment,

    required  this.location,
  });

  @JsonKey(
    
    name: r'base',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RadioTelemetryBase_Enum.unknownDefaultOpenApi,
  )


  final RadioTelemetryBase_Enum? base_;



  @JsonKey(
    
    name: r'environment',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RadioTelemetryEnvironmentEnum.unknownDefaultOpenApi,
  )


  final RadioTelemetryEnvironmentEnum? environment;



  @JsonKey(
    
    name: r'location',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RadioTelemetryLocationEnum.unknownDefaultOpenApi,
  )


  final RadioTelemetryLocationEnum? location;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioTelemetry &&
      other.base_ == base_ &&
      other.environment == environment &&
      other.location == location;

    @override
    int get hashCode =>
        (base_ == null ? 0 : base_.hashCode) +
        (environment == null ? 0 : environment.hashCode) +
        (location == null ? 0 : location.hashCode);

  factory RadioTelemetry.fromJson(Map<String, dynamic> json) => _$RadioTelemetryFromJson(json);

  Map<String, dynamic> toJson() => _$RadioTelemetryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RadioTelemetryBase_Enum {
@JsonValue(r'nobody')
nobody(r'nobody'),
@JsonValue(r'contacts')
contacts(r'contacts'),
@JsonValue(r'everyone')
everyone(r'everyone'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RadioTelemetryBase_Enum(this.value);

final String value;

@override
String toString() => value;
}


enum RadioTelemetryEnvironmentEnum {
@JsonValue(r'nobody')
nobody(r'nobody'),
@JsonValue(r'contacts')
contacts(r'contacts'),
@JsonValue(r'everyone')
everyone(r'everyone'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RadioTelemetryEnvironmentEnum(this.value);

final String value;

@override
String toString() => value;
}


enum RadioTelemetryLocationEnum {
@JsonValue(r'nobody')
nobody(r'nobody'),
@JsonValue(r'contacts')
contacts(r'contacts'),
@JsonValue(r'everyone')
everyone(r'everyone'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RadioTelemetryLocationEnum(this.value);

final String value;

@override
String toString() => value;
}


