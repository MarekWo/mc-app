//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/cleanup_filters.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_preview_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupPreviewRequest {
  /// Returns a new [CleanupPreviewRequest] instance.
  CleanupPreviewRequest({

    required  this.filters,

    required  this.scope,
  });

  @JsonKey(
    
    name: r'filters',
    required: true,
    includeIfNull: false,
  )


  final CleanupFilters filters;



      /// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CleanupPreviewRequestScopeEnum.unknownDefaultOpenApi,
  )


  final CleanupPreviewRequestScopeEnum scope;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupPreviewRequest &&
      other.filters == filters &&
      other.scope == scope;

    @override
    int get hashCode =>
        filters.hashCode +
        scope.hashCode;

  factory CleanupPreviewRequest.fromJson(Map<String, dynamic> json) => _$CleanupPreviewRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupPreviewRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten
enum CleanupPreviewRequestScopeEnum {
@JsonValue(r'device')
device(r'device'),
@JsonValue(r'cache')
cache(r'cache'),
@JsonValue(r'all')
all(r'all'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CleanupPreviewRequestScopeEnum(this.value);

final String value;

@override
String toString() => value;
}


