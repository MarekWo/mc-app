// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_stats_storage.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioStatsStorageCWProxy {
  RadioStatsStorage totalKb(num? totalKb);

  RadioStatsStorage usedKb(num? usedKb);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsStorage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsStorage(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsStorage call({num? totalKb, num? usedKb});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioStatsStorage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioStatsStorage.copyWith.fieldName(...)`
class _$RadioStatsStorageCWProxyImpl implements _$RadioStatsStorageCWProxy {
  const _$RadioStatsStorageCWProxyImpl(this._value);

  final RadioStatsStorage _value;

  @override
  RadioStatsStorage totalKb(num? totalKb) => this(totalKb: totalKb);

  @override
  RadioStatsStorage usedKb(num? usedKb) => this(usedKb: usedKb);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioStatsStorage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioStatsStorage(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioStatsStorage call({
    Object? totalKb = const $CopyWithPlaceholder(),
    Object? usedKb = const $CopyWithPlaceholder(),
  }) {
    return RadioStatsStorage(
      totalKb: totalKb == const $CopyWithPlaceholder()
          ? _value.totalKb
          // ignore: cast_nullable_to_non_nullable
          : totalKb as num?,
      usedKb: usedKb == const $CopyWithPlaceholder()
          ? _value.usedKb
          // ignore: cast_nullable_to_non_nullable
          : usedKb as num?,
    );
  }
}

extension $RadioStatsStorageCopyWith on RadioStatsStorage {
  /// Returns a callable class that can be used as follows: `instanceOfRadioStatsStorage.copyWith(...)` or like so:`instanceOfRadioStatsStorage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioStatsStorageCWProxy get copyWith =>
      _$RadioStatsStorageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioStatsStorage _$RadioStatsStorageFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RadioStatsStorage',
      json,
      ($checkedConvert) {
        $checkKeys(json, requiredKeys: const ['total_kb', 'used_kb']);
        final val = RadioStatsStorage(
          totalKb: $checkedConvert('total_kb', (v) => v as num?),
          usedKb: $checkedConvert('used_kb', (v) => v as num?),
        );
        return val;
      },
      fieldKeyMap: const {'totalKb': 'total_kb', 'usedKb': 'used_kb'},
    );

Map<String, dynamic> _$RadioStatsStorageToJson(RadioStatsStorage instance) =>
    <String, dynamic>{'total_kb': instance.totalKb, 'used_kb': instance.usedKb};
