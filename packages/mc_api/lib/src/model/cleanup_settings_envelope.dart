//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/cleanup_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_settings_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupSettingsEnvelope {
  /// Returns a new [CleanupSettingsEnvelope] instance.
  CleanupSettingsEnvelope({

    required  this.settings,
  });

  @JsonKey(
    
    name: r'settings',
    required: true,
    includeIfNull: false,
  )


  final CleanupSettings settings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupSettingsEnvelope &&
      other.settings == settings;

    @override
    int get hashCode =>
        settings.hashCode;

  factory CleanupSettingsEnvelope.fromJson(Map<String, dynamic> json) => _$CleanupSettingsEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupSettingsEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

