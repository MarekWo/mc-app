// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_regions_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterRegionsResultCWProxy {
  RepeaterRegionsResult defaultKnown(bool defaultKnown);

  RepeaterRegionsResult defaultScope(String? defaultScope);

  RepeaterRegionsResult entries(List<RepeaterRegion> entries);

  RepeaterRegionsResult truncated(bool truncated);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionsResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionsResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionsResult call({
    bool defaultKnown,
    String? defaultScope,
    List<RepeaterRegion> entries,
    bool truncated,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterRegionsResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterRegionsResult.copyWith.fieldName(...)`
class _$RepeaterRegionsResultCWProxyImpl
    implements _$RepeaterRegionsResultCWProxy {
  const _$RepeaterRegionsResultCWProxyImpl(this._value);

  final RepeaterRegionsResult _value;

  @override
  RepeaterRegionsResult defaultKnown(bool defaultKnown) =>
      this(defaultKnown: defaultKnown);

  @override
  RepeaterRegionsResult defaultScope(String? defaultScope) =>
      this(defaultScope: defaultScope);

  @override
  RepeaterRegionsResult entries(List<RepeaterRegion> entries) =>
      this(entries: entries);

  @override
  RepeaterRegionsResult truncated(bool truncated) => this(truncated: truncated);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionsResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionsResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionsResult call({
    Object? defaultKnown = const $CopyWithPlaceholder(),
    Object? defaultScope = const $CopyWithPlaceholder(),
    Object? entries = const $CopyWithPlaceholder(),
    Object? truncated = const $CopyWithPlaceholder(),
  }) {
    return RepeaterRegionsResult(
      defaultKnown: defaultKnown == const $CopyWithPlaceholder()
          ? _value.defaultKnown
          // ignore: cast_nullable_to_non_nullable
          : defaultKnown as bool,
      defaultScope: defaultScope == const $CopyWithPlaceholder()
          ? _value.defaultScope
          // ignore: cast_nullable_to_non_nullable
          : defaultScope as String?,
      entries: entries == const $CopyWithPlaceholder()
          ? _value.entries
          // ignore: cast_nullable_to_non_nullable
          : entries as List<RepeaterRegion>,
      truncated: truncated == const $CopyWithPlaceholder()
          ? _value.truncated
          // ignore: cast_nullable_to_non_nullable
          : truncated as bool,
    );
  }
}

extension $RepeaterRegionsResultCopyWith on RepeaterRegionsResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterRegionsResult.copyWith(...)` or like so:`instanceOfRepeaterRegionsResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterRegionsResultCWProxy get copyWith =>
      _$RepeaterRegionsResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterRegionsResult _$RepeaterRegionsResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterRegionsResult',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'default_known',
        'default_scope',
        'entries',
        'truncated',
      ],
    );
    final val = RepeaterRegionsResult(
      defaultKnown: $checkedConvert('default_known', (v) => v as bool),
      defaultScope: $checkedConvert('default_scope', (v) => v as String?),
      entries: $checkedConvert(
        'entries',
        (v) => (v as List<dynamic>)
            .map((e) => RepeaterRegion.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      truncated: $checkedConvert('truncated', (v) => v as bool),
    );
    return val;
  },
  fieldKeyMap: const {
    'defaultKnown': 'default_known',
    'defaultScope': 'default_scope',
  },
);

Map<String, dynamic> _$RepeaterRegionsResultToJson(
  RepeaterRegionsResult instance,
) => <String, dynamic>{
  'default_known': instance.defaultKnown,
  'default_scope': instance.defaultScope,
  'entries': instance.entries.map((e) => e.toJson()).toList(),
  'truncated': instance.truncated,
};
