//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cancelled.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Cancelled {
  /// Returns a new [Cancelled] instance.
  Cancelled({

    required  this.cancelled,
  });

  @JsonKey(
    
    name: r'cancelled',
    required: true,
    includeIfNull: false,
  )


  final int cancelled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Cancelled &&
      other.cancelled == cancelled;

    @override
    int get hashCode =>
        cancelled.hashCode;

  factory Cancelled.fromJson(Map<String, dynamic> json) => _$CancelledFromJson(json);

  Map<String, dynamic> toJson() => _$CancelledToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

