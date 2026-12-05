//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notify_settings_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotifySettingsUpdate {
  /// Returns a new [NotifySettingsUpdate] instance.
  NotifySettingsUpdate({

     this.enabled,

     this.sound,
  });

  @JsonKey(
    
    name: r'enabled',
    required: false,
    includeIfNull: false,
  )


  final bool? enabled;



  @JsonKey(
    
    name: r'sound',
    required: false,
    includeIfNull: false,
  )


  final bool? sound;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotifySettingsUpdate &&
      other.enabled == enabled &&
      other.sound == sound;

    @override
    int get hashCode =>
        enabled.hashCode +
        sound.hashCode;

  factory NotifySettingsUpdate.fromJson(Map<String, dynamic> json) => _$NotifySettingsUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$NotifySettingsUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

