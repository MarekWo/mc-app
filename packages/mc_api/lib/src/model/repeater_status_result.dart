//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_status_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterStatusResult {
  /// Returns a new [RepeaterStatusResult] instance.
  RepeaterStatusResult({

    required  this.batteryMv,

    required  this.directDups,

    required  this.errorFlags,

    required  this.floodDups,

    required  this.lastRssi,

    required  this.lastSnr,

    required  this.noiseFloor,

    required  this.packetsRecv,

    required  this.packetsSent,

    required  this.postPushes,

    required  this.posts,

    required  this.recvDirect,

    required  this.recvErrors,

    required  this.recvFlood,

    required  this.rxAirSecs,

    required  this.sentDirect,

    required  this.sentFlood,

    required  this.txAirSecs,

    required  this.txQueueLen,

    required  this.uptimeSecs,
  });

  @JsonKey(
    
    name: r'battery_mv',
    required: true,
    includeIfNull: true,
  )


  final num? batteryMv;



  @JsonKey(
    
    name: r'direct_dups',
    required: true,
    includeIfNull: true,
  )


  final num? directDups;



  @JsonKey(
    
    name: r'error_flags',
    required: true,
    includeIfNull: true,
  )


  final num? errorFlags;



  @JsonKey(
    
    name: r'flood_dups',
    required: true,
    includeIfNull: true,
  )


  final num? floodDups;



      /// dBm
  @JsonKey(
    
    name: r'last_rssi',
    required: true,
    includeIfNull: true,
  )


  final num? lastRssi;



      /// dB
  @JsonKey(
    
    name: r'last_snr',
    required: true,
    includeIfNull: true,
  )


  final num? lastSnr;



      /// dBm
  @JsonKey(
    
    name: r'noise_floor',
    required: true,
    includeIfNull: true,
  )


  final num? noiseFloor;



  @JsonKey(
    
    name: r'packets_recv',
    required: true,
    includeIfNull: true,
  )


  final num? packetsRecv;



  @JsonKey(
    
    name: r'packets_sent',
    required: true,
    includeIfNull: true,
  )


  final num? packetsSent;



      /// Room servers only
  @JsonKey(
    
    name: r'post_pushes',
    required: true,
    includeIfNull: true,
  )


  final num? postPushes;



      /// Room servers only
  @JsonKey(
    
    name: r'posts',
    required: true,
    includeIfNull: true,
  )


  final num? posts;



  @JsonKey(
    
    name: r'recv_direct',
    required: true,
    includeIfNull: true,
  )


  final num? recvDirect;



      /// Firmware 1.12 and newer
  @JsonKey(
    
    name: r'recv_errors',
    required: true,
    includeIfNull: true,
  )


  final num? recvErrors;



  @JsonKey(
    
    name: r'recv_flood',
    required: true,
    includeIfNull: true,
  )


  final num? recvFlood;



      /// Null for a room server
  @JsonKey(
    
    name: r'rx_air_secs',
    required: true,
    includeIfNull: true,
  )


  final num? rxAirSecs;



  @JsonKey(
    
    name: r'sent_direct',
    required: true,
    includeIfNull: true,
  )


  final num? sentDirect;



  @JsonKey(
    
    name: r'sent_flood',
    required: true,
    includeIfNull: true,
  )


  final num? sentFlood;



  @JsonKey(
    
    name: r'tx_air_secs',
    required: true,
    includeIfNull: true,
  )


  final num? txAirSecs;



  @JsonKey(
    
    name: r'tx_queue_len',
    required: true,
    includeIfNull: true,
  )


  final num? txQueueLen;



  @JsonKey(
    
    name: r'uptime_secs',
    required: true,
    includeIfNull: true,
  )


  final num? uptimeSecs;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterStatusResult &&
      other.batteryMv == batteryMv &&
      other.directDups == directDups &&
      other.errorFlags == errorFlags &&
      other.floodDups == floodDups &&
      other.lastRssi == lastRssi &&
      other.lastSnr == lastSnr &&
      other.noiseFloor == noiseFloor &&
      other.packetsRecv == packetsRecv &&
      other.packetsSent == packetsSent &&
      other.postPushes == postPushes &&
      other.posts == posts &&
      other.recvDirect == recvDirect &&
      other.recvErrors == recvErrors &&
      other.recvFlood == recvFlood &&
      other.rxAirSecs == rxAirSecs &&
      other.sentDirect == sentDirect &&
      other.sentFlood == sentFlood &&
      other.txAirSecs == txAirSecs &&
      other.txQueueLen == txQueueLen &&
      other.uptimeSecs == uptimeSecs;

    @override
    int get hashCode =>
        (batteryMv == null ? 0 : batteryMv.hashCode) +
        (directDups == null ? 0 : directDups.hashCode) +
        (errorFlags == null ? 0 : errorFlags.hashCode) +
        (floodDups == null ? 0 : floodDups.hashCode) +
        (lastRssi == null ? 0 : lastRssi.hashCode) +
        (lastSnr == null ? 0 : lastSnr.hashCode) +
        (noiseFloor == null ? 0 : noiseFloor.hashCode) +
        (packetsRecv == null ? 0 : packetsRecv.hashCode) +
        (packetsSent == null ? 0 : packetsSent.hashCode) +
        (postPushes == null ? 0 : postPushes.hashCode) +
        (posts == null ? 0 : posts.hashCode) +
        (recvDirect == null ? 0 : recvDirect.hashCode) +
        (recvErrors == null ? 0 : recvErrors.hashCode) +
        (recvFlood == null ? 0 : recvFlood.hashCode) +
        (rxAirSecs == null ? 0 : rxAirSecs.hashCode) +
        (sentDirect == null ? 0 : sentDirect.hashCode) +
        (sentFlood == null ? 0 : sentFlood.hashCode) +
        (txAirSecs == null ? 0 : txAirSecs.hashCode) +
        (txQueueLen == null ? 0 : txQueueLen.hashCode) +
        (uptimeSecs == null ? 0 : uptimeSecs.hashCode);

  factory RepeaterStatusResult.fromJson(Map<String, dynamic> json) => _$RepeaterStatusResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterStatusResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

