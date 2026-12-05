//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/capability.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capability_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CapabilityList {
  /// Returns a new [CapabilityList] instance.
  CapabilityList({

    required  this.capabilities,
  });

  @JsonKey(
    
    name: r'capabilities',
    required: true,
    includeIfNull: false,
  )


  final List<Capability> capabilities;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CapabilityList &&
      other.capabilities == capabilities;

    @override
    int get hashCode =>
        capabilities.hashCode;

  factory CapabilityList.fromJson(Map<String, dynamic> json) => _$CapabilityListFromJson(json);

  Map<String, dynamic> toJson() => _$CapabilityListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

