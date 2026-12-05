//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_profile_rules_inner.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationProfileRulesInner {
  /// Returns a new [NotificationProfileRulesInner] instance.
  NotificationProfileRulesInner({

    required  this.type,

     this.value,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: NotificationProfileRulesInnerTypeEnum.unknownDefaultOpenApi,
  )


  final NotificationProfileRulesInnerTypeEnum type;



  @JsonKey(
    
    name: r'value',
    required: false,
    includeIfNull: false,
  )


  final String? value;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationProfileRulesInner &&
      other.type == type &&
      other.value == value;

    @override
    int get hashCode =>
        type.hashCode +
        value.hashCode;

  factory NotificationProfileRulesInner.fromJson(Map<String, dynamic> json) => _$NotificationProfileRulesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationProfileRulesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum NotificationProfileRulesInnerTypeEnum {
@JsonValue(r'mention')
mention(r'mention'),
@JsonValue(r'text')
text(r'text'),
@JsonValue(r'sender')
sender(r'sender'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotificationProfileRulesInnerTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


