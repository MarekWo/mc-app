// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_kept_back.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupKeptBackCWProxy {
  CleanupKeptBack reasons(CleanupKeptBackReasons reasons);

  CleanupKeptBack total(int total);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupKeptBack(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupKeptBack(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupKeptBack call({CleanupKeptBackReasons reasons, int total});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupKeptBack.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupKeptBack.copyWith.fieldName(...)`
class _$CleanupKeptBackCWProxyImpl implements _$CleanupKeptBackCWProxy {
  const _$CleanupKeptBackCWProxyImpl(this._value);

  final CleanupKeptBack _value;

  @override
  CleanupKeptBack reasons(CleanupKeptBackReasons reasons) =>
      this(reasons: reasons);

  @override
  CleanupKeptBack total(int total) => this(total: total);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupKeptBack(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupKeptBack(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupKeptBack call({
    Object? reasons = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return CleanupKeptBack(
      reasons: reasons == const $CopyWithPlaceholder()
          ? _value.reasons
          // ignore: cast_nullable_to_non_nullable
          : reasons as CleanupKeptBackReasons,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
    );
  }
}

extension $CleanupKeptBackCopyWith on CleanupKeptBack {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupKeptBack.copyWith(...)` or like so:`instanceOfCleanupKeptBack.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupKeptBackCWProxy get copyWith => _$CleanupKeptBackCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupKeptBack _$CleanupKeptBackFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CleanupKeptBack', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reasons', 'total']);
      final val = CleanupKeptBack(
        reasons: $checkedConvert(
          'reasons',
          (v) => CleanupKeptBackReasons.fromJson(v as Map<String, dynamic>),
        ),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CleanupKeptBackToJson(CleanupKeptBack instance) =>
    <String, dynamic>{
      'reasons': instance.reasons.toJson(),
      'total': instance.total,
    };
