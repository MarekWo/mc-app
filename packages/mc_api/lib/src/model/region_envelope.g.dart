// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegionEnvelopeCWProxy {
  RegionEnvelope region(Region region);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionEnvelope call({Region region});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRegionEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRegionEnvelope.copyWith.fieldName(...)`
class _$RegionEnvelopeCWProxyImpl implements _$RegionEnvelopeCWProxy {
  const _$RegionEnvelopeCWProxyImpl(this._value);

  final RegionEnvelope _value;

  @override
  RegionEnvelope region(Region region) => this(region: region);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RegionEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RegionEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RegionEnvelope call({Object? region = const $CopyWithPlaceholder()}) {
    return RegionEnvelope(
      region: region == const $CopyWithPlaceholder()
          ? _value.region
          // ignore: cast_nullable_to_non_nullable
          : region as Region,
    );
  }
}

extension $RegionEnvelopeCopyWith on RegionEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfRegionEnvelope.copyWith(...)` or like so:`instanceOfRegionEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegionEnvelopeCWProxy get copyWith => _$RegionEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegionEnvelope _$RegionEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegionEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['region']);
      final val = RegionEnvelope(
        region: $checkedConvert(
          'region',
          (v) => Region.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RegionEnvelopeToJson(RegionEnvelope instance) =>
    <String, dynamic>{'region': instance.region.toJson()};
