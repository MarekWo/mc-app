//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/observer_broker.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_broker_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverBrokerList {
  /// Returns a new [ObserverBrokerList] instance.
  ObserverBrokerList({

    required  this.brokers,
  });

  @JsonKey(
    
    name: r'brokers',
    required: true,
    includeIfNull: false,
  )


  final List<ObserverBroker> brokers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverBrokerList &&
      other.brokers == brokers;

    @override
    int get hashCode =>
        brokers.hashCode;

  factory ObserverBrokerList.fromJson(Map<String, dynamic> json) => _$ObserverBrokerListFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverBrokerListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

