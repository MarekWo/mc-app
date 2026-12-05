// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_region.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterRegionCWProxy {
  RepeaterRegion depth(int depth);

  RepeaterRegion floodAllowed(bool floodAllowed);

  RepeaterRegion isHome(bool isHome);

  RepeaterRegion isRoot(bool isRoot);

  RepeaterRegion name(String name);

  RepeaterRegion parent(String? parent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegion(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegion call({
    int depth,
    bool floodAllowed,
    bool isHome,
    bool isRoot,
    String name,
    String? parent,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterRegion.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterRegion.copyWith.fieldName(...)`
class _$RepeaterRegionCWProxyImpl implements _$RepeaterRegionCWProxy {
  const _$RepeaterRegionCWProxyImpl(this._value);

  final RepeaterRegion _value;

  @override
  RepeaterRegion depth(int depth) => this(depth: depth);

  @override
  RepeaterRegion floodAllowed(bool floodAllowed) =>
      this(floodAllowed: floodAllowed);

  @override
  RepeaterRegion isHome(bool isHome) => this(isHome: isHome);

  @override
  RepeaterRegion isRoot(bool isRoot) => this(isRoot: isRoot);

  @override
  RepeaterRegion name(String name) => this(name: name);

  @override
  RepeaterRegion parent(String? parent) => this(parent: parent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegion(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegion call({
    Object? depth = const $CopyWithPlaceholder(),
    Object? floodAllowed = const $CopyWithPlaceholder(),
    Object? isHome = const $CopyWithPlaceholder(),
    Object? isRoot = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? parent = const $CopyWithPlaceholder(),
  }) {
    return RepeaterRegion(
      depth: depth == const $CopyWithPlaceholder()
          ? _value.depth
          // ignore: cast_nullable_to_non_nullable
          : depth as int,
      floodAllowed: floodAllowed == const $CopyWithPlaceholder()
          ? _value.floodAllowed
          // ignore: cast_nullable_to_non_nullable
          : floodAllowed as bool,
      isHome: isHome == const $CopyWithPlaceholder()
          ? _value.isHome
          // ignore: cast_nullable_to_non_nullable
          : isHome as bool,
      isRoot: isRoot == const $CopyWithPlaceholder()
          ? _value.isRoot
          // ignore: cast_nullable_to_non_nullable
          : isRoot as bool,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      parent: parent == const $CopyWithPlaceholder()
          ? _value.parent
          // ignore: cast_nullable_to_non_nullable
          : parent as String?,
    );
  }
}

extension $RepeaterRegionCopyWith on RepeaterRegion {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterRegion.copyWith(...)` or like so:`instanceOfRepeaterRegion.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterRegionCWProxy get copyWith => _$RepeaterRegionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterRegion _$RepeaterRegionFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RepeaterRegion',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'depth',
            'flood_allowed',
            'is_home',
            'is_root',
            'name',
            'parent',
          ],
        );
        final val = RepeaterRegion(
          depth: $checkedConvert('depth', (v) => (v as num).toInt()),
          floodAllowed: $checkedConvert('flood_allowed', (v) => v as bool),
          isHome: $checkedConvert('is_home', (v) => v as bool),
          isRoot: $checkedConvert('is_root', (v) => v as bool),
          name: $checkedConvert('name', (v) => v as String),
          parent: $checkedConvert('parent', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'floodAllowed': 'flood_allowed',
        'isHome': 'is_home',
        'isRoot': 'is_root',
      },
    );

Map<String, dynamic> _$RepeaterRegionToJson(RepeaterRegion instance) =>
    <String, dynamic>{
      'depth': instance.depth,
      'flood_allowed': instance.floodAllowed,
      'is_home': instance.isHome,
      'is_root': instance.isRoot,
      'name': instance.name,
      'parent': instance.parent,
    };
