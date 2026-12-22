// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupRequestCWProxy {
  CleanupRequest publicKeys(List<String> publicKeys);

  CleanupRequest scope(CleanupRequestScopeEnum scope);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupRequest call({List<String> publicKeys, CleanupRequestScopeEnum scope});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupRequest.copyWith.fieldName(...)`
class _$CleanupRequestCWProxyImpl implements _$CleanupRequestCWProxy {
  const _$CleanupRequestCWProxyImpl(this._value);

  final CleanupRequest _value;

  @override
  CleanupRequest publicKeys(List<String> publicKeys) =>
      this(publicKeys: publicKeys);

  @override
  CleanupRequest scope(CleanupRequestScopeEnum scope) => this(scope: scope);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupRequest call({
    Object? publicKeys = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
  }) {
    return CleanupRequest(
      publicKeys: publicKeys == const $CopyWithPlaceholder()
          ? _value.publicKeys
          // ignore: cast_nullable_to_non_nullable
          : publicKeys as List<String>,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as CleanupRequestScopeEnum,
    );
  }
}

extension $CleanupRequestCopyWith on CleanupRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupRequest.copyWith(...)` or like so:`instanceOfCleanupRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupRequestCWProxy get copyWith => _$CleanupRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupRequest _$CleanupRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CleanupRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['public_keys', 'scope']);
      final val = CleanupRequest(
        publicKeys: $checkedConvert(
          'public_keys',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        scope: $checkedConvert(
          'scope',
          (v) => $enumDecode(
            _$CleanupRequestScopeEnumEnumMap,
            v,
            unknownValue: CleanupRequestScopeEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'publicKeys': 'public_keys'});

Map<String, dynamic> _$CleanupRequestToJson(CleanupRequest instance) =>
    <String, dynamic>{
      'public_keys': instance.publicKeys,
      'scope': _$CleanupRequestScopeEnumEnumMap[instance.scope]!,
    };

const _$CleanupRequestScopeEnumEnumMap = {
  CleanupRequestScopeEnum.device: 'device',
  CleanupRequestScopeEnum.cache: 'cache',
  CleanupRequestScopeEnum.all: 'all',
  CleanupRequestScopeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
