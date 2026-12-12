//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/observer_broker.dart';
import 'package:mc_api/src/model/observer_status.dart';
import 'package:mc_api/src/model/observer_preset.dart';
import 'package:mc_api/src/model/observer_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Observer {
  /// Returns a new [Observer] instance.
  Observer({

    required  this.brokers,

    required  this.presets,

    required  this.settings,

    required  this.status,
  });

  @JsonKey(
    
    name: r'brokers',
    required: true,
    includeIfNull: false,
  )


  final List<ObserverBroker> brokers;



      /// Brokers the server knows how to log in to; the list grows with server releases
  @JsonKey(
    
    name: r'presets',
    required: true,
    includeIfNull: false,
  )


  final List<ObserverPreset> presets;



  @JsonKey(
    
    name: r'settings',
    required: true,
    includeIfNull: false,
  )


  final ObserverSettings settings;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final ObserverStatus status;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Observer &&
      other.brokers == brokers &&
      other.presets == presets &&
      other.settings == settings &&
      other.status == status;

    @override
    int get hashCode =>
        brokers.hashCode +
        presets.hashCode +
        settings.hashCode +
        status.hashCode;

  factory Observer.fromJson(Map<String, dynamic> json) => _$ObserverFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

