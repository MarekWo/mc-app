//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'deleted_count.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeletedCount {
  /// Returns a new [DeletedCount] instance.
  DeletedCount({

    required  this.deleted,
  });

      /// How many
  @JsonKey(
    
    name: r'deleted',
    required: true,
    includeIfNull: false,
  )


  final int deleted;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DeletedCount &&
      other.deleted == deleted;

    @override
    int get hashCode =>
        deleted.hashCode;

  factory DeletedCount.fromJson(Map<String, dynamic> json) => _$DeletedCountFromJson(json);

  Map<String, dynamic> toJson() => _$DeletedCountToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

