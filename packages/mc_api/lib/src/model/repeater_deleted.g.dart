// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_deleted.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterDeletedCWProxy {
  RepeaterDeleted deleted(String deleted);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterDeleted call({String deleted});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterDeleted.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterDeleted.copyWith.fieldName(...)`
class _$RepeaterDeletedCWProxyImpl implements _$RepeaterDeletedCWProxy {
  const _$RepeaterDeletedCWProxyImpl(this._value);

  final RepeaterDeleted _value;

  @override
  RepeaterDeleted deleted(String deleted) => this(deleted: deleted);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterDeleted call({Object? deleted = const $CopyWithPlaceholder()}) {
    return RepeaterDeleted(
      deleted: deleted == const $CopyWithPlaceholder()
          ? _value.deleted
          // ignore: cast_nullable_to_non_nullable
          : deleted as String,
    );
  }
}

extension $RepeaterDeletedCopyWith on RepeaterDeleted {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterDeleted.copyWith(...)` or like so:`instanceOfRepeaterDeleted.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterDeletedCWProxy get copyWith => _$RepeaterDeletedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterDeleted _$RepeaterDeletedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterDeleted', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['deleted']);
      final val = RepeaterDeleted(
        deleted: $checkedConvert('deleted', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RepeaterDeletedToJson(RepeaterDeleted instance) =>
    <String, dynamic>{'deleted': instance.deleted};
