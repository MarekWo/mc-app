//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_login_params.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterLoginParams {
  /// Returns a new [RepeaterLoginParams] instance.
  RepeaterLoginParams({

     this.password,

    required  this.publicKey,

     this.save,
  });

      /// Absent or null: the saved one (for a room not in the list: the one of /rooms); none saved: 409 password_required. Empty: blank, which works when the node knows us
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



      /// Keep it (sealed) once the login worked; adds the node to the list. Not kept when a room granted only the guest role
  @JsonKey(
    
    name: r'save',
    required: false,
    includeIfNull: false,
  )


  final bool? save;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterLoginParams &&
      other.password == password &&
      other.publicKey == publicKey &&
      other.save == save;

    @override
    int get hashCode =>
        (password == null ? 0 : password.hashCode) +
        publicKey.hashCode +
        save.hashCode;

  factory RepeaterLoginParams.fromJson(Map<String, dynamic> json) => _$RepeaterLoginParamsFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterLoginParamsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

