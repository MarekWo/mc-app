//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupRequest {
  /// Returns a new [CleanupRequest] instance.
  CleanupRequest({

    required  this.publicKeys,

    required  this.scope,
  });

      /// Exactly these are deleted; the filters are not run again
  @JsonKey(
    
    name: r'public_keys',
    required: true,
    includeIfNull: false,
  )


  final List<String> publicKeys;



      /// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CleanupRequestScopeEnum.unknownDefaultOpenApi,
  )


  final CleanupRequestScopeEnum scope;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupRequest &&
      other.publicKeys == publicKeys &&
      other.scope == scope;

    @override
    int get hashCode =>
        publicKeys.hashCode +
        scope.hashCode;

  factory CleanupRequest.fromJson(Map<String, dynamic> json) => _$CleanupRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
enum CleanupRequestScopeEnum {
@JsonValue(r'device')
device(r'device'),
@JsonValue(r'cache')
cache(r'cache'),
@JsonValue(r'all')
all(r'all'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CleanupRequestScopeEnum(this.value);

final String value;

@override
String toString() => value;
}


