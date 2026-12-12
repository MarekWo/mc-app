//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/observer_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_settings_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverSettingsEnvelope {
  /// Returns a new [ObserverSettingsEnvelope] instance.
  ObserverSettingsEnvelope({

    required  this.settings,
  });

  @JsonKey(
    
    name: r'settings',
    required: true,
    includeIfNull: false,
  )


  final ObserverSettings settings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverSettingsEnvelope &&
      other.settings == settings;

    @override
    int get hashCode =>
        settings.hashCode;

  factory ObserverSettingsEnvelope.fromJson(Map<String, dynamic> json) => _$ObserverSettingsEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverSettingsEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

