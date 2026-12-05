//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/server_info_auth.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'server_info.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServerInfo {
  /// Returns a new [ServerInfo] instance.
  ServerInfo({

    required  this.apiRevision,

    required  this.apiVersion,

    required  this.auth,

    required  this.build,

    required  this.features,

    required  this.instance,

    required  this.minApp,

    required  this.name,

    required  this.version,
  });

      /// Grows with every additive change of v1. For messages and support; test features, not this
  @JsonKey(
    
    name: r'api_revision',
    required: true,
    includeIfNull: false,
  )


  final int apiRevision;



      /// 1: the /api/v1 of this document
  @JsonKey(
    
    name: r'api_version',
    required: true,
    includeIfNull: false,
  )


  final int apiVersion;



  @JsonKey(
    
    name: r'auth',
    required: true,
    includeIfNull: false,
  )


  final ServerInfoAuth auth;



      /// Build string the update checker compares
  @JsonKey(
    
    name: r'build',
    required: true,
    includeIfNull: false,
  )


  final String build;



      /// What this server supports; clients test features, not versions, and ignore unknown ones
  @JsonKey(
    
    name: r'features',
    required: true,
    includeIfNull: false,
  )


  final List<String> features;



      /// Public, stable id of this server
  @JsonKey(
    
    name: r'instance',
    required: true,
    includeIfNull: false,
  )


  final String instance;



      /// Oldest app release (SemVer) this server still serves; null: any. An older app tells its user to update the app
  @JsonKey(
    
    name: r'min_app',
    required: true,
    includeIfNull: true,
  )


  final String? minApp;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Release (SemVer) of the server
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ServerInfo &&
      other.apiRevision == apiRevision &&
      other.apiVersion == apiVersion &&
      other.auth == auth &&
      other.build == build &&
      other.features == features &&
      other.instance == instance &&
      other.minApp == minApp &&
      other.name == name &&
      other.version == version;

    @override
    int get hashCode =>
        apiRevision.hashCode +
        apiVersion.hashCode +
        auth.hashCode +
        build.hashCode +
        features.hashCode +
        instance.hashCode +
        (minApp == null ? 0 : minApp.hashCode) +
        name.hashCode +
        version.hashCode;

  factory ServerInfo.fromJson(Map<String, dynamic> json) => _$ServerInfoFromJson(json);

  Map<String, dynamic> toJson() => _$ServerInfoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

