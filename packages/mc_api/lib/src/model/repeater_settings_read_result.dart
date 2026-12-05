//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater_setting_read.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_settings_read_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSettingsReadResult {
  /// Returns a new [RepeaterSettingsReadResult] instance.
  RepeaterSettingsReadResult({

    required  this.fields,
  });

  @JsonKey(
    
    name: r'fields',
    required: true,
    includeIfNull: false,
  )


  final Map<String, RepeaterSettingRead> fields;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSettingsReadResult &&
      other.fields == fields;

    @override
    int get hashCode =>
        fields.hashCode;

  factory RepeaterSettingsReadResult.fromJson(Map<String, dynamic> json) => _$RepeaterSettingsReadResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSettingsReadResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

