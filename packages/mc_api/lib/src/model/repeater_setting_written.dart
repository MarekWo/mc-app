//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_setting_written.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSettingWritten {
  /// Returns a new [RepeaterSettingWritten] instance.
  RepeaterSettingWritten({

    required  this.error,

    required  this.message,

    required  this.status,
  });

      /// Of a failed field: refused, empty_reply, unexpected_reply, radio_timeout (the node did not answer: a write may have been done), radio_rejected, radio_busy, not_connected, radio_changed, not_on_device, login_required, admin_required, not_tried (an earlier field was not answered, or all that is left would fail), cancelled (not tried), failed
  @JsonKey(
    
    name: r'error',
    required: true,
    includeIfNull: true,
  )


  final String? error;



      /// What the node said, for people
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: true,
  )


  final String? message;



      /// By the reply of the node; nothing is read back. An unsupported one may be stored all the same
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterSettingWrittenStatusEnum.unknownDefaultOpenApi,
  )


  final RepeaterSettingWrittenStatusEnum status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSettingWritten &&
      other.error == error &&
      other.message == message &&
      other.status == status;

    @override
    int get hashCode =>
        (error == null ? 0 : error.hashCode) +
        (message == null ? 0 : message.hashCode) +
        status.hashCode;

  factory RepeaterSettingWritten.fromJson(Map<String, dynamic> json) => _$RepeaterSettingWrittenFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSettingWrittenToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// By the reply of the node; nothing is read back. An unsupported one may be stored all the same
enum RepeaterSettingWrittenStatusEnum {
@JsonValue(r'applied')
applied(r'applied'),
@JsonValue(r'reboot_required')
rebootRequired(r'reboot_required'),
@JsonValue(r'unsupported')
unsupported(r'unsupported'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterSettingWrittenStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


