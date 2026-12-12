//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_broker_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverBrokerCreate {
  /// Returns a new [ObserverBrokerCreate] instance.
  ObserverBrokerCreate({

     this.host,

     this.isDisabled,

     this.name,

     this.password,

     this.port,

     this.preset,

     this.tlsVerify,

     this.useTls,

     this.username,
  });

      /// Required without a preset
  @JsonKey(
    
    name: r'host',
    required: false,
    includeIfNull: false,
  )


  final String? host;



  @JsonKey(
    
    name: r'is_disabled',
    required: false,
    includeIfNull: false,
  )


  final bool? isDisabled;



      /// Unique. Required without a preset; with one it defaults to the preset's label
  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



      /// Write-only
  @JsonKey(
    
    name: r'password',
    required: false,
    includeIfNull: false,
  )


  final String? password;



      /// 1..65535, default 1883
  @JsonKey(
    
    name: r'port',
    required: false,
    includeIfNull: false,
  )


  final int? port;



      /// A preset id from GET /observer presets: host, port and TLS are the preset's and username/password are cleared (the other fields but name and is_disabled are ignored). Unknown: 400
  @JsonKey(
    
    name: r'preset',
    required: false,
    includeIfNull: false,
  )


  final String? preset;



      /// Default true
  @JsonKey(
    
    name: r'tls_verify',
    required: false,
    includeIfNull: false,
  )


  final bool? tlsVerify;



      /// Default false
  @JsonKey(
    
    name: r'use_tls',
    required: false,
    includeIfNull: false,
  )


  final bool? useTls;



  @JsonKey(
    
    name: r'username',
    required: false,
    includeIfNull: false,
  )


  final String? username;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverBrokerCreate &&
      other.host == host &&
      other.isDisabled == isDisabled &&
      other.name == name &&
      other.password == password &&
      other.port == port &&
      other.preset == preset &&
      other.tlsVerify == tlsVerify &&
      other.useTls == useTls &&
      other.username == username;

    @override
    int get hashCode =>
        host.hashCode +
        isDisabled.hashCode +
        name.hashCode +
        (password == null ? 0 : password.hashCode) +
        port.hashCode +
        (preset == null ? 0 : preset.hashCode) +
        tlsVerify.hashCode +
        useTls.hashCode +
        (username == null ? 0 : username.hashCode);

  factory ObserverBrokerCreate.fromJson(Map<String, dynamic> json) => _$ObserverBrokerCreateFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverBrokerCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

