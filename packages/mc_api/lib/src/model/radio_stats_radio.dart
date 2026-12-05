//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_stats_radio.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioStatsRadio {
  /// Returns a new [RadioStatsRadio] instance.
  RadioStatsRadio({

    required  this.lastRssi,

    required  this.lastSnr,

    required  this.noiseFloor,

    required  this.rxAirSecs,

    required  this.txAirSecs,
  });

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
    
    name: r'rx_air_secs',
    required: true,
    includeIfNull: true,
  )


  final num? rxAirSecs;



  @JsonKey(
    
    name: r'tx_air_secs',
    required: true,
    includeIfNull: true,
  )


  final num? txAirSecs;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioStatsRadio &&
      other.lastRssi == lastRssi &&
      other.lastSnr == lastSnr &&
      other.noiseFloor == noiseFloor &&
      other.rxAirSecs == rxAirSecs &&
      other.txAirSecs == txAirSecs;

    @override
    int get hashCode =>
        (lastRssi == null ? 0 : lastRssi.hashCode) +
        (lastSnr == null ? 0 : lastSnr.hashCode) +
        (noiseFloor == null ? 0 : noiseFloor.hashCode) +
        (rxAirSecs == null ? 0 : rxAirSecs.hashCode) +
        (txAirSecs == null ? 0 : txAirSecs.hashCode);

  factory RadioStatsRadio.fromJson(Map<String, dynamic> json) => _$RadioStatsRadioFromJson(json);

  Map<String, dynamic> toJson() => _$RadioStatsRadioToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

