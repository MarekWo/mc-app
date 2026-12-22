// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_settings_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupSettingsEnvelopeCWProxy {
  CleanupSettingsEnvelope settings(CleanupSettings settings);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupSettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupSettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupSettingsEnvelope call({CleanupSettings settings});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupSettingsEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupSettingsEnvelope.copyWith.fieldName(...)`
class _$CleanupSettingsEnvelopeCWProxyImpl
    implements _$CleanupSettingsEnvelopeCWProxy {
  const _$CleanupSettingsEnvelopeCWProxyImpl(this._value);

  final CleanupSettingsEnvelope _value;

  @override
  CleanupSettingsEnvelope settings(CleanupSettings settings) =>
      this(settings: settings);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupSettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupSettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupSettingsEnvelope call({
    Object? settings = const $CopyWithPlaceholder(),
  }) {
    return CleanupSettingsEnvelope(
      settings: settings == const $CopyWithPlaceholder()
          ? _value.settings
          // ignore: cast_nullable_to_non_nullable
          : settings as CleanupSettings,
    );
  }
}

extension $CleanupSettingsEnvelopeCopyWith on CleanupSettingsEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupSettingsEnvelope.copyWith(...)` or like so:`instanceOfCleanupSettingsEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupSettingsEnvelopeCWProxy get copyWith =>
      _$CleanupSettingsEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupSettingsEnvelope _$CleanupSettingsEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CleanupSettingsEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['settings']);
  final val = CleanupSettingsEnvelope(
    settings: $checkedConvert(
      'settings',
      (v) => CleanupSettings.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CleanupSettingsEnvelopeToJson(
  CleanupSettingsEnvelope instance,
) => <String, dynamic>{'settings': instance.settings.toJson()};
