// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_firmware.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioFirmwareCWProxy {
  RadioFirmware code(int? code);

  RadioFirmware version(String? version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioFirmware(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioFirmware(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioFirmware call({int? code, String? version});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioFirmware.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioFirmware.copyWith.fieldName(...)`
class _$RadioFirmwareCWProxyImpl implements _$RadioFirmwareCWProxy {
  const _$RadioFirmwareCWProxyImpl(this._value);

  final RadioFirmware _value;

  @override
  RadioFirmware code(int? code) => this(code: code);

  @override
  RadioFirmware version(String? version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioFirmware(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioFirmware(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioFirmware call({
    Object? code = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return RadioFirmware(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as int?,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String?,
    );
  }
}

extension $RadioFirmwareCopyWith on RadioFirmware {
  /// Returns a callable class that can be used as follows: `instanceOfRadioFirmware.copyWith(...)` or like so:`instanceOfRadioFirmware.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioFirmwareCWProxy get copyWith => _$RadioFirmwareCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioFirmware _$RadioFirmwareFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RadioFirmware', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'version']);
      final val = RadioFirmware(
        code: $checkedConvert('code', (v) => (v as num?)?.toInt()),
        version: $checkedConvert('version', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RadioFirmwareToJson(RadioFirmware instance) =>
    <String, dynamic>{'code': instance.code, 'version': instance.version};
