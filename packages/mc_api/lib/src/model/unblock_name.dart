//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'unblock_name.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UnblockName {
  /// Returns a new [UnblockName] instance.
  UnblockName({

    required  this.name,
  });

      /// As listed
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UnblockName &&
      other.name == name;

    @override
    int get hashCode =>
        name.hashCode;

  factory UnblockName.fromJson(Map<String, dynamic> json) => _$UnblockNameFromJson(json);

  Map<String, dynamic> toJson() => _$UnblockNameToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

