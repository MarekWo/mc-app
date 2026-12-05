//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/notify_settings_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notify_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotifySettings {
  /// Returns a new [NotifySettings] instance.
  NotifySettings({

    required  this.settings,
  });

  @JsonKey(
    
    name: r'settings',
    required: true,
    includeIfNull: false,
  )


  final NotifySettingsSettings settings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotifySettings &&
      other.settings == settings;

    @override
    int get hashCode =>
        settings.hashCode;

  factory NotifySettings.fromJson(Map<String, dynamic> json) => _$NotifySettingsFromJson(json);

  Map<String, dynamic> toJson() => _$NotifySettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

