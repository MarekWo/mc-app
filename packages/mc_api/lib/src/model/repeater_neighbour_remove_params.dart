//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_neighbour_remove_params.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterNeighbourRemoveParams {
  /// Returns a new [RepeaterNeighbourRemoveParams] instance.
  RepeaterNeighbourRemoveParams({

     this.all,

     this.prefix,

    required  this.publicKey,
  });

      /// True and no prefix: all of them
  @JsonKey(
    
    name: r'all',
    required: false,
    includeIfNull: false,
  )


  final bool? all;



      /// Hex, an even number of digits: every neighbour it matches
  @JsonKey(
    
    name: r'prefix',
    required: false,
    includeIfNull: false,
  )


  final String? prefix;



      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterNeighbourRemoveParams &&
      other.all == all &&
      other.prefix == prefix &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        all.hashCode +
        (prefix == null ? 0 : prefix.hashCode) +
        publicKey.hashCode;

  factory RepeaterNeighbourRemoveParams.fromJson(Map<String, dynamic> json) => _$RepeaterNeighbourRemoveParamsFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterNeighbourRemoveParamsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

