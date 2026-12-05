//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'error_error.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ErrorError {
  /// Returns a new [ErrorError] instance.
  ErrorError({

     this.channel,

    required  this.code,

    required  this.message,

     this.requiredRole,

     this.stored,
  });

      /// On a 409 channel_exists: the id of the channel that is there
  @JsonKey(
    
    name: r'channel',
    required: false,
    includeIfNull: false,
  )


  final String? channel;



      /// Stable machine-readable code, snake_case
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



      /// Human-readable, may change
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;



      /// On a 403 from the role check
  @JsonKey(
    
    name: r'required_role',
    required: false,
    includeIfNull: false,
  unknownEnumValue: ErrorErrorRequiredRoleEnum.unknownDefaultOpenApi,
  )


  final ErrorErrorRequiredRoleEnum? requiredRole;



      /// On an error of PATCH /contacts/{public_key}: true when the switches are stored and only the radio failed
  @JsonKey(
    
    name: r'stored',
    required: false,
    includeIfNull: false,
  )


  final bool? stored;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ErrorError &&
      other.channel == channel &&
      other.code == code &&
      other.message == message &&
      other.requiredRole == requiredRole &&
      other.stored == stored;

    @override
    int get hashCode =>
        channel.hashCode +
        code.hashCode +
        message.hashCode +
        requiredRole.hashCode +
        stored.hashCode;

  factory ErrorError.fromJson(Map<String, dynamic> json) => _$ErrorErrorFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorErrorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// On a 403 from the role check
enum ErrorErrorRequiredRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ErrorErrorRequiredRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


