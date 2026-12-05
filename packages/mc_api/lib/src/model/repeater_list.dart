//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterList {
  /// Returns a new [RepeaterList] instance.
  RepeaterList({

    required  this.repeaters,
  });

      /// Oldest first
  @JsonKey(
    
    name: r'repeaters',
    required: true,
    includeIfNull: false,
  )


  final List<Repeater> repeaters;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterList &&
      other.repeaters == repeaters;

    @override
    int get hashCode =>
        repeaters.hashCode;

  factory RepeaterList.fromJson(Map<String, dynamic> json) => _$RepeaterListFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

