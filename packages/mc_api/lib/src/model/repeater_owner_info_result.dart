//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_owner_info_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterOwnerInfoResult {
  /// Returns a new [RepeaterOwnerInfoResult] instance.
  RepeaterOwnerInfoResult({

    required  this.firmwareVersion,

    required  this.name,

    required  this.owner,
  });

      /// As the firmware writes it, e.g. \"v1.19.0 (Build: ...)\"
  @JsonKey(
    
    name: r'firmware_version',
    required: true,
    includeIfNull: false,
  )


  final String firmwareVersion;



      /// The name the node keeps
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Owner info as set on the node (owner.info), may hold newlines; empty when none is set
  @JsonKey(
    
    name: r'owner',
    required: true,
    includeIfNull: false,
  )


  final String owner;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterOwnerInfoResult &&
      other.firmwareVersion == firmwareVersion &&
      other.name == name &&
      other.owner == owner;

    @override
    int get hashCode =>
        firmwareVersion.hashCode +
        name.hashCode +
        owner.hashCode;

  factory RepeaterOwnerInfoResult.fromJson(Map<String, dynamic> json) => _$RepeaterOwnerInfoResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterOwnerInfoResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

