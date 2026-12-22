// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_preview_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupPreviewRequestCWProxy {
  CleanupPreviewRequest filters(CleanupFilters filters);

  CleanupPreviewRequest scope(CleanupPreviewRequestScopeEnum scope);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupPreviewRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupPreviewRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupPreviewRequest call({
    CleanupFilters filters,
    CleanupPreviewRequestScopeEnum scope,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupPreviewRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupPreviewRequest.copyWith.fieldName(...)`
class _$CleanupPreviewRequestCWProxyImpl
    implements _$CleanupPreviewRequestCWProxy {
  const _$CleanupPreviewRequestCWProxyImpl(this._value);

  final CleanupPreviewRequest _value;

  @override
  CleanupPreviewRequest filters(CleanupFilters filters) =>
      this(filters: filters);

  @override
  CleanupPreviewRequest scope(CleanupPreviewRequestScopeEnum scope) =>
      this(scope: scope);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupPreviewRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupPreviewRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupPreviewRequest call({
    Object? filters = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
  }) {
    return CleanupPreviewRequest(
      filters: filters == const $CopyWithPlaceholder()
          ? _value.filters
          // ignore: cast_nullable_to_non_nullable
          : filters as CleanupFilters,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as CleanupPreviewRequestScopeEnum,
    );
  }
}

extension $CleanupPreviewRequestCopyWith on CleanupPreviewRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupPreviewRequest.copyWith(...)` or like so:`instanceOfCleanupPreviewRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupPreviewRequestCWProxy get copyWith =>
      _$CleanupPreviewRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupPreviewRequest _$CleanupPreviewRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CleanupPreviewRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['filters', 'scope']);
  final val = CleanupPreviewRequest(
    filters: $checkedConvert(
      'filters',
      (v) => CleanupFilters.fromJson(v as Map<String, dynamic>),
    ),
    scope: $checkedConvert(
      'scope',
      (v) => $enumDecode(
        _$CleanupPreviewRequestScopeEnumEnumMap,
        v,
        unknownValue: CleanupPreviewRequestScopeEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$CleanupPreviewRequestToJson(
  CleanupPreviewRequest instance,
) => <String, dynamic>{
  'filters': instance.filters.toJson(),
  'scope': _$CleanupPreviewRequestScopeEnumEnumMap[instance.scope]!,
};

const _$CleanupPreviewRequestScopeEnumEnumMap = {
  CleanupPreviewRequestScopeEnum.device: 'device',
  CleanupPreviewRequestScopeEnum.cache: 'cache',
  CleanupPreviewRequestScopeEnum.all: 'all',
  CleanupPreviewRequestScopeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
