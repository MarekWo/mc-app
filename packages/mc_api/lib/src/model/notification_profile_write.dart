//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/notification_profile_write_rules_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_profile_write.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationProfileWrite {
  /// Returns a new [NotificationProfileWrite] instance.
  NotificationProfileWrite({

     this.match,

    required  this.name,

    required  this.rules,
  });

      /// Absent or null: any
  @JsonKey(
    
    name: r'match',
    required: false,
    includeIfNull: false,
  unknownEnumValue: NotificationProfileWriteMatchEnum.unknownDefaultOpenApi,
  )


  final NotificationProfileWriteMatchEnum? match;



      /// Not the one of another profile, whatever the case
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


  final List<NotificationProfileWriteRulesInner> rules;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationProfileWrite &&
      other.match == match &&
      other.name == name &&
      other.rules == rules;

    @override
    int get hashCode =>
        (match == null ? 0 : match.hashCode) +
        name.hashCode +
        rules.hashCode;

  factory NotificationProfileWrite.fromJson(Map<String, dynamic> json) => _$NotificationProfileWriteFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationProfileWriteToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Absent or null: any
enum NotificationProfileWriteMatchEnum {
@JsonValue(r'any')
any(r'any'),
@JsonValue(r'all')
all(r'all'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotificationProfileWriteMatchEnum(this.value);

final String value;

@override
String toString() => value;
}


