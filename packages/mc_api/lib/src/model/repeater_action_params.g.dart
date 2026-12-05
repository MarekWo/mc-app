// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_action_params.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterActionParamsCWProxy {
  RepeaterActionParams action(RepeaterActionParamsActionEnum action);

  RepeaterActionParams confirmName(String? confirmName);

  RepeaterActionParams publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterActionParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterActionParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterActionParams call({
    RepeaterActionParamsActionEnum action,
    String? confirmName,
    String publicKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterActionParams.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterActionParams.copyWith.fieldName(...)`
class _$RepeaterActionParamsCWProxyImpl
    implements _$RepeaterActionParamsCWProxy {
  const _$RepeaterActionParamsCWProxyImpl(this._value);

  final RepeaterActionParams _value;

  @override
  RepeaterActionParams action(RepeaterActionParamsActionEnum action) =>
      this(action: action);

  @override
  RepeaterActionParams confirmName(String? confirmName) =>
      this(confirmName: confirmName);

  @override
  RepeaterActionParams publicKey(String publicKey) =>
      this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterActionParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterActionParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterActionParams call({
    Object? action = const $CopyWithPlaceholder(),
    Object? confirmName = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return RepeaterActionParams(
      action: action == const $CopyWithPlaceholder()
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as RepeaterActionParamsActionEnum,
      confirmName: confirmName == const $CopyWithPlaceholder()
          ? _value.confirmName
          // ignore: cast_nullable_to_non_nullable
          : confirmName as String?,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $RepeaterActionParamsCopyWith on RepeaterActionParams {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterActionParams.copyWith(...)` or like so:`instanceOfRepeaterActionParams.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterActionParamsCWProxy get copyWith =>
      _$RepeaterActionParamsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterActionParams _$RepeaterActionParamsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterActionParams',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['action', 'public_key']);
    final val = RepeaterActionParams(
      action: $checkedConvert(
        'action',
        (v) => $enumDecode(
          _$RepeaterActionParamsActionEnumEnumMap,
          v,
          unknownValue: RepeaterActionParamsActionEnum.unknownDefaultOpenApi,
        ),
      ),
      confirmName: $checkedConvert('confirm_name', (v) => v as String?),
      publicKey: $checkedConvert('public_key', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {'confirmName': 'confirm_name', 'publicKey': 'public_key'},
);

Map<String, dynamic> _$RepeaterActionParamsToJson(
  RepeaterActionParams instance,
) => <String, dynamic>{
  'action': _$RepeaterActionParamsActionEnumEnumMap[instance.action]!,
  'confirm_name': ?instance.confirmName,
  'public_key': instance.publicKey,
};

const _$RepeaterActionParamsActionEnumEnumMap = {
  RepeaterActionParamsActionEnum.zerohopAdvert: 'zerohop_advert',
  RepeaterActionParamsActionEnum.discoverNeighbours: 'discover_neighbours',
  RepeaterActionParamsActionEnum.floodAdvert: 'flood_advert',
  RepeaterActionParamsActionEnum.clockSync: 'clock_sync',
  RepeaterActionParamsActionEnum.reboot: 'reboot',
  RepeaterActionParamsActionEnum.poweroff: 'poweroff',
  RepeaterActionParamsActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
