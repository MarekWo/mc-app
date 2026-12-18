// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_owner_info_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterOwnerInfoResultCWProxy {
  RepeaterOwnerInfoResult firmwareVersion(String firmwareVersion);

  RepeaterOwnerInfoResult name(String name);

  RepeaterOwnerInfoResult owner(String owner);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterOwnerInfoResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterOwnerInfoResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterOwnerInfoResult call({
    String firmwareVersion,
    String name,
    String owner,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterOwnerInfoResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterOwnerInfoResult.copyWith.fieldName(...)`
class _$RepeaterOwnerInfoResultCWProxyImpl
    implements _$RepeaterOwnerInfoResultCWProxy {
  const _$RepeaterOwnerInfoResultCWProxyImpl(this._value);

  final RepeaterOwnerInfoResult _value;

  @override
  RepeaterOwnerInfoResult firmwareVersion(String firmwareVersion) =>
      this(firmwareVersion: firmwareVersion);

  @override
  RepeaterOwnerInfoResult name(String name) => this(name: name);

  @override
  RepeaterOwnerInfoResult owner(String owner) => this(owner: owner);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterOwnerInfoResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterOwnerInfoResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterOwnerInfoResult call({
    Object? firmwareVersion = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? owner = const $CopyWithPlaceholder(),
  }) {
    return RepeaterOwnerInfoResult(
      firmwareVersion: firmwareVersion == const $CopyWithPlaceholder()
          ? _value.firmwareVersion
          // ignore: cast_nullable_to_non_nullable
          : firmwareVersion as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      owner: owner == const $CopyWithPlaceholder()
          ? _value.owner
          // ignore: cast_nullable_to_non_nullable
          : owner as String,
    );
  }
}

extension $RepeaterOwnerInfoResultCopyWith on RepeaterOwnerInfoResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterOwnerInfoResult.copyWith(...)` or like so:`instanceOfRepeaterOwnerInfoResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterOwnerInfoResultCWProxy get copyWith =>
      _$RepeaterOwnerInfoResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterOwnerInfoResult _$RepeaterOwnerInfoResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterOwnerInfoResult',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['firmware_version', 'name', 'owner']);
    final val = RepeaterOwnerInfoResult(
      firmwareVersion: $checkedConvert('firmware_version', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      owner: $checkedConvert('owner', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {'firmwareVersion': 'firmware_version'},
);

Map<String, dynamic> _$RepeaterOwnerInfoResultToJson(
  RepeaterOwnerInfoResult instance,
) => <String, dynamic>{
  'firmware_version': instance.firmwareVersion,
  'name': instance.name,
  'owner': instance.owner,
};
