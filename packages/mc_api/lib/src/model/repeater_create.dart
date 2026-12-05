//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterCreate {
  /// Returns a new [RepeaterCreate] instance.
  RepeaterCreate({

     this.password,

    required  this.publicKey,
  });

      /// Write-only; at most 15 bytes, as the firmware keeps them. Null or empty: none is saved
  @JsonKey(
    
    name: r'password',
    required: false,
    includeIfNull: false,
  )


  final String? password;



      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterCreate &&
      other.password == password &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        (password == null ? 0 : password.hashCode) +
        publicKey.hashCode;

  factory RepeaterCreate.fromJson(Map<String, dynamic> json) => _$RepeaterCreateFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

