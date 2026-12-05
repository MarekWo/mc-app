//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'password_change.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasswordChange {
  /// Returns a new [PasswordChange] instance.
  PasswordChange({

    required  this.current,

    required  this.new_,
  });

  @JsonKey(
    
    name: r'current',
    required: true,
    includeIfNull: false,
  )


  final String current;



  @JsonKey(
    
    name: r'new',
    required: true,
    includeIfNull: false,
  )


  final String new_;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasswordChange &&
      other.current == current &&
      other.new_ == new_;

    @override
    int get hashCode =>
        current.hashCode +
        new_.hashCode;

  factory PasswordChange.fromJson(Map<String, dynamic> json) => _$PasswordChangeFromJson(json);

  Map<String, dynamic> toJson() => _$PasswordChangeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

