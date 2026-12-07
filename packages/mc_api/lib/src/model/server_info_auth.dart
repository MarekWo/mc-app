//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'server_info_auth.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServerInfoAuth {
  /// Returns a new [ServerInfoAuth] instance.
  ServerInfoAuth({

    required  this.demo,

    required  this.enabled,

    required  this.methods,

    required  this.setupRequired,

    required  this.tokenHeader,
  });

      /// The public demo (MC_DEMO): visitors are viewers. With feature auth.demo_device (revision 6) a client may join with POST /auth/demo-device
  @JsonKey(
    
    name: r'demo',
    required: true,
    includeIfNull: false,
  )


  final bool demo;



  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



      /// How a native client obtains a token
  @JsonKey(
    
    name: r'methods',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ServerInfoAuthMethodsEnum.unknownDefaultOpenApi,
  )


  final List<ServerInfoAuthMethodsEnum> methods;



      /// No owner password yet
  @JsonKey(
    
    name: r'setup_required',
    required: true,
    includeIfNull: false,
  )


  final bool setupRequired;



      /// X-MC-Token
  @JsonKey(
    
    name: r'token_header',
    required: true,
    includeIfNull: false,
  )


  final String tokenHeader;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ServerInfoAuth &&
      other.demo == demo &&
      other.enabled == enabled &&
      other.methods == methods &&
      other.setupRequired == setupRequired &&
      other.tokenHeader == tokenHeader;

    @override
    int get hashCode =>
        demo.hashCode +
        enabled.hashCode +
        methods.hashCode +
        setupRequired.hashCode +
        tokenHeader.hashCode;

  factory ServerInfoAuth.fromJson(Map<String, dynamic> json) => _$ServerInfoAuthFromJson(json);

  Map<String, dynamic> toJson() => _$ServerInfoAuthToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum ServerInfoAuthMethodsEnum {
@JsonValue(r'pairing_code')
pairingCode(r'pairing_code'),
@JsonValue(r'password')
password(r'password'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ServerInfoAuthMethodsEnum(this.value);

final String value;

@override
String toString() => value;
}


