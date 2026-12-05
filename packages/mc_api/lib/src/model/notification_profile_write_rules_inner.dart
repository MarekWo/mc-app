//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_profile_write_rules_inner.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationProfileWriteRulesInner {
  /// Returns a new [NotificationProfileWriteRulesInner] instance.
  NotificationProfileWriteRulesInner({

    required  this.type,

     this.value,
  });

      /// The message contains the name of this radio, or value; the name of the sender contains value
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  unknownEnumValue: NotificationProfileWriteRulesInnerTypeEnum.unknownDefaultOpenApi,
  )


  final NotificationProfileWriteRulesInnerTypeEnum type;



      /// Not for mention
  @JsonKey(
    
    name: r'value',
    required: false,
    includeIfNull: false,
  )


  final String? value;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationProfileWriteRulesInner &&
      other.type == type &&
      other.value == value;

    @override
    int get hashCode =>
        type.hashCode +
        (value == null ? 0 : value.hashCode);

  factory NotificationProfileWriteRulesInner.fromJson(Map<String, dynamic> json) => _$NotificationProfileWriteRulesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationProfileWriteRulesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// The message contains the name of this radio, or value; the name of the sender contains value
enum NotificationProfileWriteRulesInnerTypeEnum {
@JsonValue(r'mention')
mention(r'mention'),
@JsonValue(r'text')
text(r'text'),
@JsonValue(r'sender')
sender(r'sender'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotificationProfileWriteRulesInnerTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


