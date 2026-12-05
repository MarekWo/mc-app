//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_region_edit_params.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterRegionEditParams {
  /// Returns a new [RepeaterRegionEditParams] instance.
  RepeaterRegionEditParams({

    required  this.action,

     this.name,

     this.parent,

    required  this.publicKey,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterRegionEditParamsActionEnum.unknownDefaultOpenApi,
  )


  final RepeaterRegionEditParamsActionEnum action;



      /// For all but clear_default and save. Use names of regions.read: the firmware takes a part of a name for the region it begins
  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



      /// For add and move; absent, empty or *: the root
  @JsonKey(
    
    name: r'parent',
    required: false,
    includeIfNull: false,
  )


  final String? parent;



      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterRegionEditParams &&
      other.action == action &&
      other.name == name &&
      other.parent == parent &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        action.hashCode +
        (name == null ? 0 : name.hashCode) +
        (parent == null ? 0 : parent.hashCode) +
        publicKey.hashCode;

  factory RepeaterRegionEditParams.fromJson(Map<String, dynamic> json) => _$RepeaterRegionEditParamsFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterRegionEditParamsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RepeaterRegionEditParamsActionEnum {
@JsonValue(r'add')
add(r'add'),
@JsonValue(r'remove')
remove(r'remove'),
@JsonValue(r'allow_flood')
allowFlood(r'allow_flood'),
@JsonValue(r'deny_flood')
denyFlood(r'deny_flood'),
@JsonValue(r'set_home')
setHome(r'set_home'),
@JsonValue(r'move')
move(r'move'),
@JsonValue(r'set_default')
setDefault(r'set_default'),
@JsonValue(r'clear_default')
clearDefault(r'clear_default'),
@JsonValue(r'save')
save(r'save'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterRegionEditParamsActionEnum(this.value);

final String value;

@override
String toString() => value;
}


