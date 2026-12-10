//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater_session.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_session_info.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSessionInfo {
  /// Returns a new [RepeaterSessionInfo] instance.
  RepeaterSessionInfo({

    required  this.name,

    required  this.publicKey,

    required  this.saved,

    required  this.session,

    required  this.type,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;



      /// In the list of GET /repeaters
  @JsonKey(
    
    name: r'saved',
    required: true,
    includeIfNull: false,
  )


  final bool saved;



  @JsonKey(
    
    name: r'session',
    required: true,
    includeIfNull: false,
  )


  final RepeaterSession session;



      /// 2 repeater, 3 room server
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterSessionInfoTypeEnum.unknownDefaultOpenApi,
  )


  final RepeaterSessionInfoTypeEnum type;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSessionInfo &&
      other.name == name &&
      other.publicKey == publicKey &&
      other.saved == saved &&
      other.session == session &&
      other.type == type;

    @override
    int get hashCode =>
        name.hashCode +
        publicKey.hashCode +
        saved.hashCode +
        session.hashCode +
        type.hashCode;

  factory RepeaterSessionInfo.fromJson(Map<String, dynamic> json) => _$RepeaterSessionInfoFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSessionInfoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// 2 repeater, 3 room server
enum RepeaterSessionInfoTypeEnum {
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const RepeaterSessionInfoTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


