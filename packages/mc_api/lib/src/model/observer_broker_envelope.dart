//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/observer_broker.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'observer_broker_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ObserverBrokerEnvelope {
  /// Returns a new [ObserverBrokerEnvelope] instance.
  ObserverBrokerEnvelope({

    required  this.broker,
  });

  @JsonKey(
    
    name: r'broker',
    required: true,
    includeIfNull: false,
  )


  final ObserverBroker broker;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ObserverBrokerEnvelope &&
      other.broker == broker;

    @override
    int get hashCode =>
        broker.hashCode;

  factory ObserverBrokerEnvelope.fromJson(Map<String, dynamic> json) => _$ObserverBrokerEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$ObserverBrokerEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

