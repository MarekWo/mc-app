//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_preset.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverPreset {
  /// Returns a new [ObserverPreset] instance.
  ObserverPreset({

     this.approvalContact,

    required  this.auth,

    required  this.host,

    required  this.id,

    required  this.label,

    required  this.port,

    required  this.requiresIata,

    required  this.url,
  });

      /// Who to ask when the service keeps the radio's key waiting for approval. Optional data: null or absent when the service needs no contact; a refused login shows in last_error
  @JsonKey(
    
    name: r'approval_contact',
    required: false,
    includeIfNull: false,
  )


  final String? approvalContact;



      /// token: logs in with a token the radio signs. Other values may come
  @JsonKey(
    
    name: r'auth',
    required: true,
    includeIfNull: false,
  )


  final String auth;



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


  final String id;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'port',
    required: true,
    includeIfNull: true,
  )


  final int? port;



      /// Publishing to it needs settings.iata
  @JsonKey(
    
    name: r'requires_iata',
    required: true,
    includeIfNull: false,
  )


  final bool requiresIata;



      /// Web page of the service behind the broker
  @JsonKey(
    
    name: r'url',
    required: true,
    includeIfNull: true,
  )


  final String? url;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverPreset &&
      other.approvalContact == approvalContact &&
      other.auth == auth &&
      other.host == host &&
      other.id == id &&
      other.label == label &&
      other.port == port &&
      other.requiresIata == requiresIata &&
      other.url == url;

    @override
    int get hashCode =>
        (approvalContact == null ? 0 : approvalContact.hashCode) +
        auth.hashCode +
        host.hashCode +
        id.hashCode +
        label.hashCode +
        (port == null ? 0 : port.hashCode) +
        requiresIata.hashCode +
        (url == null ? 0 : url.hashCode);

  factory ObserverPreset.fromJson(Map<String, dynamic> json) => _$ObserverPresetFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverPresetToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

