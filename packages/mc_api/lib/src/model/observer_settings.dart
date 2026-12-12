//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverSettings {
  /// Returns a new [ObserverSettings] instance.
  ObserverSettings({

    required  this.advertIntervalHours,

    required  this.enabled,

    required  this.iata,
  });

      /// Send a flood advert every so many hours while enabled; 0: never (0..8760)
  @JsonKey(
    
    name: r'advert_interval_hours',
    required: true,
    includeIfNull: false,
  )


  final int advertIntervalHours;



      /// Capture packets and publish them to the brokers
  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;



      /// Three lowercase letters (airport code of the area) or empty. Brokers whose preset requires_iata need it
  @JsonKey(
    
    name: r'iata',
    required: true,
    includeIfNull: false,
  )


  final String iata;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverSettings &&
      other.advertIntervalHours == advertIntervalHours &&
      other.enabled == enabled &&
      other.iata == iata;

    @override
    int get hashCode =>
        advertIntervalHours.hashCode +
        enabled.hashCode +
        iata.hashCode;

  factory ObserverSettings.fromJson(Map<String, dynamic> json) => _$ObserverSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

