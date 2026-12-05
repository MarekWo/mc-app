//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_neighbour.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterNeighbour {
  /// Returns a new [RepeaterNeighbour] instance.
  RepeaterNeighbour({

    required  this.lat,

    required  this.lon,

    required  this.name,

    required  this.prefix,

    required  this.secsAgo,

    required  this.snr,
  });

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



      /// Of the contact with that prefix, if any is known
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



      /// First bytes of its public key, hex
  @JsonKey(
    
    name: r'prefix',
    required: true,
    includeIfNull: false,
  )


  final String prefix;



  @JsonKey(
    
    name: r'secs_ago',
    required: true,
    includeIfNull: true,
  )


  final num? secsAgo;



  @JsonKey(
    
    name: r'snr',
    required: true,
    includeIfNull: true,
  )


  final num? snr;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterNeighbour &&
      other.lat == lat &&
      other.lon == lon &&
      other.name == name &&
      other.prefix == prefix &&
      other.secsAgo == secsAgo &&
      other.snr == snr;

    @override
    int get hashCode =>
        (lat == null ? 0 : lat.hashCode) +
        (lon == null ? 0 : lon.hashCode) +
        (name == null ? 0 : name.hashCode) +
        prefix.hashCode +
        (secsAgo == null ? 0 : secsAgo.hashCode) +
        (snr == null ? 0 : snr.hashCode);

  factory RepeaterNeighbour.fromJson(Map<String, dynamic> json) => _$RepeaterNeighbourFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterNeighbourToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

