// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capability.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CapabilityCWProxy {
  Capability cancellable(bool cancellable);

  Capability kind(String kind);

  Capability ownerOnly(bool ownerOnly);

  Capability quick(bool quick);

  Capability sensitive(bool sensitive);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Capability(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Capability(...).copyWith(id: 12, name: "My name")
  /// ````
  Capability call({
    bool cancellable,
    String kind,
    bool ownerOnly,
    bool quick,
    bool sensitive,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCapability.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCapability.copyWith.fieldName(...)`
class _$CapabilityCWProxyImpl implements _$CapabilityCWProxy {
  const _$CapabilityCWProxyImpl(this._value);

  final Capability _value;

  @override
  Capability cancellable(bool cancellable) => this(cancellable: cancellable);

  @override
  Capability kind(String kind) => this(kind: kind);

  @override
  Capability ownerOnly(bool ownerOnly) => this(ownerOnly: ownerOnly);

  @override
  Capability quick(bool quick) => this(quick: quick);

  @override
  Capability sensitive(bool sensitive) => this(sensitive: sensitive);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Capability(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Capability(...).copyWith(id: 12, name: "My name")
  /// ````
  Capability call({
    Object? cancellable = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? ownerOnly = const $CopyWithPlaceholder(),
    Object? quick = const $CopyWithPlaceholder(),
    Object? sensitive = const $CopyWithPlaceholder(),
  }) {
    return Capability(
      cancellable: cancellable == const $CopyWithPlaceholder()
          ? _value.cancellable
          // ignore: cast_nullable_to_non_nullable
          : cancellable as bool,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as String,
      ownerOnly: ownerOnly == const $CopyWithPlaceholder()
          ? _value.ownerOnly
          // ignore: cast_nullable_to_non_nullable
          : ownerOnly as bool,
      quick: quick == const $CopyWithPlaceholder()
          ? _value.quick
          // ignore: cast_nullable_to_non_nullable
          : quick as bool,
      sensitive: sensitive == const $CopyWithPlaceholder()
          ? _value.sensitive
          // ignore: cast_nullable_to_non_nullable
          : sensitive as bool,
    );
  }
}

extension $CapabilityCopyWith on Capability {
  /// Returns a callable class that can be used as follows: `instanceOfCapability.copyWith(...)` or like so:`instanceOfCapability.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CapabilityCWProxy get copyWith => _$CapabilityCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Capability _$CapabilityFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Capability', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'cancellable',
          'kind',
          'owner_only',
          'quick',
          'sensitive',
        ],
      );
      final val = Capability(
        cancellable: $checkedConvert('cancellable', (v) => v as bool),
        kind: $checkedConvert('kind', (v) => v as String),
        ownerOnly: $checkedConvert('owner_only', (v) => v as bool),
        quick: $checkedConvert('quick', (v) => v as bool),
        sensitive: $checkedConvert('sensitive', (v) => v as bool),
      );
      return val;
    }, fieldKeyMap: const {'ownerOnly': 'owner_only'});

Map<String, dynamic> _$CapabilityToJson(Capability instance) =>
    <String, dynamic>{
      'cancellable': instance.cancellable,
      'kind': instance.kind,
      'owner_only': instance.ownerOnly,
      'quick': instance.quick,
      'sensitive': instance.sensitive,
    };
