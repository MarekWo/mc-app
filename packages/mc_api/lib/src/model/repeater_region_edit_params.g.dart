// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_region_edit_params.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterRegionEditParamsCWProxy {
  RepeaterRegionEditParams action(RepeaterRegionEditParamsActionEnum action);

  RepeaterRegionEditParams name(String? name);

  RepeaterRegionEditParams parent(String? parent);

  RepeaterRegionEditParams publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionEditParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionEditParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionEditParams call({
    RepeaterRegionEditParamsActionEnum action,
    String? name,
    String? parent,
    String publicKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterRegionEditParams.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterRegionEditParams.copyWith.fieldName(...)`
class _$RepeaterRegionEditParamsCWProxyImpl
    implements _$RepeaterRegionEditParamsCWProxy {
  const _$RepeaterRegionEditParamsCWProxyImpl(this._value);

  final RepeaterRegionEditParams _value;

  @override
  RepeaterRegionEditParams action(RepeaterRegionEditParamsActionEnum action) =>
      this(action: action);

  @override
  RepeaterRegionEditParams name(String? name) => this(name: name);

  @override
  RepeaterRegionEditParams parent(String? parent) => this(parent: parent);

  @override
  RepeaterRegionEditParams publicKey(String publicKey) =>
      this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterRegionEditParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterRegionEditParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterRegionEditParams call({
    Object? action = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? parent = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return RepeaterRegionEditParams(
      action: action == const $CopyWithPlaceholder()
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as RepeaterRegionEditParamsActionEnum,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      parent: parent == const $CopyWithPlaceholder()
          ? _value.parent
          // ignore: cast_nullable_to_non_nullable
          : parent as String?,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $RepeaterRegionEditParamsCopyWith on RepeaterRegionEditParams {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterRegionEditParams.copyWith(...)` or like so:`instanceOfRepeaterRegionEditParams.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterRegionEditParamsCWProxy get copyWith =>
      _$RepeaterRegionEditParamsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterRegionEditParams _$RepeaterRegionEditParamsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterRegionEditParams', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['action', 'public_key']);
  final val = RepeaterRegionEditParams(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$RepeaterRegionEditParamsActionEnumEnumMap,
        v,
        unknownValue: RepeaterRegionEditParamsActionEnum.unknownDefaultOpenApi,
      ),
    ),
    name: $checkedConvert('name', (v) => v as String?),
    parent: $checkedConvert('parent', (v) => v as String?),
    publicKey: $checkedConvert('public_key', (v) => v as String),
  );
  return val;
}, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$RepeaterRegionEditParamsToJson(
  RepeaterRegionEditParams instance,
) => <String, dynamic>{
  'action': _$RepeaterRegionEditParamsActionEnumEnumMap[instance.action]!,
  'name': ?instance.name,
  'parent': ?instance.parent,
  'public_key': instance.publicKey,
};

const _$RepeaterRegionEditParamsActionEnumEnumMap = {
  RepeaterRegionEditParamsActionEnum.add: 'add',
  RepeaterRegionEditParamsActionEnum.remove: 'remove',
  RepeaterRegionEditParamsActionEnum.allowFlood: 'allow_flood',
  RepeaterRegionEditParamsActionEnum.denyFlood: 'deny_flood',
  RepeaterRegionEditParamsActionEnum.setHome: 'set_home',
  RepeaterRegionEditParamsActionEnum.move: 'move',
  RepeaterRegionEditParamsActionEnum.setDefault: 'set_default',
  RepeaterRegionEditParamsActionEnum.clearDefault: 'clear_default',
  RepeaterRegionEditParamsActionEnum.save: 'save',
  RepeaterRegionEditParamsActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
