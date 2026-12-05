//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/notification_profile_rules_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_profile.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationProfile {
  /// Returns a new [NotificationProfile] instance.
  NotificationProfile({

    required  this.id,

    required  this.match,

    required  this.name,

    required  this.rules,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'match',
    required: true,
    includeIfNull: false,
  unknownEnumValue: NotificationProfileMatchEnum.unknownDefaultOpenApi,
  )


  final NotificationProfileMatchEnum match;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'rules',
    required: true,
    includeIfNull: false,
  )


  final List<NotificationProfileRulesInner> rules;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationProfile &&
      other.id == id &&
      other.match == match &&
      other.name == name &&
      other.rules == rules;

    @override
    int get hashCode =>
        id.hashCode +
        match.hashCode +
        name.hashCode +
        rules.hashCode;

  factory NotificationProfile.fromJson(Map<String, dynamic> json) => _$NotificationProfileFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationProfileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum NotificationProfileMatchEnum {
@JsonValue(r'any')
any(r'any'),
@JsonValue(r'all')
all(r'all'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotificationProfileMatchEnum(this.value);

final String value;

@override
String toString() => value;
}


