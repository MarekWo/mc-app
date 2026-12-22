//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/cleanup_contact_newer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_contact.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupContact {
  /// Returns a new [CleanupContact] instance.
  CleanupContact({

    required  this.distanceKm,

    required  this.firstSeen,

    required  this.ignored,

    required  this.lastSeen,

    required  this.name,

    required  this.newer,

    required  this.onDevice,

    required  this.publicKey,

    required  this.reasons,

    required  this.type,
  });

      /// From the radio; null when either position is not known. Also without the distance filter
  @JsonKey(
    
    name: r'distance_km',
    required: true,
    includeIfNull: true,
  )


  final num? distanceKm;



      /// Unix seconds, server clock
  @JsonKey(
    
    name: r'first_seen',
    required: true,
    includeIfNull: true,
  )


  final int? firstSeen;



      /// Forgetting it ends that too
  @JsonKey(
    
    name: r'ignored',
    required: true,
    includeIfNull: false,
  )


  final bool ignored;



      /// Unix seconds, server clock
  @JsonKey(
    
    name: r'last_seen',
    required: true,
    includeIfNull: true,
  )


  final int? lastSeen;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'newer',
    required: true,
    includeIfNull: true,
  )


  final CleanupContactNewer? newer;



      /// On the radio
  @JsonKey(
    
    name: r'on_device',
    required: true,
    includeIfNull: false,
  )


  final bool onDevice;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;



      /// The filters it matched: all that are on
  @JsonKey(
    
    name: r'reasons',
    required: true,
    includeIfNull: false,
  )


  final List<String> reasons;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final int type;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupContact &&
      other.distanceKm == distanceKm &&
      other.firstSeen == firstSeen &&
      other.ignored == ignored &&
      other.lastSeen == lastSeen &&
      other.name == name &&
      other.newer == newer &&
      other.onDevice == onDevice &&
      other.publicKey == publicKey &&
      other.reasons == reasons &&
      other.type == type;

    @override
    int get hashCode =>
        (distanceKm == null ? 0 : distanceKm.hashCode) +
        (firstSeen == null ? 0 : firstSeen.hashCode) +
        ignored.hashCode +
        (lastSeen == null ? 0 : lastSeen.hashCode) +
        name.hashCode +
        (newer == null ? 0 : newer.hashCode) +
        onDevice.hashCode +
        publicKey.hashCode +
        reasons.hashCode +
        type.hashCode;

  factory CleanupContact.fromJson(Map<String, dynamic> json) => _$CleanupContactFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupContactToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

