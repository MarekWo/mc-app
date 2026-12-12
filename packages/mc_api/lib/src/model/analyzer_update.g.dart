// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyzer_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnalyzerUpdateCWProxy {
  AnalyzerUpdate isDisabled(bool? isDisabled);

  AnalyzerUpdate name(String? name);

  AnalyzerUpdate urlTemplate(String? urlTemplate);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerUpdate call({bool? isDisabled, String? name, String? urlTemplate});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnalyzerUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnalyzerUpdate.copyWith.fieldName(...)`
class _$AnalyzerUpdateCWProxyImpl implements _$AnalyzerUpdateCWProxy {
  const _$AnalyzerUpdateCWProxyImpl(this._value);

  final AnalyzerUpdate _value;

  @override
  AnalyzerUpdate isDisabled(bool? isDisabled) => this(isDisabled: isDisabled);

  @override
  AnalyzerUpdate name(String? name) => this(name: name);

  @override
  AnalyzerUpdate urlTemplate(String? urlTemplate) =>
      this(urlTemplate: urlTemplate);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerUpdate call({
    Object? isDisabled = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? urlTemplate = const $CopyWithPlaceholder(),
  }) {
    return AnalyzerUpdate(
      isDisabled: isDisabled == const $CopyWithPlaceholder()
          ? _value.isDisabled
          // ignore: cast_nullable_to_non_nullable
          : isDisabled as bool?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      urlTemplate: urlTemplate == const $CopyWithPlaceholder()
          ? _value.urlTemplate
          // ignore: cast_nullable_to_non_nullable
          : urlTemplate as String?,
    );
  }
}

extension $AnalyzerUpdateCopyWith on AnalyzerUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfAnalyzerUpdate.copyWith(...)` or like so:`instanceOfAnalyzerUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnalyzerUpdateCWProxy get copyWith => _$AnalyzerUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyzerUpdate _$AnalyzerUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AnalyzerUpdate',
      json,
      ($checkedConvert) {
        final val = AnalyzerUpdate(
          isDisabled: $checkedConvert('is_disabled', (v) => v as bool?),
          name: $checkedConvert('name', (v) => v as String?),
          urlTemplate: $checkedConvert('url_template', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'isDisabled': 'is_disabled',
        'urlTemplate': 'url_template',
      },
    );

Map<String, dynamic> _$AnalyzerUpdateToJson(AnalyzerUpdate instance) =>
    <String, dynamic>{
      'is_disabled': ?instance.isDisabled,
      'name': ?instance.name,
      'url_template': ?instance.urlTemplate,
    };
