// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocked_name.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BlockedNameCWProxy {
  BlockedName name(String name);

  BlockedName since(int? since);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockedName(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockedName(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockedName call({String name, int? since});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBlockedName.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBlockedName.copyWith.fieldName(...)`
class _$BlockedNameCWProxyImpl implements _$BlockedNameCWProxy {
  const _$BlockedNameCWProxyImpl(this._value);

  final BlockedName _value;

  @override
  BlockedName name(String name) => this(name: name);

  @override
  BlockedName since(int? since) => this(since: since);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BlockedName(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BlockedName(...).copyWith(id: 12, name: "My name")
  /// ````
  BlockedName call({
    Object? name = const $CopyWithPlaceholder(),
    Object? since = const $CopyWithPlaceholder(),
  }) {
    return BlockedName(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      since: since == const $CopyWithPlaceholder()
          ? _value.since
          // ignore: cast_nullable_to_non_nullable
          : since as int?,
    );
  }
}

extension $BlockedNameCopyWith on BlockedName {
  /// Returns a callable class that can be used as follows: `instanceOfBlockedName.copyWith(...)` or like so:`instanceOfBlockedName.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BlockedNameCWProxy get copyWith => _$BlockedNameCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockedName _$BlockedNameFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BlockedName', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'since']);
      final val = BlockedName(
        name: $checkedConvert('name', (v) => v as String),
        since: $checkedConvert('since', (v) => (v as num?)?.toInt()),
      );
      return val;
    });

Map<String, dynamic> _$BlockedNameToJson(BlockedName instance) =>
    <String, dynamic>{'name': instance.name, 'since': instance.since};
