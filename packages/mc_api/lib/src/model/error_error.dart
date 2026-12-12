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

     this.field,

    required  this.message,

     this.reason,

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



      /// Revision 10, on a 400 invalid_request or 409 conflict of the analyzer and observer writes: the body field at fault
  @JsonKey(
    
    name: r'field',
    required: false,
    includeIfNull: false,
  )


  final String? field;



      /// Human-readable, may change
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;



      /// Revision 10, with field: why, stable snake_case (required, invalid_type, invalid, out_of_range, unknown, invalid_scheme, missing_placeholder, taken; more may come). Show your own text for the pair, message otherwise
  @JsonKey(
    
    name: r'reason',
    required: false,
    includeIfNull: false,
  )


  final String? reason;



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
      other.field == field &&
      other.message == message &&
      other.reason == reason &&
      other.requiredRole == requiredRole &&
      other.stored == stored;

    @override
    int get hashCode =>
        channel.hashCode +
        code.hashCode +
        field.hashCode +
        message.hashCode +
        reason.hashCode +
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


