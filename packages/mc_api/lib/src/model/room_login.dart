//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_login.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomLogin {
  /// Returns a new [RoomLogin] instance.
  RoomLogin({

     this.password,

     this.save,
  });

      /// Absent or null: the saved one (none saved: blank, which resumes an existing ACL entry); empty: blank
  @JsonKey(
    
    name: r'password',
    required: false,
    includeIfNull: false,
  )


  final String? password;



      /// Keep the given password (sealed) for re-logins
  @JsonKey(
    
    name: r'save',
    required: false,
    includeIfNull: false,
  )


  final bool? save;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RoomLogin &&
      other.password == password &&
      other.save == save;

    @override
    int get hashCode =>
        (password == null ? 0 : password.hashCode) +
        save.hashCode;

  factory RoomLogin.fromJson(Map<String, dynamic> json) => _$RoomLoginFromJson(json);

  Map<String, dynamic> toJson() => _$RoomLoginToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

