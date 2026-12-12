//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/radio_stats_packets.dart';
import 'package:mc_api/src/model/radio_stats_storage.dart';
import 'package:mc_api/src/model/database_counts.dart';
import 'package:mc_api/src/model/radio_stats_radio.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_stats.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioStats {
  /// Returns a new [RadioStats] instance.
  RadioStats({

    required  this.batteryMv,

    required  this.batteryReadAt,

    required  this.database,

    required  this.errors,

    required  this.packets,

    required  this.queueLen,

    required  this.radio,

    required  this.readAt,

    required  this.storage,

    required  this.uptimeSecs,
  });

      /// Millivolts. Read again in the background about every 5 minutes while the radio is connected
  @JsonKey(
    
    name: r'battery_mv',
    required: true,
    includeIfNull: true,
  )


  final num? batteryMv;



      /// Revision 9. Unix seconds of battery_mv; null when battery_mv is null. Older than about 5 minutes: the radio is not connected (or did not answer)
  @JsonKey(
    
    name: r'battery_read_at',
    required: true,
    includeIfNull: true,
  )


  final num? batteryReadAt;



  @JsonKey(
    
    name: r'database',
    required: true,
    includeIfNull: false,
  )


  final DatabaseCounts database;



      /// Error flags
  @JsonKey(
    
    name: r'errors',
    required: true,
    includeIfNull: true,
  )


  final num? errors;



  @JsonKey(
    
    name: r'packets',
    required: true,
    includeIfNull: true,
  )


  final RadioStatsPackets? packets;



      /// Packets waiting to be sent
  @JsonKey(
    
    name: r'queue_len',
    required: true,
    includeIfNull: true,
  )


  final num? queueLen;



  @JsonKey(
    
    name: r'radio',
    required: true,
    includeIfNull: true,
  )


  final RadioStatsRadio? radio;



      /// Unix seconds of the last read of the counters; null: none of this radio since the server started. The counters are null then (the battery has its own time)
  @JsonKey(
    
    name: r'read_at',
    required: true,
    includeIfNull: true,
  )


  final num? readAt;



  @JsonKey(
    
    name: r'storage',
    required: true,
    includeIfNull: true,
  )


  final RadioStatsStorage? storage;



  @JsonKey(
    
    name: r'uptime_secs',
    required: true,
    includeIfNull: true,
  )


  final num? uptimeSecs;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioStats &&
      other.batteryMv == batteryMv &&
      other.batteryReadAt == batteryReadAt &&
      other.database == database &&
      other.errors == errors &&
      other.packets == packets &&
      other.queueLen == queueLen &&
      other.radio == radio &&
      other.readAt == readAt &&
      other.storage == storage &&
      other.uptimeSecs == uptimeSecs;

    @override
    int get hashCode =>
        (batteryMv == null ? 0 : batteryMv.hashCode) +
        (batteryReadAt == null ? 0 : batteryReadAt.hashCode) +
        database.hashCode +
        (errors == null ? 0 : errors.hashCode) +
        (packets == null ? 0 : packets.hashCode) +
        (queueLen == null ? 0 : queueLen.hashCode) +
        (radio == null ? 0 : radio.hashCode) +
        (readAt == null ? 0 : readAt.hashCode) +
        (storage == null ? 0 : storage.hashCode) +
        (uptimeSecs == null ? 0 : uptimeSecs.hashCode);

  factory RadioStats.fromJson(Map<String, dynamic> json) => _$RadioStatsFromJson(json);

  Map<String, dynamic> toJson() => _$RadioStatsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

