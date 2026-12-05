// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioEnvelopeCWProxy {
  RadioEnvelope device(Radio device);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioEnvelope call({Radio device});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioEnvelope.copyWith.fieldName(...)`
class _$RadioEnvelopeCWProxyImpl implements _$RadioEnvelopeCWProxy {
  const _$RadioEnvelopeCWProxyImpl(this._value);

  final RadioEnvelope _value;

  @override
  RadioEnvelope device(Radio device) => this(device: device);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioEnvelope call({Object? device = const $CopyWithPlaceholder()}) {
    return RadioEnvelope(
      device: device == const $CopyWithPlaceholder()
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as Radio,
    );
  }
}

extension $RadioEnvelopeCopyWith on RadioEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfRadioEnvelope.copyWith(...)` or like so:`instanceOfRadioEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioEnvelopeCWProxy get copyWith => _$RadioEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioEnvelope _$RadioEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RadioEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['device']);
      final val = RadioEnvelope(
        device: $checkedConvert(
          'device',
          (v) => Radio.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RadioEnvelopeToJson(RadioEnvelope instance) =>
    <String, dynamic>{'device': instance.device.toJson()};
