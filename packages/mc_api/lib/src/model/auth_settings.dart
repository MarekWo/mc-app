//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthSettings {
  /// Returns a new [AuthSettings] instance.
  AuthSettings({

    required  this.demo,

    required  this.passwordManagedByEnv,

    required  this.viewerCanSend,
  });

  @JsonKey(
    
    name: r'demo',
    required: true,
    includeIfNull: false,
  )


  final bool demo;



  @JsonKey(
    
    name: r'password_managed_by_env',
    required: true,
    includeIfNull: false,
  )


  final bool passwordManagedByEnv;



  @JsonKey(
    
    name: r'viewer_can_send',
    required: true,
    includeIfNull: false,
  )


  final bool viewerCanSend;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AuthSettings &&
      other.demo == demo &&
      other.passwordManagedByEnv == passwordManagedByEnv &&
      other.viewerCanSend == viewerCanSend;

    @override
    int get hashCode =>
        demo.hashCode +
        passwordManagedByEnv.hashCode +
        viewerCanSend.hashCode;

  factory AuthSettings.fromJson(Map<String, dynamic> json) => _$AuthSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$AuthSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

