//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_status.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverStatus {
  /// Returns a new [ObserverStatus] instance.
  ObserverStatus({

    required  this.enabled,

    required  this.lastAdvertAt,

    required  this.origin,

    required  this.originId,

    required  this.packetsPublished,

    required  this.packetsSeen,

    required  this.reason,

    required  this.running,
  });

      /// As the manager applied it (may trail settings for a moment after a change)
  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



      /// Unix seconds of the last observer advert; null: none yet
  @JsonKey(
    
    name: r'last_advert_at',
    required: true,
    includeIfNull: true,
  )


  final int? lastAdvertAt;



      /// The radio name packets are published under
  @JsonKey(
    
    name: r'origin',
    required: true,
    includeIfNull: true,
  )


  final String? origin;



      /// The radio public key (64 hex, uppercase)
  @JsonKey(
    
    name: r'origin_id',
    required: true,
    includeIfNull: true,
  )


  final String? originId;



  @JsonKey(
    
    name: r'packets_published',
    required: true,
    includeIfNull: false,
  )


  final int packetsPublished;



      /// Since the server started
  @JsonKey(
    
    name: r'packets_seen',
    required: true,
    includeIfNull: false,
  )


  final int packetsSeen;



      /// Why nothing is published, in English, for display: disabled, waiting for device connection, no active brokers configured; null: publishing
  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: true,
  )


  final String? reason;



      /// Broker clients are started
  @JsonKey(
    
    name: r'running',
    required: true,
    includeIfNull: false,
  )


  final bool running;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverStatus &&
      other.enabled == enabled &&
      other.lastAdvertAt == lastAdvertAt &&
      other.origin == origin &&
      other.originId == originId &&
      other.packetsPublished == packetsPublished &&
      other.packetsSeen == packetsSeen &&
      other.reason == reason &&
      other.running == running;

    @override
    int get hashCode =>
        enabled.hashCode +
        (lastAdvertAt == null ? 0 : lastAdvertAt.hashCode) +
        (origin == null ? 0 : origin.hashCode) +
        (originId == null ? 0 : originId.hashCode) +
        packetsPublished.hashCode +
        packetsSeen.hashCode +
        (reason == null ? 0 : reason.hashCode) +
        running.hashCode;

  factory ObserverStatus.fromJson(Map<String, dynamic> json) => _$ObserverStatusFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverStatusToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

