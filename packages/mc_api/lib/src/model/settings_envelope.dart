//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsEnvelope {
  /// Returns a new [SettingsEnvelope] instance.
  SettingsEnvelope({

    required  this.settings,
  });

  @JsonKey(
    
    name: r'settings',
    required: true,
    includeIfNull: false,
  )


  final Settings settings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SettingsEnvelope &&
      other.settings == settings;

    @override
    int get hashCode =>
        settings.hashCode;

  factory SettingsEnvelope.fromJson(Map<String, dynamic> json) => _$SettingsEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

