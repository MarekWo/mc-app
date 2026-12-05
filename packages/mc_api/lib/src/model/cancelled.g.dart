// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancelled.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CancelledCWProxy {
  Cancelled cancelled(int cancelled);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Cancelled(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Cancelled(...).copyWith(id: 12, name: "My name")
  /// ````
  Cancelled call({int cancelled});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCancelled.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCancelled.copyWith.fieldName(...)`
class _$CancelledCWProxyImpl implements _$CancelledCWProxy {
  const _$CancelledCWProxyImpl(this._value);

  final Cancelled _value;

  @override
  Cancelled cancelled(int cancelled) => this(cancelled: cancelled);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Cancelled(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Cancelled(...).copyWith(id: 12, name: "My name")
  /// ````
  Cancelled call({Object? cancelled = const $CopyWithPlaceholder()}) {
    return Cancelled(
      cancelled: cancelled == const $CopyWithPlaceholder()
          ? _value.cancelled
          // ignore: cast_nullable_to_non_nullable
          : cancelled as int,
    );
  }
}

extension $CancelledCopyWith on Cancelled {
  /// Returns a callable class that can be used as follows: `instanceOfCancelled.copyWith(...)` or like so:`instanceOfCancelled.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CancelledCWProxy get copyWith => _$CancelledCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Cancelled _$CancelledFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Cancelled', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['cancelled']);
      final val = Cancelled(
        cancelled: $checkedConvert('cancelled', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CancelledToJson(Cancelled instance) => <String, dynamic>{
  'cancelled': instance.cancelled,
};
