//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ended.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Ended {
  /// Returns a new [Ended] instance.
  Ended({

    required  this.ended,
  });

  @JsonKey(
    
    name: r'ended',
    required: true,
    includeIfNull: false,
  )


  final int ended;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Ended &&
      other.ended == ended;

    @override
    int get hashCode =>
        ended.hashCode;

  factory Ended.fromJson(Map<String, dynamic> json) => _$EndedFromJson(json);

  Map<String, dynamic> toJson() => _$EndedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

