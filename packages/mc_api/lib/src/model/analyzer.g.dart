// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyzer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnalyzerCWProxy {
  Analyzer id(int id);

  Analyzer isDefault(bool isDefault);

  Analyzer isDisabled(bool? isDisabled);

  Analyzer name(String name);

  Analyzer urlTemplate(String urlTemplate);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Analyzer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Analyzer(...).copyWith(id: 12, name: "My name")
  /// ````
  Analyzer call({
    int id,
    bool isDefault,
    bool? isDisabled,
    String name,
    String urlTemplate,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnalyzer.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnalyzer.copyWith.fieldName(...)`
class _$AnalyzerCWProxyImpl implements _$AnalyzerCWProxy {
  const _$AnalyzerCWProxyImpl(this._value);

  final Analyzer _value;

  @override
  Analyzer id(int id) => this(id: id);

  @override
  Analyzer isDefault(bool isDefault) => this(isDefault: isDefault);

  @override
  Analyzer isDisabled(bool? isDisabled) => this(isDisabled: isDisabled);

  @override
  Analyzer name(String name) => this(name: name);

  @override
  Analyzer urlTemplate(String urlTemplate) => this(urlTemplate: urlTemplate);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Analyzer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Analyzer(...).copyWith(id: 12, name: "My name")
  /// ````
  Analyzer call({
    Object? id = const $CopyWithPlaceholder(),
    Object? isDefault = const $CopyWithPlaceholder(),
    Object? isDisabled = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? urlTemplate = const $CopyWithPlaceholder(),
  }) {
    return Analyzer(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
      isDefault: isDefault == const $CopyWithPlaceholder()
          ? _value.isDefault
          // ignore: cast_nullable_to_non_nullable
          : isDefault as bool,
      isDisabled: isDisabled == const $CopyWithPlaceholder()
          ? _value.isDisabled
          // ignore: cast_nullable_to_non_nullable
          : isDisabled as bool?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      urlTemplate: urlTemplate == const $CopyWithPlaceholder()
          ? _value.urlTemplate
          // ignore: cast_nullable_to_non_nullable
          : urlTemplate as String,
    );
  }
}

extension $AnalyzerCopyWith on Analyzer {
  /// Returns a callable class that can be used as follows: `instanceOfAnalyzer.copyWith(...)` or like so:`instanceOfAnalyzer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnalyzerCWProxy get copyWith => _$AnalyzerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Analyzer _$AnalyzerFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Analyzer',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['id', 'is_default', 'name', 'url_template'],
    );
    final val = Analyzer(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      isDefault: $checkedConvert('is_default', (v) => v as bool),
      isDisabled: $checkedConvert('is_disabled', (v) => v as bool?),
      name: $checkedConvert('name', (v) => v as String),
      urlTemplate: $checkedConvert('url_template', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {
    'isDefault': 'is_default',
    'isDisabled': 'is_disabled',
    'urlTemplate': 'url_template',
  },
);

Map<String, dynamic> _$AnalyzerToJson(Analyzer instance) => <String, dynamic>{
  'id': instance.id,
  'is_default': instance.isDefault,
  'is_disabled': ?instance.isDisabled,
  'name': instance.name,
  'url_template': instance.urlTemplate,
};
