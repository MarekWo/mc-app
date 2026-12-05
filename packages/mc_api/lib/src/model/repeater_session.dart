//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_session.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSession {
  /// Returns a new [RepeaterSession] instance.
  RepeaterSession({

    required  this.isAdmin,

    required  this.loggedIn,

    required  this.loggedInAt,

    required  this.permissions,

    required  this.stale,
  });

      /// CLI, settings and regions need it
  @JsonKey(
    
    name: r'is_admin',
    required: true,
    includeIfNull: false,
  )


  final bool isAdmin;



  @JsonKey(
    
    name: r'logged_in',
    required: true,
    includeIfNull: false,
  )


  final bool loggedIn;



      /// Unix seconds
  @JsonKey(
    
    name: r'logged_in_at',
    required: true,
    includeIfNull: true,
  )


  final num? loggedInAt;



      /// ACL byte the node granted; null: old firmware
  @JsonKey(
    
    name: r'permissions',
    required: true,
    includeIfNull: true,
  )


  final int? permissions;



      /// The radio reconnected since. The node usually still knows us; log in again when it does not answer
  @JsonKey(
    
    name: r'stale',
    required: true,
    includeIfNull: false,
  )


  final bool stale;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSession &&
      other.isAdmin == isAdmin &&
      other.loggedIn == loggedIn &&
      other.loggedInAt == loggedInAt &&
      other.permissions == permissions &&
      other.stale == stale;

    @override
    int get hashCode =>
        isAdmin.hashCode +
        loggedIn.hashCode +
        (loggedInAt == null ? 0 : loggedInAt.hashCode) +
        (permissions == null ? 0 : permissions.hashCode) +
        stale.hashCode;

  factory RepeaterSession.fromJson(Map<String, dynamic> json) => _$RepeaterSessionFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

