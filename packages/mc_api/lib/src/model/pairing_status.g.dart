// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_status.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PairingStatusCWProxy {
  PairingStatus pairing(PairingState? pairing);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingStatus call({PairingState? pairing});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPairingStatus.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPairingStatus.copyWith.fieldName(...)`
class _$PairingStatusCWProxyImpl implements _$PairingStatusCWProxy {
  const _$PairingStatusCWProxyImpl(this._value);

  final PairingStatus _value;

  @override
  PairingStatus pairing(PairingState? pairing) => this(pairing: pairing);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingStatus call({Object? pairing = const $CopyWithPlaceholder()}) {
    return PairingStatus(
      pairing: pairing == const $CopyWithPlaceholder()
          ? _value.pairing
          // ignore: cast_nullable_to_non_nullable
          : pairing as PairingState?,
    );
  }
}

extension $PairingStatusCopyWith on PairingStatus {
  /// Returns a callable class that can be used as follows: `instanceOfPairingStatus.copyWith(...)` or like so:`instanceOfPairingStatus.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PairingStatusCWProxy get copyWith => _$PairingStatusCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PairingStatus _$PairingStatusFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PairingStatus', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['pairing']);
      final val = PairingStatus(
        pairing: $checkedConvert(
          'pairing',
          (v) => v == null
              ? null
              : PairingState.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PairingStatusToJson(PairingStatus instance) =>
    <String, dynamic>{'pairing': instance.pairing?.toJson()};
