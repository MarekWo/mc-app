//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pending_contact.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PendingContact {
  /// Returns a new [PendingContact] instance.
  PendingContact({

    required  this.lastAdvert,

    required  this.lat,

    required  this.lon,

    required  this.name,

    required  this.publicKey,

    required  this.type,
  });

      /// Unix seconds on the clock of the node (may be far off, even years ahead)
  @JsonKey(
    
    name: r'last_advert',
    required: true,
    includeIfNull: true,
  )


  final int? lastAdvert;



  @JsonKey(
    
    name: r'lat',
    required: true,
    includeIfNull: true,
  )


  final num? lat;



  @JsonKey(
    
    name: r'lon',
    required: true,
    includeIfNull: true,
  )


  final num? lon;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final int type;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PendingContact &&
      other.lastAdvert == lastAdvert &&
      other.lat == lat &&
      other.lon == lon &&
      other.name == name &&
      other.publicKey == publicKey &&
      other.type == type;

    @override
    int get hashCode =>
        (lastAdvert == null ? 0 : lastAdvert.hashCode) +
        (lat == null ? 0 : lat.hashCode) +
        (lon == null ? 0 : lon.hashCode) +
        name.hashCode +
        publicKey.hashCode +
        type.hashCode;

  factory PendingContact.fromJson(Map<String, dynamic> json) => _$PendingContactFromJson(json);

  Map<String, dynamic> toJson() => _$PendingContactToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

