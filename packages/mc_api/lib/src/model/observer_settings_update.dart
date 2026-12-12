//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_settings_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverSettingsUpdate {
  /// Returns a new [ObserverSettingsUpdate] instance.
  ObserverSettingsUpdate({

     this.advertIntervalHours,

     this.enabled,

     this.iata,
  });

      /// 0..8760
  @JsonKey(
    
    name: r'advert_interval_hours',
    required: false,
    includeIfNull: false,
  )


  final int? advertIntervalHours;



  @JsonKey(
    
    name: r'enabled',
    required: false,
    includeIfNull: false,
  )


  final bool? enabled;



      /// Trimmed and lowercased; empty or 3 letters
  @JsonKey(
    
    name: r'iata',
    required: false,
    includeIfNull: false,
  )


  final String? iata;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverSettingsUpdate &&
      other.advertIntervalHours == advertIntervalHours &&
      other.enabled == enabled &&
      other.iata == iata;

    @override
    int get hashCode =>
        advertIntervalHours.hashCode +
        enabled.hashCode +
        iata.hashCode;

  factory ObserverSettingsUpdate.fromJson(Map<String, dynamic> json) => _$ObserverSettingsUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverSettingsUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

