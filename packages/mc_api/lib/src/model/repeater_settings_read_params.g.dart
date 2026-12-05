// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_settings_read_params.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSettingsReadParamsCWProxy {
  RepeaterSettingsReadParams fields(
    List<RepeaterSettingsReadParamsFieldsEnum> fields,
  );

  RepeaterSettingsReadParams publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsReadParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsReadParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsReadParams call({
    List<RepeaterSettingsReadParamsFieldsEnum> fields,
    String publicKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSettingsReadParams.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSettingsReadParams.copyWith.fieldName(...)`
class _$RepeaterSettingsReadParamsCWProxyImpl
    implements _$RepeaterSettingsReadParamsCWProxy {
  const _$RepeaterSettingsReadParamsCWProxyImpl(this._value);

  final RepeaterSettingsReadParams _value;

  @override
  RepeaterSettingsReadParams fields(
    List<RepeaterSettingsReadParamsFieldsEnum> fields,
  ) => this(fields: fields);

  @override
  RepeaterSettingsReadParams publicKey(String publicKey) =>
      this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsReadParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsReadParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsReadParams call({
    Object? fields = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSettingsReadParams(
      fields: fields == const $CopyWithPlaceholder()
          ? _value.fields
          // ignore: cast_nullable_to_non_nullable
          : fields as List<RepeaterSettingsReadParamsFieldsEnum>,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $RepeaterSettingsReadParamsCopyWith on RepeaterSettingsReadParams {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSettingsReadParams.copyWith(...)` or like so:`instanceOfRepeaterSettingsReadParams.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSettingsReadParamsCWProxy get copyWith =>
      _$RepeaterSettingsReadParamsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSettingsReadParams _$RepeaterSettingsReadParamsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterSettingsReadParams', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fields', 'public_key']);
  final val = RepeaterSettingsReadParams(
    fields: $checkedConvert(
      'fields',
      (v) => (v as List<dynamic>)
          .map(
            (e) => $enumDecode(
              _$RepeaterSettingsReadParamsFieldsEnumEnumMap,
              e,
              unknownValue:
                  RepeaterSettingsReadParamsFieldsEnum.unknownDefaultOpenApi,
            ),
          )
          .toList(),
    ),
    publicKey: $checkedConvert('public_key', (v) => v as String),
  );
  return val;
}, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$RepeaterSettingsReadParamsToJson(
  RepeaterSettingsReadParams instance,
) => <String, dynamic>{
  'fields': instance.fields
      .map((e) => _$RepeaterSettingsReadParamsFieldsEnumEnumMap[e]!)
      .toList(),
  'public_key': instance.publicKey,
};

const _$RepeaterSettingsReadParamsFieldsEnumEnumMap = {
  RepeaterSettingsReadParamsFieldsEnum.name: 'name',
  RepeaterSettingsReadParamsFieldsEnum.guestPeriodPassword: 'guest.password',
  RepeaterSettingsReadParamsFieldsEnum.radio: 'radio',
  RepeaterSettingsReadParamsFieldsEnum.tx: 'tx',
  RepeaterSettingsReadParamsFieldsEnum.radioPeriodRxgain: 'radio.rxgain',
  RepeaterSettingsReadParamsFieldsEnum.lat: 'lat',
  RepeaterSettingsReadParamsFieldsEnum.lon: 'lon',
  RepeaterSettingsReadParamsFieldsEnum.repeat: 'repeat',
  RepeaterSettingsReadParamsFieldsEnum.allowPeriodReadPeriodOnly:
      'allow.read.only',
  RepeaterSettingsReadParamsFieldsEnum.multiPeriodAcks: 'multi.acks',
  RepeaterSettingsReadParamsFieldsEnum.loopPeriodDetect: 'loop.detect',
  RepeaterSettingsReadParamsFieldsEnum.dutycycle: 'dutycycle',
  RepeaterSettingsReadParamsFieldsEnum.advertPeriodInterval: 'advert.interval',
  RepeaterSettingsReadParamsFieldsEnum.floodPeriodAdvertPeriodInterval:
      'flood.advert.interval',
  RepeaterSettingsReadParamsFieldsEnum.floodPeriodMax: 'flood.max',
  RepeaterSettingsReadParamsFieldsEnum.floodPeriodMaxPeriodUnscoped:
      'flood.max.unscoped',
  RepeaterSettingsReadParamsFieldsEnum.floodPeriodMaxPeriodAdvert:
      'flood.max.advert',
  RepeaterSettingsReadParamsFieldsEnum.ownerPeriodInfo: 'owner.info',
  RepeaterSettingsReadParamsFieldsEnum.pathPeriodHashPeriodMode:
      'path.hash.mode',
  RepeaterSettingsReadParamsFieldsEnum.rxdelay: 'rxdelay',
  RepeaterSettingsReadParamsFieldsEnum.txdelay: 'txdelay',
  RepeaterSettingsReadParamsFieldsEnum.directPeriodTxdelay: 'direct.txdelay',
  RepeaterSettingsReadParamsFieldsEnum.intPeriodThresh: 'int.thresh',
  RepeaterSettingsReadParamsFieldsEnum.agcPeriodResetPeriodInterval:
      'agc.reset.interval',
  RepeaterSettingsReadParamsFieldsEnum.cad: 'cad',
  RepeaterSettingsReadParamsFieldsEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
