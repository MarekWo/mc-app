//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterUpdate {
  /// Returns a new [RepeaterUpdate] instance.
  RepeaterUpdate({

    required  this.password,
  });

      /// Write-only; at most 15 bytes, as the firmware keeps them. Null or empty: none is saved
  @JsonKey(
    
    name: r'password',
    required: true,
    includeIfNull: true,
  )


  final String? password;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterUpdate &&
      other.password == password;

    @override
    int get hashCode =>
        (password == null ? 0 : password.hashCode);

  factory RepeaterUpdate.fromJson(Map<String, dynamic> json) => _$RepeaterUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

