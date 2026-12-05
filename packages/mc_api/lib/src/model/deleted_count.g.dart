// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deleted_count.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeletedCountCWProxy {
  DeletedCount deleted(int deleted);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DeletedCount(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DeletedCount(...).copyWith(id: 12, name: "My name")
  /// ````
  DeletedCount call({int deleted});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDeletedCount.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDeletedCount.copyWith.fieldName(...)`
class _$DeletedCountCWProxyImpl implements _$DeletedCountCWProxy {
  const _$DeletedCountCWProxyImpl(this._value);

  final DeletedCount _value;

  @override
  DeletedCount deleted(int deleted) => this(deleted: deleted);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DeletedCount(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DeletedCount(...).copyWith(id: 12, name: "My name")
  /// ````
  DeletedCount call({Object? deleted = const $CopyWithPlaceholder()}) {
    return DeletedCount(
      deleted: deleted == const $CopyWithPlaceholder()
          ? _value.deleted
          // ignore: cast_nullable_to_non_nullable
          : deleted as int,
    );
  }
}

extension $DeletedCountCopyWith on DeletedCount {
  /// Returns a callable class that can be used as follows: `instanceOfDeletedCount.copyWith(...)` or like so:`instanceOfDeletedCount.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeletedCountCWProxy get copyWith => _$DeletedCountCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeletedCount _$DeletedCountFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeletedCount', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['deleted']);
      final val = DeletedCount(
        deleted: $checkedConvert('deleted', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$DeletedCountToJson(DeletedCount instance) =>
    <String, dynamic>{'deleted': instance.deleted};
