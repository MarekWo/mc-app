// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_neighbours_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterNeighboursResultCWProxy {
  RepeaterNeighboursResult fetched(int fetched);

  RepeaterNeighboursResult neighbours(List<RepeaterNeighbour> neighbours);

  RepeaterNeighboursResult total(int total);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighboursResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighboursResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighboursResult call({
    int fetched,
    List<RepeaterNeighbour> neighbours,
    int total,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterNeighboursResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterNeighboursResult.copyWith.fieldName(...)`
class _$RepeaterNeighboursResultCWProxyImpl
    implements _$RepeaterNeighboursResultCWProxy {
  const _$RepeaterNeighboursResultCWProxyImpl(this._value);

  final RepeaterNeighboursResult _value;

  @override
  RepeaterNeighboursResult fetched(int fetched) => this(fetched: fetched);

  @override
  RepeaterNeighboursResult neighbours(List<RepeaterNeighbour> neighbours) =>
      this(neighbours: neighbours);

  @override
  RepeaterNeighboursResult total(int total) => this(total: total);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighboursResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighboursResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighboursResult call({
    Object? fetched = const $CopyWithPlaceholder(),
    Object? neighbours = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return RepeaterNeighboursResult(
      fetched: fetched == const $CopyWithPlaceholder()
          ? _value.fetched
          // ignore: cast_nullable_to_non_nullable
          : fetched as int,
      neighbours: neighbours == const $CopyWithPlaceholder()
          ? _value.neighbours
          // ignore: cast_nullable_to_non_nullable
          : neighbours as List<RepeaterNeighbour>,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
    );
  }
}

extension $RepeaterNeighboursResultCopyWith on RepeaterNeighboursResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterNeighboursResult.copyWith(...)` or like so:`instanceOfRepeaterNeighboursResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterNeighboursResultCWProxy get copyWith =>
      _$RepeaterNeighboursResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterNeighboursResult _$RepeaterNeighboursResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterNeighboursResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fetched', 'neighbours', 'total']);
  final val = RepeaterNeighboursResult(
    fetched: $checkedConvert('fetched', (v) => (v as num).toInt()),
    neighbours: $checkedConvert(
      'neighbours',
      (v) => (v as List<dynamic>)
          .map((e) => RepeaterNeighbour.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    total: $checkedConvert('total', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$RepeaterNeighboursResultToJson(
  RepeaterNeighboursResult instance,
) => <String, dynamic>{
  'fetched': instance.fetched,
  'neighbours': instance.neighbours.map((e) => e.toJson()).toList(),
  'total': instance.total,
};
