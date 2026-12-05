//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'block_name.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlockName {
  /// Returns a new [BlockName] instance.
  BlockName({

    required  this.name,
  });

      /// Surrounding blanks do not count
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BlockName &&
      other.name == name;

    @override
    int get hashCode =>
        name.hashCode;

  factory BlockName.fromJson(Map<String, dynamic> json) => _$BlockNameFromJson(json);

  Map<String, dynamic> toJson() => _$BlockNameToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

