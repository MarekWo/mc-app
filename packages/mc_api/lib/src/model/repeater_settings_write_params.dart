//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_settings_write_params.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSettingsWriteParams {
  /// Returns a new [RepeaterSettingsWriteParams] instance.
  RepeaterSettingsWriteParams({

    required  this.publicKey,

    required  this.values,
  });

      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;



      /// Any of advert.interval, agc.reset.interval, allow.read.only, cad, direct.txdelay, dutycycle, flood.advert.interval, flood.max, flood.max.advert, flood.max.unscoped, guest.password, int.thresh, lat, lon, loop.detect, multi.acks, name, owner.info, password, path.hash.mode, radio, radio.rxgain, repeat, rxdelay, tx, txdelay; strings (or numbers) as the CLI takes them, in one line. password is the admin password
  @JsonKey(
    
    name: r'values',
    required: true,
    includeIfNull: false,
  )


  final Map<String, Object?> values;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSettingsWriteParams &&
      other.publicKey == publicKey &&
      other.values == values;

    @override
    int get hashCode =>
        publicKey.hashCode +
        values.hashCode;

  factory RepeaterSettingsWriteParams.fromJson(Map<String, dynamic> json) => _$RepeaterSettingsWriteParamsFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSettingsWriteParamsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

