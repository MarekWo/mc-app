// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SettingsEnvelopeCWProxy {
  SettingsEnvelope settings(Settings settings);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsEnvelope call({Settings settings});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSettingsEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSettingsEnvelope.copyWith.fieldName(...)`
class _$SettingsEnvelopeCWProxyImpl implements _$SettingsEnvelopeCWProxy {
  const _$SettingsEnvelopeCWProxyImpl(this._value);

  final SettingsEnvelope _value;

  @override
  SettingsEnvelope settings(Settings settings) => this(settings: settings);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  SettingsEnvelope call({Object? settings = const $CopyWithPlaceholder()}) {
    return SettingsEnvelope(
      settings: settings == const $CopyWithPlaceholder()
          ? _value.settings
          // ignore: cast_nullable_to_non_nullable
          : settings as Settings,
    );
  }
}

extension $SettingsEnvelopeCopyWith on SettingsEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfSettingsEnvelope.copyWith(...)` or like so:`instanceOfSettingsEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SettingsEnvelopeCWProxy get copyWith => _$SettingsEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettingsEnvelope _$SettingsEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SettingsEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['settings']);
      final val = SettingsEnvelope(
        settings: $checkedConvert(
          'settings',
          (v) => Settings.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SettingsEnvelopeToJson(SettingsEnvelope instance) =>
    <String, dynamic>{'settings': instance.settings.toJson()};
