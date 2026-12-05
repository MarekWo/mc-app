// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_path_order.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SavedPathOrderCWProxy {
  SavedPathOrder ids(List<int> ids);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathOrder(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathOrder(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathOrder call({List<int> ids});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSavedPathOrder.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSavedPathOrder.copyWith.fieldName(...)`
class _$SavedPathOrderCWProxyImpl implements _$SavedPathOrderCWProxy {
  const _$SavedPathOrderCWProxyImpl(this._value);

  final SavedPathOrder _value;

  @override
  SavedPathOrder ids(List<int> ids) => this(ids: ids);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathOrder(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathOrder(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathOrder call({Object? ids = const $CopyWithPlaceholder()}) {
    return SavedPathOrder(
      ids: ids == const $CopyWithPlaceholder()
          ? _value.ids
          // ignore: cast_nullable_to_non_nullable
          : ids as List<int>,
    );
  }
}

extension $SavedPathOrderCopyWith on SavedPathOrder {
  /// Returns a callable class that can be used as follows: `instanceOfSavedPathOrder.copyWith(...)` or like so:`instanceOfSavedPathOrder.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SavedPathOrderCWProxy get copyWith => _$SavedPathOrderCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedPathOrder _$SavedPathOrderFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SavedPathOrder', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['ids']);
      final val = SavedPathOrder(
        ids: $checkedConvert(
          'ids',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SavedPathOrderToJson(SavedPathOrder instance) =>
    <String, dynamic>{'ids': instance.ids};
