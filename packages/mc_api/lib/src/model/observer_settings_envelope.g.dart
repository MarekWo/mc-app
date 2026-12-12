// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_settings_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverSettingsEnvelopeCWProxy {
  ObserverSettingsEnvelope settings(ObserverSettings settings);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverSettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverSettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverSettingsEnvelope call({ObserverSettings settings});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverSettingsEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverSettingsEnvelope.copyWith.fieldName(...)`
class _$ObserverSettingsEnvelopeCWProxyImpl
    implements _$ObserverSettingsEnvelopeCWProxy {
  const _$ObserverSettingsEnvelopeCWProxyImpl(this._value);

  final ObserverSettingsEnvelope _value;

  @override
  ObserverSettingsEnvelope settings(ObserverSettings settings) =>
      this(settings: settings);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverSettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverSettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverSettingsEnvelope call({
    Object? settings = const $CopyWithPlaceholder(),
  }) {
    return ObserverSettingsEnvelope(
      settings: settings == const $CopyWithPlaceholder()
          ? _value.settings
          // ignore: cast_nullable_to_non_nullable
          : settings as ObserverSettings,
    );
  }
}

extension $ObserverSettingsEnvelopeCopyWith on ObserverSettingsEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfObserverSettingsEnvelope.copyWith(...)` or like so:`instanceOfObserverSettingsEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverSettingsEnvelopeCWProxy get copyWith =>
      _$ObserverSettingsEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverSettingsEnvelope _$ObserverSettingsEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ObserverSettingsEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['settings']);
  final val = ObserverSettingsEnvelope(
    settings: $checkedConvert(
      'settings',
      (v) => ObserverSettings.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ObserverSettingsEnvelopeToJson(
  ObserverSettingsEnvelope instance,
) => <String, dynamic>{'settings': instance.settings.toJson()};
