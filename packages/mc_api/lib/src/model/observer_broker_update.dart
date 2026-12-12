//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_broker_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverBrokerUpdate {
  /// Returns a new [ObserverBrokerUpdate] instance.
  ObserverBrokerUpdate({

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



  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



      /// Absent: unchanged; empty or null: cleared
  @JsonKey(
    
    name: r'password',
    required: false,
    includeIfNull: false,
  )


  final String? password;



  @JsonKey(
    
    name: r'port',
    required: false,
    includeIfNull: false,
  )


  final int? port;



      /// A preset id makes it that preset's broker (as on create); empty or null makes it a typed-in broker again (then send host and the rest too)
  @JsonKey(
    
    name: r'preset',
    required: false,
    includeIfNull: false,
  )


  final String? preset;



  @JsonKey(
    
    name: r'tls_verify',
    required: false,
    includeIfNull: false,
  )


  final bool? tlsVerify;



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
    bool operator ==(Object other) => identical(this, other) || other is ObserverBrokerUpdate &&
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

  factory ObserverBrokerUpdate.fromJson(Map<String, dynamic> json) => _$ObserverBrokerUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverBrokerUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

