// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capability_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CapabilityListCWProxy {
  CapabilityList capabilities(List<Capability> capabilities);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CapabilityList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CapabilityList(...).copyWith(id: 12, name: "My name")
  /// ````
  CapabilityList call({List<Capability> capabilities});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCapabilityList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCapabilityList.copyWith.fieldName(...)`
class _$CapabilityListCWProxyImpl implements _$CapabilityListCWProxy {
  const _$CapabilityListCWProxyImpl(this._value);

  final CapabilityList _value;

  @override
  CapabilityList capabilities(List<Capability> capabilities) =>
      this(capabilities: capabilities);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CapabilityList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CapabilityList(...).copyWith(id: 12, name: "My name")
  /// ````
  CapabilityList call({Object? capabilities = const $CopyWithPlaceholder()}) {
    return CapabilityList(
      capabilities: capabilities == const $CopyWithPlaceholder()
          ? _value.capabilities
          // ignore: cast_nullable_to_non_nullable
          : capabilities as List<Capability>,
    );
  }
}

extension $CapabilityListCopyWith on CapabilityList {
  /// Returns a callable class that can be used as follows: `instanceOfCapabilityList.copyWith(...)` or like so:`instanceOfCapabilityList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CapabilityListCWProxy get copyWith => _$CapabilityListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CapabilityList _$CapabilityListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CapabilityList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['capabilities']);
      final val = CapabilityList(
        capabilities: $checkedConvert(
          'capabilities',
          (v) => (v as List<dynamic>)
              .map((e) => Capability.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CapabilityListToJson(CapabilityList instance) =>
    <String, dynamic>{
      'capabilities': instance.capabilities.map((e) => e.toJson()).toList(),
    };
