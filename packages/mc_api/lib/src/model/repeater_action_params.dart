//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_action_params.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterActionParams {
  /// Returns a new [RepeaterActionParams] instance.
  RepeaterActionParams({

    required  this.action,

     this.confirmName,

    required  this.publicKey,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterActionParamsActionEnum.unknownDefaultOpenApi,
  )


  final RepeaterActionParamsActionEnum action;



      /// poweroff: the name of the node. It cannot be switched on again over the mesh
  @JsonKey(
    
    name: r'confirm_name',
    required: false,
    includeIfNull: false,
  )


  final String? confirmName;



      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterActionParams &&
      other.action == action &&
      other.confirmName == confirmName &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        action.hashCode +
        (confirmName == null ? 0 : confirmName.hashCode) +
        publicKey.hashCode;

  factory RepeaterActionParams.fromJson(Map<String, dynamic> json) => _$RepeaterActionParamsFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterActionParamsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RepeaterActionParamsActionEnum {
@JsonValue(r'zerohop_advert')
zerohopAdvert(r'zerohop_advert'),
@JsonValue(r'discover_neighbours')
discoverNeighbours(r'discover_neighbours'),
@JsonValue(r'flood_advert')
floodAdvert(r'flood_advert'),
@JsonValue(r'clock_sync')
clockSync(r'clock_sync'),
@JsonValue(r'reboot')
reboot(r'reboot'),
@JsonValue(r'poweroff')
poweroff(r'poweroff'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterActionParamsActionEnum(this.value);

final String value;

@override
String toString() => value;
}


