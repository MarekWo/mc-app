// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revoked.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RevokedCWProxy {
  Revoked revoked(int revoked);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Revoked(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Revoked(...).copyWith(id: 12, name: "My name")
  /// ````
  Revoked call({int revoked});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRevoked.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRevoked.copyWith.fieldName(...)`
class _$RevokedCWProxyImpl implements _$RevokedCWProxy {
  const _$RevokedCWProxyImpl(this._value);

  final Revoked _value;

  @override
  Revoked revoked(int revoked) => this(revoked: revoked);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Revoked(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Revoked(...).copyWith(id: 12, name: "My name")
  /// ````
  Revoked call({Object? revoked = const $CopyWithPlaceholder()}) {
    return Revoked(
      revoked: revoked == const $CopyWithPlaceholder()
          ? _value.revoked
          // ignore: cast_nullable_to_non_nullable
          : revoked as int,
    );
  }
}

extension $RevokedCopyWith on Revoked {
  /// Returns a callable class that can be used as follows: `instanceOfRevoked.copyWith(...)` or like so:`instanceOfRevoked.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RevokedCWProxy get copyWith => _$RevokedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Revoked _$RevokedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Revoked', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['revoked']);
      final val = Revoked(
        revoked: $checkedConvert('revoked', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$RevokedToJson(Revoked instance) => <String, dynamic>{
  'revoked': instance.revoked,
};
