// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unblock_name.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UnblockNameCWProxy {
  UnblockName name(String name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UnblockName(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UnblockName(...).copyWith(id: 12, name: "My name")
  /// ````
  UnblockName call({String name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUnblockName.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUnblockName.copyWith.fieldName(...)`
class _$UnblockNameCWProxyImpl implements _$UnblockNameCWProxy {
  const _$UnblockNameCWProxyImpl(this._value);

  final UnblockName _value;

  @override
  UnblockName name(String name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UnblockName(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UnblockName(...).copyWith(id: 12, name: "My name")
  /// ````
  UnblockName call({Object? name = const $CopyWithPlaceholder()}) {
    return UnblockName(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $UnblockNameCopyWith on UnblockName {
  /// Returns a callable class that can be used as follows: `instanceOfUnblockName.copyWith(...)` or like so:`instanceOfUnblockName.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UnblockNameCWProxy get copyWith => _$UnblockNameCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UnblockName _$UnblockNameFromJson(Map<String, dynamic> json) => $checkedCreate(
  'UnblockName',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['name']);
    final val = UnblockName(name: $checkedConvert('name', (v) => v as String));
    return val;
  },
);

Map<String, dynamic> _$UnblockNameToJson(UnblockName instance) =>
    <String, dynamic>{'name': instance.name};
