// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_broker_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverBrokerListCWProxy {
  ObserverBrokerList brokers(List<ObserverBroker> brokers);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerList(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerList call({List<ObserverBroker> brokers});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverBrokerList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverBrokerList.copyWith.fieldName(...)`
class _$ObserverBrokerListCWProxyImpl implements _$ObserverBrokerListCWProxy {
  const _$ObserverBrokerListCWProxyImpl(this._value);

  final ObserverBrokerList _value;

  @override
  ObserverBrokerList brokers(List<ObserverBroker> brokers) =>
      this(brokers: brokers);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerList(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerList call({Object? brokers = const $CopyWithPlaceholder()}) {
    return ObserverBrokerList(
      brokers: brokers == const $CopyWithPlaceholder()
          ? _value.brokers
          // ignore: cast_nullable_to_non_nullable
          : brokers as List<ObserverBroker>,
    );
  }
}

extension $ObserverBrokerListCopyWith on ObserverBrokerList {
  /// Returns a callable class that can be used as follows: `instanceOfObserverBrokerList.copyWith(...)` or like so:`instanceOfObserverBrokerList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverBrokerListCWProxy get copyWith =>
      _$ObserverBrokerListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverBrokerList _$ObserverBrokerListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ObserverBrokerList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['brokers']);
      final val = ObserverBrokerList(
        brokers: $checkedConvert(
          'brokers',
          (v) => (v as List<dynamic>)
              .map((e) => ObserverBroker.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ObserverBrokerListToJson(ObserverBrokerList instance) =>
    <String, dynamic>{
      'brokers': instance.brokers.map((e) => e.toJson()).toList(),
    };
