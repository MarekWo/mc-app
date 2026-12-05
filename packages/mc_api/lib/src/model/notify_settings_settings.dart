//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notify_settings_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotifySettingsSettings {
  /// Returns a new [NotifySettingsSettings] instance.
  NotifySettingsSettings({

    required  this.enabled,

    required  this.sound,

    required  this.stored,
  });

  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



  @JsonKey(
    
    name: r'sound',
    required: true,
    includeIfNull: false,
  )


  final bool sound;



      /// False for a browser session or anonymous caller: nothing is stored, the defaults are shown and the switch is the client's own
  @JsonKey(
    
    name: r'stored',
    required: true,
    includeIfNull: false,
  )


  final bool stored;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotifySettingsSettings &&
      other.enabled == enabled &&
      other.sound == sound &&
      other.stored == stored;

    @override
    int get hashCode =>
        enabled.hashCode +
        sound.hashCode +
        stored.hashCode;

  factory NotifySettingsSettings.fromJson(Map<String, dynamic> json) => _$NotifySettingsSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$NotifySettingsSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

