// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SearchPageCWProxy {
  SearchPage next(String? next);

  SearchPage results(List<SearchResult> results);

  SearchPage truncated(bool truncated);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SearchPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SearchPage(...).copyWith(id: 12, name: "My name")
  /// ````
  SearchPage call({String? next, List<SearchResult> results, bool truncated});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSearchPage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSearchPage.copyWith.fieldName(...)`
class _$SearchPageCWProxyImpl implements _$SearchPageCWProxy {
  const _$SearchPageCWProxyImpl(this._value);

  final SearchPage _value;

  @override
  SearchPage next(String? next) => this(next: next);

  @override
  SearchPage results(List<SearchResult> results) => this(results: results);

  @override
  SearchPage truncated(bool truncated) => this(truncated: truncated);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SearchPage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SearchPage(...).copyWith(id: 12, name: "My name")
  /// ````
  SearchPage call({
    Object? next = const $CopyWithPlaceholder(),
    Object? results = const $CopyWithPlaceholder(),
    Object? truncated = const $CopyWithPlaceholder(),
  }) {
    return SearchPage(
      next: next == const $CopyWithPlaceholder()
          ? _value.next
          // ignore: cast_nullable_to_non_nullable
          : next as String?,
      results: results == const $CopyWithPlaceholder()
          ? _value.results
          // ignore: cast_nullable_to_non_nullable
          : results as List<SearchResult>,
      truncated: truncated == const $CopyWithPlaceholder()
          ? _value.truncated
          // ignore: cast_nullable_to_non_nullable
          : truncated as bool,
    );
  }
}

extension $SearchPageCopyWith on SearchPage {
  /// Returns a callable class that can be used as follows: `instanceOfSearchPage.copyWith(...)` or like so:`instanceOfSearchPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SearchPageCWProxy get copyWith => _$SearchPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchPage _$SearchPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SearchPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['next', 'results', 'truncated']);
      final val = SearchPage(
        next: $checkedConvert('next', (v) => v as String?),
        results: $checkedConvert(
          'results',
          (v) => (v as List<dynamic>)
              .map((e) => SearchResult.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        truncated: $checkedConvert('truncated', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$SearchPageToJson(SearchPage instance) =>
    <String, dynamic>{
      'next': instance.next,
      'results': instance.results.map((e) => e.toJson()).toList(),
      'truncated': instance.truncated,
    };
