//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_settings_read_params.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSettingsReadParams {
  /// Returns a new [RepeaterSettingsReadParams] instance.
  RepeaterSettingsReadParams({

    required  this.fields,

    required  this.publicKey,
  });

  @JsonKey(
    
    name: r'fields',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterSettingsReadParamsFieldsEnum.unknownDefaultOpenApi,
  )


  final List<RepeaterSettingsReadParamsFieldsEnum> fields;



      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSettingsReadParams &&
      other.fields == fields &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        fields.hashCode +
        publicKey.hashCode;

  factory RepeaterSettingsReadParams.fromJson(Map<String, dynamic> json) => _$RepeaterSettingsReadParamsFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSettingsReadParamsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RepeaterSettingsReadParamsFieldsEnum {
@JsonValue(r'name')
name(r'name'),
@JsonValue(r'guest.password')
guestPeriodPassword(r'guest.password'),
@JsonValue(r'radio')
radio(r'radio'),
@JsonValue(r'tx')
tx(r'tx'),
@JsonValue(r'radio.rxgain')
radioPeriodRxgain(r'radio.rxgain'),
@JsonValue(r'lat')
lat(r'lat'),
@JsonValue(r'lon')
lon(r'lon'),
@JsonValue(r'repeat')
repeat(r'repeat'),
@JsonValue(r'allow.read.only')
allowPeriodReadPeriodOnly(r'allow.read.only'),
@JsonValue(r'multi.acks')
multiPeriodAcks(r'multi.acks'),
@JsonValue(r'loop.detect')
loopPeriodDetect(r'loop.detect'),
@JsonValue(r'dutycycle')
dutycycle(r'dutycycle'),
@JsonValue(r'advert.interval')
advertPeriodInterval(r'advert.interval'),
@JsonValue(r'flood.advert.interval')
floodPeriodAdvertPeriodInterval(r'flood.advert.interval'),
@JsonValue(r'flood.max')
floodPeriodMax(r'flood.max'),
@JsonValue(r'flood.max.unscoped')
floodPeriodMaxPeriodUnscoped(r'flood.max.unscoped'),
@JsonValue(r'flood.max.advert')
floodPeriodMaxPeriodAdvert(r'flood.max.advert'),
@JsonValue(r'owner.info')
ownerPeriodInfo(r'owner.info'),
@JsonValue(r'path.hash.mode')
pathPeriodHashPeriodMode(r'path.hash.mode'),
@JsonValue(r'rxdelay')
rxdelay(r'rxdelay'),
@JsonValue(r'txdelay')
txdelay(r'txdelay'),
@JsonValue(r'direct.txdelay')
directPeriodTxdelay(r'direct.txdelay'),
@JsonValue(r'int.thresh')
intPeriodThresh(r'int.thresh'),
@JsonValue(r'agc.reset.interval')
agcPeriodResetPeriodInterval(r'agc.reset.interval'),
@JsonValue(r'cad')
cad(r'cad'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterSettingsReadParamsFieldsEnum(this.value);

final String value;

@override
String toString() => value;
}


