//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_setting_read.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSettingRead {
  /// Returns a new [RepeaterSettingRead] instance.
  RepeaterSettingRead({

    required  this.error,

    required  this.status,

    required  this.value,
  });

      /// Of a failed field: refused, empty_reply, unexpected_reply, radio_timeout (the node did not answer: a write may have been done), radio_rejected, radio_busy, not_connected, radio_changed, not_on_device, login_required, admin_required, not_tried (an earlier field was not answered, or all that is left would fail), cancelled (not tried), failed
  @JsonKey(
    
    name: r'error',
    required: true,
    includeIfNull: true,
  )


  final String? error;



      /// value: read, see value; unsupported: this firmware or board does not have it; failed: see error. Code generators: the wire string value stays; x-enum-varnames names its constant hasValue
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: RepeaterSettingReadStatusEnum.unknownDefaultOpenApi,
  )


  final RepeaterSettingReadStatusEnum status;



      /// As the CLI writes it
  @JsonKey(
    
    name: r'value',
    required: true,
    includeIfNull: true,
  )


  final String? value;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSettingRead &&
      other.error == error &&
      other.status == status &&
      other.value == value;

    @override
    int get hashCode =>
        (error == null ? 0 : error.hashCode) +
        status.hashCode +
        (value == null ? 0 : value.hashCode);

  factory RepeaterSettingRead.fromJson(Map<String, dynamic> json) => _$RepeaterSettingReadFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSettingReadToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// value: read, see value; unsupported: this firmware or board does not have it; failed: see error. Code generators: the wire string value stays; x-enum-varnames names its constant hasValue
enum RepeaterSettingReadStatusEnum {
@JsonValue(r'value')
hasValue(r'value'),
@JsonValue(r'unsupported')
unsupported(r'unsupported'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const RepeaterSettingReadStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


