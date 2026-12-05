// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterListCWProxy {
  RepeaterList repeaters(List<Repeater> repeaters);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterList(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterList call({List<Repeater> repeaters});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterList.copyWith.fieldName(...)`
class _$RepeaterListCWProxyImpl implements _$RepeaterListCWProxy {
  const _$RepeaterListCWProxyImpl(this._value);

  final RepeaterList _value;

  @override
  RepeaterList repeaters(List<Repeater> repeaters) =>
      this(repeaters: repeaters);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterList(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterList call({Object? repeaters = const $CopyWithPlaceholder()}) {
    return RepeaterList(
      repeaters: repeaters == const $CopyWithPlaceholder()
          ? _value.repeaters
          // ignore: cast_nullable_to_non_nullable
          : repeaters as List<Repeater>,
    );
  }
}

extension $RepeaterListCopyWith on RepeaterList {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterList.copyWith(...)` or like so:`instanceOfRepeaterList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterListCWProxy get copyWith => _$RepeaterListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterList _$RepeaterListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['repeaters']);
      final val = RepeaterList(
        repeaters: $checkedConvert(
          'repeaters',
          (v) => (v as List<dynamic>)
              .map((e) => Repeater.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RepeaterListToJson(RepeaterList instance) =>
    <String, dynamic>{
      'repeaters': instance.repeaters.map((e) => e.toJson()).toList(),
    };
