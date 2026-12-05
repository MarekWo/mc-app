// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeviceEnvelopeCWProxy {
  DeviceEnvelope device(Device device);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DeviceEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DeviceEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  DeviceEnvelope call({Device device});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDeviceEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDeviceEnvelope.copyWith.fieldName(...)`
class _$DeviceEnvelopeCWProxyImpl implements _$DeviceEnvelopeCWProxy {
  const _$DeviceEnvelopeCWProxyImpl(this._value);

  final DeviceEnvelope _value;

  @override
  DeviceEnvelope device(Device device) => this(device: device);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DeviceEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DeviceEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  DeviceEnvelope call({Object? device = const $CopyWithPlaceholder()}) {
    return DeviceEnvelope(
      device: device == const $CopyWithPlaceholder()
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as Device,
    );
  }
}

extension $DeviceEnvelopeCopyWith on DeviceEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfDeviceEnvelope.copyWith(...)` or like so:`instanceOfDeviceEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeviceEnvelopeCWProxy get copyWith => _$DeviceEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceEnvelope _$DeviceEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeviceEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['device']);
      final val = DeviceEnvelope(
        device: $checkedConvert(
          'device',
          (v) => Device.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DeviceEnvelopeToJson(DeviceEnvelope instance) =>
    <String, dynamic>{'device': instance.device.toJson()};
