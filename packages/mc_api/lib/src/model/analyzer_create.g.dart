// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyzer_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnalyzerCreateCWProxy {
  AnalyzerCreate isDisabled(bool? isDisabled);

  AnalyzerCreate name(String name);

  AnalyzerCreate urlTemplate(String urlTemplate);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerCreate call({bool? isDisabled, String name, String urlTemplate});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnalyzerCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnalyzerCreate.copyWith.fieldName(...)`
class _$AnalyzerCreateCWProxyImpl implements _$AnalyzerCreateCWProxy {
  const _$AnalyzerCreateCWProxyImpl(this._value);

  final AnalyzerCreate _value;

  @override
  AnalyzerCreate isDisabled(bool? isDisabled) => this(isDisabled: isDisabled);

  @override
  AnalyzerCreate name(String name) => this(name: name);

  @override
  AnalyzerCreate urlTemplate(String urlTemplate) =>
      this(urlTemplate: urlTemplate);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerCreate call({
    Object? isDisabled = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? urlTemplate = const $CopyWithPlaceholder(),
  }) {
    return AnalyzerCreate(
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

extension $AnalyzerCreateCopyWith on AnalyzerCreate {
  /// Returns a callable class that can be used as follows: `instanceOfAnalyzerCreate.copyWith(...)` or like so:`instanceOfAnalyzerCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnalyzerCreateCWProxy get copyWith => _$AnalyzerCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyzerCreate _$AnalyzerCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AnalyzerCreate',
      json,
      ($checkedConvert) {
        $checkKeys(json, requiredKeys: const ['name', 'url_template']);
        final val = AnalyzerCreate(
          isDisabled: $checkedConvert('is_disabled', (v) => v as bool?),
          name: $checkedConvert('name', (v) => v as String),
          urlTemplate: $checkedConvert('url_template', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'isDisabled': 'is_disabled',
        'urlTemplate': 'url_template',
      },
    );

Map<String, dynamic> _$AnalyzerCreateToJson(AnalyzerCreate instance) =>
    <String, dynamic>{
      'is_disabled': ?instance.isDisabled,
      'name': instance.name,
      'url_template': instance.urlTemplate,
    };
