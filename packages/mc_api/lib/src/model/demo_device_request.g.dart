// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'demo_device_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DemoDeviceRequestCWProxy {
  DemoDeviceRequest deviceName(String? deviceName);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DemoDeviceRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DemoDeviceRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  DemoDeviceRequest call({String? deviceName});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDemoDeviceRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDemoDeviceRequest.copyWith.fieldName(...)`
class _$DemoDeviceRequestCWProxyImpl implements _$DemoDeviceRequestCWProxy {
  const _$DemoDeviceRequestCWProxyImpl(this._value);

  final DemoDeviceRequest _value;

  @override
  DemoDeviceRequest deviceName(String? deviceName) =>
      this(deviceName: deviceName);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DemoDeviceRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DemoDeviceRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  DemoDeviceRequest call({Object? deviceName = const $CopyWithPlaceholder()}) {
    return DemoDeviceRequest(
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
    );
  }
}

extension $DemoDeviceRequestCopyWith on DemoDeviceRequest {
  /// Returns a callable class that can be used as follows: `instanceOfDemoDeviceRequest.copyWith(...)` or like so:`instanceOfDemoDeviceRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DemoDeviceRequestCWProxy get copyWith =>
      _$DemoDeviceRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DemoDeviceRequest _$DemoDeviceRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DemoDeviceRequest', json, ($checkedConvert) {
      final val = DemoDeviceRequest(
        deviceName: $checkedConvert('device_name', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'deviceName': 'device_name'});

Map<String, dynamic> _$DemoDeviceRequestToJson(DemoDeviceRequest instance) =>
    <String, dynamic>{'device_name': ?instance.deviceName};
