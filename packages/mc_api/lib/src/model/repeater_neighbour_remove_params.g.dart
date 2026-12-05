// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_neighbour_remove_params.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterNeighbourRemoveParamsCWProxy {
  RepeaterNeighbourRemoveParams all(bool? all);

  RepeaterNeighbourRemoveParams prefix(String? prefix);

  RepeaterNeighbourRemoveParams publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighbourRemoveParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighbourRemoveParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighbourRemoveParams call({
    bool? all,
    String? prefix,
    String publicKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterNeighbourRemoveParams.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterNeighbourRemoveParams.copyWith.fieldName(...)`
class _$RepeaterNeighbourRemoveParamsCWProxyImpl
    implements _$RepeaterNeighbourRemoveParamsCWProxy {
  const _$RepeaterNeighbourRemoveParamsCWProxyImpl(this._value);

  final RepeaterNeighbourRemoveParams _value;

  @override
  RepeaterNeighbourRemoveParams all(bool? all) => this(all: all);

  @override
  RepeaterNeighbourRemoveParams prefix(String? prefix) => this(prefix: prefix);

  @override
  RepeaterNeighbourRemoveParams publicKey(String publicKey) =>
      this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterNeighbourRemoveParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterNeighbourRemoveParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterNeighbourRemoveParams call({
    Object? all = const $CopyWithPlaceholder(),
    Object? prefix = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return RepeaterNeighbourRemoveParams(
      all: all == const $CopyWithPlaceholder()
          ? _value.all
          // ignore: cast_nullable_to_non_nullable
          : all as bool?,
      prefix: prefix == const $CopyWithPlaceholder()
          ? _value.prefix
          // ignore: cast_nullable_to_non_nullable
          : prefix as String?,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $RepeaterNeighbourRemoveParamsCopyWith
    on RepeaterNeighbourRemoveParams {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterNeighbourRemoveParams.copyWith(...)` or like so:`instanceOfRepeaterNeighbourRemoveParams.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterNeighbourRemoveParamsCWProxy get copyWith =>
      _$RepeaterNeighbourRemoveParamsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterNeighbourRemoveParams _$RepeaterNeighbourRemoveParamsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterNeighbourRemoveParams',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['public_key']);
    final val = RepeaterNeighbourRemoveParams(
      all: $checkedConvert('all', (v) => v as bool?),
      prefix: $checkedConvert('prefix', (v) => v as String?),
      publicKey: $checkedConvert('public_key', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {'publicKey': 'public_key'},
);

Map<String, dynamic> _$RepeaterNeighbourRemoveParamsToJson(
  RepeaterNeighbourRemoveParams instance,
) => <String, dynamic>{
  'all': ?instance.all,
  'prefix': ?instance.prefix,
  'public_key': instance.publicKey,
};
