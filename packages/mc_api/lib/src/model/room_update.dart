//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RoomUpdate {
  /// Returns a new [RoomUpdate] instance.
  RoomUpdate({

     this.autoLogin,

     this.muted,

     this.password,

     this.viewers,
  });

  @JsonKey(
    
    name: r'auto_login',
    required: false,
    includeIfNull: false,
  )


  final bool? autoLogin;



  @JsonKey(
    
    name: r'muted',
    required: false,
    includeIfNull: false,
  )


  final bool? muted;



      /// Write-only; null or empty forgets the saved one
  @JsonKey(
    
    name: r'password',
    required: false,
    includeIfNull: false,
  )


  final String? password;



  @JsonKey(
    
    name: r'viewers',
    required: false,
    includeIfNull: false,
  unknownEnumValue: RoomUpdateViewersEnum.unknownDefaultOpenApi,
  )


  final RoomUpdateViewersEnum? viewers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RoomUpdate &&
      other.autoLogin == autoLogin &&
      other.muted == muted &&
      other.password == password &&
      other.viewers == viewers;

    @override
    int get hashCode =>
        autoLogin.hashCode +
        muted.hashCode +
        (password == null ? 0 : password.hashCode) +
        viewers.hashCode;

  factory RoomUpdate.fromJson(Map<String, dynamic> json) => _$RoomUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$RoomUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum RoomUpdateViewersEnum {
@JsonValue(r'hidden')
hidden(r'hidden'),
@JsonValue(r'read')
read(r'read'),
@JsonValue(r'post')
post(r'post'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RoomUpdateViewersEnum(this.value);

final String value;

@override
String toString() => value;
}


