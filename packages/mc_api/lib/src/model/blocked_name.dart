//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blocked_name.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlockedName {
  /// Returns a new [BlockedName] instance.
  BlockedName({

    required  this.name,

    required  this.since,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Unix seconds
  @JsonKey(
    
    name: r'since',
    required: true,
    includeIfNull: true,
  )


  final int? since;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BlockedName &&
      other.name == name &&
      other.since == since;

    @override
    int get hashCode =>
        name.hashCode +
        (since == null ? 0 : since.hashCode);

  factory BlockedName.fromJson(Map<String, dynamic> json) => _$BlockedNameFromJson(json);

  Map<String, dynamic> toJson() => _$BlockedNameToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

