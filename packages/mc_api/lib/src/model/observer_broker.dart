//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_broker.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverBroker {
  /// Returns a new [ObserverBroker] instance.
  ObserverBroker({

    required  this.connected,

    required  this.hasPassword,

    required  this.host,

    required  this.id,

    required  this.isDisabled,

    required  this.lastError,

    required  this.name,

    required  this.port,

    required  this.preset,

    required  this.tlsVerify,

    required  this.tokenAuth,

    required  this.useTls,

    required  this.username,
  });

      /// Live, when read
  @JsonKey(
    
    name: r'connected',
    required: true,
    includeIfNull: false,
  )


  final bool connected;



      /// A password is stored. It is never returned
  @JsonKey(
    
    name: r'has_password',
    required: true,
    includeIfNull: false,
  )


  final bool hasPassword;



      /// The preset's for a preset broker
  @JsonKey(
    
    name: r'host',
    required: true,
    includeIfNull: false,
  )


  final String host;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final int id;



  @JsonKey(
    
    name: r'is_disabled',
    required: true,
    includeIfNull: false,
  )


  final bool isDisabled;



      /// The last connection or login failure, in English, for display; null: none
  @JsonKey(
    
    name: r'last_error',
    required: true,
    includeIfNull: true,
  )


  final String? lastError;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'port',
    required: true,
    includeIfNull: true,
  )


  final int? port;



      /// The preset id (see presets); null: a broker typed in by hand
  @JsonKey(
    
    name: r'preset',
    required: true,
    includeIfNull: true,
  )


  final String? preset;



  @JsonKey(
    
    name: r'tls_verify',
    required: true,
    includeIfNull: false,
  )


  final bool tlsVerify;



      /// Logs in with a token the radio signs (the preset's auth is token); username and password are not used
  @JsonKey(
    
    name: r'token_auth',
    required: true,
    includeIfNull: false,
  )


  final bool tokenAuth;



  @JsonKey(
    
    name: r'use_tls',
    required: true,
    includeIfNull: false,
  )


  final bool useTls;



  @JsonKey(
    
    name: r'username',
    required: true,
    includeIfNull: false,
  )


  final String username;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverBroker &&
      other.connected == connected &&
      other.hasPassword == hasPassword &&
      other.host == host &&
      other.id == id &&
      other.isDisabled == isDisabled &&
      other.lastError == lastError &&
      other.name == name &&
      other.port == port &&
      other.preset == preset &&
      other.tlsVerify == tlsVerify &&
      other.tokenAuth == tokenAuth &&
      other.useTls == useTls &&
      other.username == username;

    @override
    int get hashCode =>
        connected.hashCode +
        hasPassword.hashCode +
        host.hashCode +
        id.hashCode +
        isDisabled.hashCode +
        (lastError == null ? 0 : lastError.hashCode) +
        name.hashCode +
        (port == null ? 0 : port.hashCode) +
        (preset == null ? 0 : preset.hashCode) +
        tlsVerify.hashCode +
        tokenAuth.hashCode +
        useTls.hashCode +
        username.hashCode;

  factory ObserverBroker.fromJson(Map<String, dynamic> json) => _$ObserverBrokerFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverBrokerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

