//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_stats_packets.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioStatsPackets {
  /// Returns a new [RadioStatsPackets] instance.
  RadioStatsPackets({

    required  this.directRx,

    required  this.directTx,

    required  this.floodRx,

    required  this.floodTx,

    required  this.recv,

    required  this.recvErrors,

    required  this.sent,
  });

  @JsonKey(
    
    name: r'direct_rx',
    required: true,
    includeIfNull: true,
  )


  final num? directRx;



  @JsonKey(
    
    name: r'direct_tx',
    required: true,
    includeIfNull: true,
  )


  final num? directTx;



  @JsonKey(
    
    name: r'flood_rx',
    required: true,
    includeIfNull: true,
  )


  final num? floodRx;



  @JsonKey(
    
    name: r'flood_tx',
    required: true,
    includeIfNull: true,
  )


  final num? floodTx;



  @JsonKey(
    
    name: r'recv',
    required: true,
    includeIfNull: true,
  )


  final num? recv;



  @JsonKey(
    
    name: r'recv_errors',
    required: true,
    includeIfNull: true,
  )


  final num? recvErrors;



  @JsonKey(
    
    name: r'sent',
    required: true,
    includeIfNull: true,
  )


  final num? sent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioStatsPackets &&
      other.directRx == directRx &&
      other.directTx == directTx &&
      other.floodRx == floodRx &&
      other.floodTx == floodTx &&
      other.recv == recv &&
      other.recvErrors == recvErrors &&
      other.sent == sent;

    @override
    int get hashCode =>
        (directRx == null ? 0 : directRx.hashCode) +
        (directTx == null ? 0 : directTx.hashCode) +
        (floodRx == null ? 0 : floodRx.hashCode) +
        (floodTx == null ? 0 : floodTx.hashCode) +
        (recv == null ? 0 : recv.hashCode) +
        (recvErrors == null ? 0 : recvErrors.hashCode) +
        (sent == null ? 0 : sent.hashCode);

  factory RadioStatsPackets.fromJson(Map<String, dynamic> json) => _$RadioStatsPacketsFromJson(json);

  Map<String, dynamic> toJson() => _$RadioStatsPacketsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

