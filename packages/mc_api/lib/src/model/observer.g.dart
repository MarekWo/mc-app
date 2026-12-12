// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverCWProxy {
  Observer brokers(List<ObserverBroker> brokers);

  Observer presets(List<ObserverPreset> presets);

  Observer settings(ObserverSettings settings);

  Observer status(ObserverStatus status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Observer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Observer(...).copyWith(id: 12, name: "My name")
  /// ````
  Observer call({
    List<ObserverBroker> brokers,
    List<ObserverPreset> presets,
    ObserverSettings settings,
    ObserverStatus status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserver.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserver.copyWith.fieldName(...)`
class _$ObserverCWProxyImpl implements _$ObserverCWProxy {
  const _$ObserverCWProxyImpl(this._value);

  final Observer _value;

  @override
  Observer brokers(List<ObserverBroker> brokers) => this(brokers: brokers);

  @override
  Observer presets(List<ObserverPreset> presets) => this(presets: presets);

  @override
  Observer settings(ObserverSettings settings) => this(settings: settings);

  @override
  Observer status(ObserverStatus status) => this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Observer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Observer(...).copyWith(id: 12, name: "My name")
  /// ````
  Observer call({
    Object? brokers = const $CopyWithPlaceholder(),
    Object? presets = const $CopyWithPlaceholder(),
    Object? settings = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return Observer(
      brokers: brokers == const $CopyWithPlaceholder()
          ? _value.brokers
          // ignore: cast_nullable_to_non_nullable
          : brokers as List<ObserverBroker>,
      presets: presets == const $CopyWithPlaceholder()
          ? _value.presets
          // ignore: cast_nullable_to_non_nullable
          : presets as List<ObserverPreset>,
      settings: settings == const $CopyWithPlaceholder()
          ? _value.settings
          // ignore: cast_nullable_to_non_nullable
          : settings as ObserverSettings,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ObserverStatus,
    );
  }
}

extension $ObserverCopyWith on Observer {
  /// Returns a callable class that can be used as follows: `instanceOfObserver.copyWith(...)` or like so:`instanceOfObserver.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverCWProxy get copyWith => _$ObserverCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Observer _$ObserverFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Observer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['brokers', 'presets', 'settings', 'status'],
      );
      final val = Observer(
        brokers: $checkedConvert(
          'brokers',
          (v) => (v as List<dynamic>)
              .map((e) => ObserverBroker.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        presets: $checkedConvert(
          'presets',
          (v) => (v as List<dynamic>)
              .map((e) => ObserverPreset.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        settings: $checkedConvert(
          'settings',
          (v) => ObserverSettings.fromJson(v as Map<String, dynamic>),
        ),
        status: $checkedConvert(
          'status',
          (v) => ObserverStatus.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ObserverToJson(Observer instance) => <String, dynamic>{
  'brokers': instance.brokers.map((e) => e.toJson()).toList(),
  'presets': instance.presets.map((e) => e.toJson()).toList(),
  'settings': instance.settings.toJson(),
  'status': instance.status.toJson(),
};
