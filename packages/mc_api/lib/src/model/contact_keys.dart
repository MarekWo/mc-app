//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_keys.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactKeys {
  /// Returns a new [ContactKeys] instance.
  ContactKeys({

    required  this.publicKeys,
  });

  @JsonKey(
    
    name: r'public_keys',
    required: true,
    includeIfNull: false,
  )


  final List<String> publicKeys;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactKeys &&
      other.publicKeys == publicKeys;

    @override
    int get hashCode =>
        publicKeys.hashCode;

  factory ContactKeys.fromJson(Map<String, dynamic> json) => _$ContactKeysFromJson(json);

  Map<String, dynamic> toJson() => _$ContactKeysToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

