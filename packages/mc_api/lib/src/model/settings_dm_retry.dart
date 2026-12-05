//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_dm_retry.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsDmRetry {
  /// Returns a new [SettingsDmRetry] instance.
  SettingsDmRetry({

    required  this.directFloodRetries,

    required  this.directInterval,

    required  this.directMaxRetries,

    required  this.floodInterval,

    required  this.floodMaxRetries,

    required  this.gracePeriod,
  });

      /// Flood retries after the direct ones
  @JsonKey(
    
    name: r'direct_flood_retries',
    required: true,
    includeIfNull: false,
  )


  final int directFloodRetries;



      /// Seconds between direct retries
  @JsonKey(
    
    name: r'direct_interval',
    required: true,
    includeIfNull: false,
  )


  final int directInterval;



      /// Retries on the direct path before switching to flood
  @JsonKey(
    
    name: r'direct_max_retries',
    required: true,
    includeIfNull: false,
  )


  final int directMaxRetries;



      /// Seconds between flood retries
  @JsonKey(
    
    name: r'flood_interval',
    required: true,
    includeIfNull: false,
  )


  final int floodInterval;



      /// Flood retries when no path is known
  @JsonKey(
    
    name: r'flood_max_retries',
    required: true,
    includeIfNull: false,
  )


  final int floodMaxRetries;



      /// Seconds to wait for a late ACK after the last retry
  @JsonKey(
    
    name: r'grace_period',
    required: true,
    includeIfNull: false,
  )


  final int gracePeriod;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SettingsDmRetry &&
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

  factory SettingsDmRetry.fromJson(Map<String, dynamic> json) => _$SettingsDmRetryFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsDmRetryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

