//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'delivery.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Delivery {
  /// Returns a new [Delivery] instance.
  Delivery({

    required  this.attempt,

    required  this.hashSize,

    required  this.maxAttempts,

    required  this.path,

    required  this.route,

    required  this.snr,

    required  this.status,
  });

  @JsonKey(
    
    name: r'attempt',
    required: true,
    includeIfNull: true,
  )


  final int? attempt;



      /// Bytes per hop in path
  @JsonKey(
    
    name: r'hash_size',
    required: true,
    includeIfNull: false,
  )


  final int hashSize;



  @JsonKey(
    
    name: r'max_attempts',
    required: true,
    includeIfNull: true,
  )


  final int? maxAttempts;



      /// Route the delivered attempt took (hex)
  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: true,
  )


  final String? path;



      /// How the ACK came; usually null, the radio tells it only for some routes
  @JsonKey(
    
    name: r'route',
    required: true,
    includeIfNull: true,
  )


  final String? route;



      /// SNR of the ACK; usually null, the radio tells it only for some routes
  @JsonKey(
    
    name: r'snr',
    required: true,
    includeIfNull: true,
  )


  final num? snr;



      /// pending, delivered or failed
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final String status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Delivery &&
      other.attempt == attempt &&
      other.hashSize == hashSize &&
      other.maxAttempts == maxAttempts &&
      other.path == path &&
      other.route == route &&
      other.snr == snr &&
      other.status == status;

    @override
    int get hashCode =>
        (attempt == null ? 0 : attempt.hashCode) +
        hashSize.hashCode +
        (maxAttempts == null ? 0 : maxAttempts.hashCode) +
        (path == null ? 0 : path.hashCode) +
        (route == null ? 0 : route.hashCode) +
        (snr == null ? 0 : snr.hashCode) +
        status.hashCode;

  factory Delivery.fromJson(Map<String, dynamic> json) => _$DeliveryFromJson(json);

  Map<String, dynamic> toJson() => _$DeliveryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

