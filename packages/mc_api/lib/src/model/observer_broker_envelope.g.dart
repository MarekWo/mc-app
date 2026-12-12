// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_broker_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverBrokerEnvelopeCWProxy {
  ObserverBrokerEnvelope broker(ObserverBroker broker);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerEnvelope call({ObserverBroker broker});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverBrokerEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverBrokerEnvelope.copyWith.fieldName(...)`
class _$ObserverBrokerEnvelopeCWProxyImpl
    implements _$ObserverBrokerEnvelopeCWProxy {
  const _$ObserverBrokerEnvelopeCWProxyImpl(this._value);

  final ObserverBrokerEnvelope _value;

  @override
  ObserverBrokerEnvelope broker(ObserverBroker broker) => this(broker: broker);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerEnvelope call({Object? broker = const $CopyWithPlaceholder()}) {
    return ObserverBrokerEnvelope(
      broker: broker == const $CopyWithPlaceholder()
          ? _value.broker
          // ignore: cast_nullable_to_non_nullable
          : broker as ObserverBroker,
    );
  }
}

extension $ObserverBrokerEnvelopeCopyWith on ObserverBrokerEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfObserverBrokerEnvelope.copyWith(...)` or like so:`instanceOfObserverBrokerEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverBrokerEnvelopeCWProxy get copyWith =>
      _$ObserverBrokerEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverBrokerEnvelope _$ObserverBrokerEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ObserverBrokerEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['broker']);
  final val = ObserverBrokerEnvelope(
    broker: $checkedConvert(
      'broker',
      (v) => ObserverBroker.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ObserverBrokerEnvelopeToJson(
  ObserverBrokerEnvelope instance,
) => <String, dynamic>{'broker': instance.broker.toJson()};
