//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_target.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterTarget {
  /// Returns a new [RepeaterTarget] instance.
  RepeaterTarget({

    required  this.publicKey,
  });

      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterTarget &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        publicKey.hashCode;

  factory RepeaterTarget.fromJson(Map<String, dynamic> json) => _$RepeaterTargetFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterTargetToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

