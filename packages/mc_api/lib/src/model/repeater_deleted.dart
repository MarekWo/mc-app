//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_deleted.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterDeleted {
  /// Returns a new [RepeaterDeleted] instance.
  RepeaterDeleted({

    required  this.deleted,
  });

      /// The public key
  @JsonKey(
    
    name: r'deleted',
    required: true,
    includeIfNull: false,
  )


  final String deleted;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterDeleted &&
      other.deleted == deleted;

    @override
    int get hashCode =>
        deleted.hashCode;

  factory RepeaterDeleted.fromJson(Map<String, dynamic> json) => _$RepeaterDeletedFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterDeletedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

