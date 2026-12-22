// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_filters.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupFiltersCWProxy {
  CleanupFilters fartherThanKm(num? fartherThanKm);

  CleanupFilters heardOneDay(bool? heardOneDay);

  CleanupFilters nameContains(String? nameContains);

  CleanupFilters nameExcludes(String? nameExcludes);

  CleanupFilters noPosition(bool? noPosition);

  CleanupFilters notHeardDays(int? notHeardDays);

  CleanupFilters sameName(bool? sameName);

  CleanupFilters types(List<CleanupFiltersTypesEnum>? types);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupFilters(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupFilters(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupFilters call({
    num? fartherThanKm,
    bool? heardOneDay,
    String? nameContains,
    String? nameExcludes,
    bool? noPosition,
    int? notHeardDays,
    bool? sameName,
    List<CleanupFiltersTypesEnum>? types,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupFilters.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupFilters.copyWith.fieldName(...)`
class _$CleanupFiltersCWProxyImpl implements _$CleanupFiltersCWProxy {
  const _$CleanupFiltersCWProxyImpl(this._value);

  final CleanupFilters _value;

  @override
  CleanupFilters fartherThanKm(num? fartherThanKm) =>
      this(fartherThanKm: fartherThanKm);

  @override
  CleanupFilters heardOneDay(bool? heardOneDay) =>
      this(heardOneDay: heardOneDay);

  @override
  CleanupFilters nameContains(String? nameContains) =>
      this(nameContains: nameContains);

  @override
  CleanupFilters nameExcludes(String? nameExcludes) =>
      this(nameExcludes: nameExcludes);

  @override
  CleanupFilters noPosition(bool? noPosition) => this(noPosition: noPosition);

  @override
  CleanupFilters notHeardDays(int? notHeardDays) =>
      this(notHeardDays: notHeardDays);

  @override
  CleanupFilters sameName(bool? sameName) => this(sameName: sameName);

  @override
  CleanupFilters types(List<CleanupFiltersTypesEnum>? types) =>
      this(types: types);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupFilters(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupFilters(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupFilters call({
    Object? fartherThanKm = const $CopyWithPlaceholder(),
    Object? heardOneDay = const $CopyWithPlaceholder(),
    Object? nameContains = const $CopyWithPlaceholder(),
    Object? nameExcludes = const $CopyWithPlaceholder(),
    Object? noPosition = const $CopyWithPlaceholder(),
    Object? notHeardDays = const $CopyWithPlaceholder(),
    Object? sameName = const $CopyWithPlaceholder(),
    Object? types = const $CopyWithPlaceholder(),
  }) {
    return CleanupFilters(
      fartherThanKm: fartherThanKm == const $CopyWithPlaceholder()
          ? _value.fartherThanKm
          // ignore: cast_nullable_to_non_nullable
          : fartherThanKm as num?,
      heardOneDay: heardOneDay == const $CopyWithPlaceholder()
          ? _value.heardOneDay
          // ignore: cast_nullable_to_non_nullable
          : heardOneDay as bool?,
      nameContains: nameContains == const $CopyWithPlaceholder()
          ? _value.nameContains
          // ignore: cast_nullable_to_non_nullable
          : nameContains as String?,
      nameExcludes: nameExcludes == const $CopyWithPlaceholder()
          ? _value.nameExcludes
          // ignore: cast_nullable_to_non_nullable
          : nameExcludes as String?,
      noPosition: noPosition == const $CopyWithPlaceholder()
          ? _value.noPosition
          // ignore: cast_nullable_to_non_nullable
          : noPosition as bool?,
      notHeardDays: notHeardDays == const $CopyWithPlaceholder()
          ? _value.notHeardDays
          // ignore: cast_nullable_to_non_nullable
          : notHeardDays as int?,
      sameName: sameName == const $CopyWithPlaceholder()
          ? _value.sameName
          // ignore: cast_nullable_to_non_nullable
          : sameName as bool?,
      types: types == const $CopyWithPlaceholder()
          ? _value.types
          // ignore: cast_nullable_to_non_nullable
          : types as List<CleanupFiltersTypesEnum>?,
    );
  }
}

extension $CleanupFiltersCopyWith on CleanupFilters {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupFilters.copyWith(...)` or like so:`instanceOfCleanupFilters.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupFiltersCWProxy get copyWith => _$CleanupFiltersCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupFilters _$CleanupFiltersFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'CleanupFilters',
      json,
      ($checkedConvert) {
        final val = CleanupFilters(
          fartherThanKm: $checkedConvert('farther_than_km', (v) => v as num?),
          heardOneDay: $checkedConvert('heard_one_day', (v) => v as bool?),
          nameContains: $checkedConvert('name_contains', (v) => v as String?),
          nameExcludes: $checkedConvert('name_excludes', (v) => v as String?),
          noPosition: $checkedConvert('no_position', (v) => v as bool?),
          notHeardDays: $checkedConvert(
            'not_heard_days',
            (v) => (v as num?)?.toInt(),
          ),
          sameName: $checkedConvert('same_name', (v) => v as bool?),
          types: $checkedConvert(
            'types',
            (v) => (v as List<dynamic>?)
                ?.map(
                  (e) => $enumDecode(
                    _$CleanupFiltersTypesEnumEnumMap,
                    e,
                    unknownValue: CleanupFiltersTypesEnum.unknownDefaultOpenApi,
                  ),
                )
                .toList(),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'fartherThanKm': 'farther_than_km',
        'heardOneDay': 'heard_one_day',
        'nameContains': 'name_contains',
        'nameExcludes': 'name_excludes',
        'noPosition': 'no_position',
        'notHeardDays': 'not_heard_days',
        'sameName': 'same_name',
      },
    );

Map<String, dynamic> _$CleanupFiltersToJson(CleanupFilters instance) =>
    <String, dynamic>{
      'farther_than_km': ?instance.fartherThanKm,
      'heard_one_day': ?instance.heardOneDay,
      'name_contains': ?instance.nameContains,
      'name_excludes': ?instance.nameExcludes,
      'no_position': ?instance.noPosition,
      'not_heard_days': ?instance.notHeardDays,
      'same_name': ?instance.sameName,
      'types': ?instance.types
          ?.map((e) => _$CleanupFiltersTypesEnumEnumMap[e]!)
          .toList(),
    };

const _$CleanupFiltersTypesEnumEnumMap = {
  CleanupFiltersTypesEnum.number1: 1,
  CleanupFiltersTypesEnum.number2: 2,
  CleanupFiltersTypesEnum.number3: 3,
  CleanupFiltersTypesEnum.number4: 4,
  CleanupFiltersTypesEnum.unknownDefaultOpenApi: 11184809,
};
