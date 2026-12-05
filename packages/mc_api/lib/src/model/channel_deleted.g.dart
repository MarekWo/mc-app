// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_deleted.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChannelDeletedCWProxy {
  ChannelDeleted deleted(String deleted);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelDeleted call({String deleted});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChannelDeleted.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChannelDeleted.copyWith.fieldName(...)`
class _$ChannelDeletedCWProxyImpl implements _$ChannelDeletedCWProxy {
  const _$ChannelDeletedCWProxyImpl(this._value);

  final ChannelDeleted _value;

  @override
  ChannelDeleted deleted(String deleted) => this(deleted: deleted);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChannelDeleted(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChannelDeleted(...).copyWith(id: 12, name: "My name")
  /// ````
  ChannelDeleted call({Object? deleted = const $CopyWithPlaceholder()}) {
    return ChannelDeleted(
      deleted: deleted == const $CopyWithPlaceholder()
          ? _value.deleted
          // ignore: cast_nullable_to_non_nullable
          : deleted as String,
    );
  }
}

extension $ChannelDeletedCopyWith on ChannelDeleted {
  /// Returns a callable class that can be used as follows: `instanceOfChannelDeleted.copyWith(...)` or like so:`instanceOfChannelDeleted.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChannelDeletedCWProxy get copyWith => _$ChannelDeletedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChannelDeleted _$ChannelDeletedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChannelDeleted', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['deleted']);
      final val = ChannelDeleted(
        deleted: $checkedConvert('deleted', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ChannelDeletedToJson(ChannelDeleted instance) =>
    <String, dynamic>{'deleted': instance.deleted};
