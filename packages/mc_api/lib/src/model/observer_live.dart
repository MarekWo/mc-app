//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_live.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverLive {
  /// Returns a new [ObserverLive] instance.
  ObserverLive({

    required  this.enabled,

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
    bool operator ==(Object other) => identical(this, other) || other is ObserverLive &&
      other.enabled == enabled &&
      other.origin == origin &&
      other.originId == originId &&
      other.packetsPublished == packetsPublished &&
      other.packetsSeen == packetsSeen &&
      other.reason == reason &&
      other.running == running;

    @override
    int get hashCode =>
        enabled.hashCode +
        (origin == null ? 0 : origin.hashCode) +
        (originId == null ? 0 : originId.hashCode) +
        packetsPublished.hashCode +
        packetsSeen.hashCode +
        (reason == null ? 0 : reason.hashCode) +
        running.hashCode;

  factory ObserverLive.fromJson(Map<String, dynamic> json) => _$ObserverLiveFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverLiveToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

