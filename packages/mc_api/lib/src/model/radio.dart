//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/radio_firmware.dart';
import 'package:mc_api/src/model/radio_limits.dart';
import 'package:mc_api/src/model/radio_telemetry.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Radio {
  /// Returns a new [Radio] instance.
  Radio({

    required  this.advertLocation,

    required  this.connected,

    required  this.firmware,

    required  this.hashSize,

    required  this.lat,

    required  this.limits,

    required  this.lon,

    required  this.manualAdd,

    required  this.maxTxPower,

    required  this.model,

    required  this.multiAcks,

    required  this.name,

    required  this.publicKey,

    required  this.radioBw,

    required  this.radioCr,

    required  this.radioFreq,

    required  this.radioSf,

    required  this.telemetry,

    required  this.txPower,
  });

      /// Whether its adverts carry its position. Owners only (null for viewers)
  @JsonKey(
    
    name: r'advert_location',
    required: true,
    includeIfNull: true,
  unknownEnumValue: RadioAdvertLocationEnum.unknownDefaultOpenApi,
  )


  final RadioAdvertLocationEnum? advertLocation;



  @JsonKey(
    
    name: r'connected',
    required: true,
    includeIfNull: false,
  )


  final bool connected;



  @JsonKey(
    
    name: r'firmware',
    required: true,
    includeIfNull: false,
  )


  final RadioFirmware firmware;



      /// Bytes per hop in the paths of its sends, 1 to 3
  @JsonKey(
    
    name: r'hash_size',
    required: true,
    includeIfNull: true,
  )


  final int? hashSize;



      /// Own position; null for viewers
  @JsonKey(
    
    name: r'lat',
    required: true,
    includeIfNull: true,
  )


  final num? lat;



  @JsonKey(
    
    name: r'limits',
    required: true,
    includeIfNull: false,
  )


  final RadioLimits limits;



  @JsonKey(
    
    name: r'lon',
    required: true,
    includeIfNull: true,
  )


  final num? lon;



      /// New contacts wait for approval (device.autoadd.set changes it). Owners only (null for viewers)
  @JsonKey(
    
    name: r'manual_add',
    required: true,
    includeIfNull: true,
  )


  final bool? manualAdd;



  @JsonKey(
    
    name: r'max_tx_power',
    required: true,
    includeIfNull: true,
  )


  final num? maxTxPower;



      /// Hardware
  @JsonKey(
    
    name: r'model',
    required: true,
    includeIfNull: true,
  )


  final String? model;



      /// Sends extra ACKs. Owners only (null for viewers)
  @JsonKey(
    
    name: r'multi_acks',
    required: true,
    includeIfNull: true,
  )


  final bool? multiAcks;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: true,
  )


  final String? publicKey;



  @JsonKey(
    
    name: r'radio_bw',
    required: true,
    includeIfNull: true,
  )


  final num? radioBw;



  @JsonKey(
    
    name: r'radio_cr',
    required: true,
    includeIfNull: true,
  )


  final num? radioCr;



  @JsonKey(
    
    name: r'radio_freq',
    required: true,
    includeIfNull: true,
  )


  final num? radioFreq;



  @JsonKey(
    
    name: r'radio_sf',
    required: true,
    includeIfNull: true,
  )


  final num? radioSf;



      /// Owners only (null for viewers)
  @JsonKey(
    
    name: r'telemetry',
    required: true,
    includeIfNull: true,
  )


  final RadioTelemetry? telemetry;



  @JsonKey(
    
    name: r'tx_power',
    required: true,
    includeIfNull: true,
  )


  final num? txPower;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Radio &&
      other.advertLocation == advertLocation &&
      other.connected == connected &&
      other.firmware == firmware &&
      other.hashSize == hashSize &&
      other.lat == lat &&
      other.limits == limits &&
      other.lon == lon &&
      other.manualAdd == manualAdd &&
      other.maxTxPower == maxTxPower &&
      other.model == model &&
      other.multiAcks == multiAcks &&
      other.name == name &&
      other.publicKey == publicKey &&
      other.radioBw == radioBw &&
      other.radioCr == radioCr &&
      other.radioFreq == radioFreq &&
      other.radioSf == radioSf &&
      other.telemetry == telemetry &&
      other.txPower == txPower;

    @override
    int get hashCode =>
        (advertLocation == null ? 0 : advertLocation.hashCode) +
        connected.hashCode +
        firmware.hashCode +
        (hashSize == null ? 0 : hashSize.hashCode) +
        (lat == null ? 0 : lat.hashCode) +
        limits.hashCode +
        (lon == null ? 0 : lon.hashCode) +
        (manualAdd == null ? 0 : manualAdd.hashCode) +
        (maxTxPower == null ? 0 : maxTxPower.hashCode) +
        (model == null ? 0 : model.hashCode) +
        (multiAcks == null ? 0 : multiAcks.hashCode) +
        (name == null ? 0 : name.hashCode) +
        (publicKey == null ? 0 : publicKey.hashCode) +
        (radioBw == null ? 0 : radioBw.hashCode) +
        (radioCr == null ? 0 : radioCr.hashCode) +
        (radioFreq == null ? 0 : radioFreq.hashCode) +
        (radioSf == null ? 0 : radioSf.hashCode) +
        (telemetry == null ? 0 : telemetry.hashCode) +
        (txPower == null ? 0 : txPower.hashCode);

  factory Radio.fromJson(Map<String, dynamic> json) => _$RadioFromJson(json);

  Map<String, dynamic> toJson() => _$RadioToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Whether its adverts carry its position. Owners only (null for viewers)
enum RadioAdvertLocationEnum {
@JsonValue(r'none')
none(r'none'),
@JsonValue(r'share')
share(r'share'),
@JsonValue(r'prefs')
prefs(r'prefs'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RadioAdvertLocationEnum(this.value);

final String value;

@override
String toString() => value;
}


