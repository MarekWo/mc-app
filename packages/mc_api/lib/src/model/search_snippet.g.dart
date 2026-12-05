// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_snippet.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SearchSnippetCWProxy {
  SearchSnippet ranges(List<List<int>> ranges);

  SearchSnippet text(String text);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SearchSnippet(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SearchSnippet(...).copyWith(id: 12, name: "My name")
  /// ````
  SearchSnippet call({List<List<int>> ranges, String text});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSearchSnippet.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSearchSnippet.copyWith.fieldName(...)`
class _$SearchSnippetCWProxyImpl implements _$SearchSnippetCWProxy {
  const _$SearchSnippetCWProxyImpl(this._value);

  final SearchSnippet _value;

  @override
  SearchSnippet ranges(List<List<int>> ranges) => this(ranges: ranges);

  @override
  SearchSnippet text(String text) => this(text: text);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SearchSnippet(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SearchSnippet(...).copyWith(id: 12, name: "My name")
  /// ````
  SearchSnippet call({
    Object? ranges = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return SearchSnippet(
      ranges: ranges == const $CopyWithPlaceholder()
          ? _value.ranges
          // ignore: cast_nullable_to_non_nullable
          : ranges as List<List<int>>,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $SearchSnippetCopyWith on SearchSnippet {
  /// Returns a callable class that can be used as follows: `instanceOfSearchSnippet.copyWith(...)` or like so:`instanceOfSearchSnippet.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SearchSnippetCWProxy get copyWith => _$SearchSnippetCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchSnippet _$SearchSnippetFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SearchSnippet', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['ranges', 'text']);
      final val = SearchSnippet(
        ranges: $checkedConvert(
          'ranges',
          (v) => (v as List<dynamic>)
              .map(
                (e) => (e as List<dynamic>)
                    .map((e) => (e as num).toInt())
                    .toList(),
              )
              .toList(),
        ),
        text: $checkedConvert('text', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SearchSnippetToJson(SearchSnippet instance) =>
    <String, dynamic>{'ranges': instance.ranges, 'text': instance.text};
