//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_update_dm_retry.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsUpdateDmRetry {
  /// Returns a new [SettingsUpdateDmRetry] instance.
  SettingsUpdateDmRetry({

     this.directFloodRetries,

     this.directInterval,

     this.directMaxRetries,

     this.floodInterval,

     this.floodMaxRetries,

     this.gracePeriod,
  });

      /// Flood retries after the direct ones
          // minimum: 0
          // maximum: 5
  @JsonKey(
    
    name: r'direct_flood_retries',
    required: false,
    includeIfNull: false,
  )


  final int? directFloodRetries;



      /// Seconds between direct retries
          // minimum: 0
          // maximum: 300
  @JsonKey(
    
    name: r'direct_interval',
    required: false,
    includeIfNull: false,
  )


  final int? directInterval;



      /// Retries on the direct path before switching to flood
          // minimum: 0
          // maximum: 20
  @JsonKey(
    
    name: r'direct_max_retries',
    required: false,
    includeIfNull: false,
  )


  final int? directMaxRetries;



      /// Seconds between flood retries
          // minimum: 0
          // maximum: 300
  @JsonKey(
    
    name: r'flood_interval',
    required: false,
    includeIfNull: false,
  )


  final int? floodInterval;



      /// Flood retries when no path is known
          // minimum: 0
          // maximum: 10
  @JsonKey(
    
    name: r'flood_max_retries',
    required: false,
    includeIfNull: false,
  )


  final int? floodMaxRetries;



      /// Seconds to wait for a late ACK after the last retry
          // minimum: 0
          // maximum: 300
  @JsonKey(
    
    name: r'grace_period',
    required: false,
    includeIfNull: false,
  )


  final int? gracePeriod;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SettingsUpdateDmRetry &&
      other.directFloodRetries == directFloodRetries &&
      other.directInterval == directInterval &&
      other.directMaxRetries == directMaxRetries &&
      other.floodInterval == floodInterval &&
      other.floodMaxRetries == floodMaxRetries &&
      other.gracePeriod == gracePeriod;

    @override
    int get hashCode =>
        directFloodRetries.hashCode +
        directInterval.hashCode +
        directMaxRetries.hashCode +
        floodInterval.hashCode +
        floodMaxRetries.hashCode +
        gracePeriod.hashCode;

  factory SettingsUpdateDmRetry.fromJson(Map<String, dynamic> json) => _$SettingsUpdateDmRetryFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsUpdateDmRetryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

