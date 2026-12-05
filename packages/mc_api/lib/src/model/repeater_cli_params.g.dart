// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_cli_params.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterCliParamsCWProxy {
  RepeaterCliParams command(String command);

  RepeaterCliParams confirmName(String? confirmName);

  RepeaterCliParams publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterCliParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterCliParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterCliParams call({
    String command,
    String? confirmName,
    String publicKey,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterCliParams.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterCliParams.copyWith.fieldName(...)`
class _$RepeaterCliParamsCWProxyImpl implements _$RepeaterCliParamsCWProxy {
  const _$RepeaterCliParamsCWProxyImpl(this._value);

  final RepeaterCliParams _value;

  @override
  RepeaterCliParams command(String command) => this(command: command);

  @override
  RepeaterCliParams confirmName(String? confirmName) =>
      this(confirmName: confirmName);

  @override
  RepeaterCliParams publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterCliParams(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterCliParams(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterCliParams call({
    Object? command = const $CopyWithPlaceholder(),
    Object? confirmName = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return RepeaterCliParams(
      command: command == const $CopyWithPlaceholder()
          ? _value.command
          // ignore: cast_nullable_to_non_nullable
          : command as String,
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

extension $RepeaterCliParamsCopyWith on RepeaterCliParams {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterCliParams.copyWith(...)` or like so:`instanceOfRepeaterCliParams.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterCliParamsCWProxy get copyWith =>
      _$RepeaterCliParamsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterCliParams _$RepeaterCliParamsFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RepeaterCliParams',
      json,
      ($checkedConvert) {
        $checkKeys(json, requiredKeys: const ['command', 'public_key']);
        final val = RepeaterCliParams(
          command: $checkedConvert('command', (v) => v as String),
          confirmName: $checkedConvert('confirm_name', (v) => v as String?),
          publicKey: $checkedConvert('public_key', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'confirmName': 'confirm_name',
        'publicKey': 'public_key',
      },
    );

Map<String, dynamic> _$RepeaterCliParamsToJson(RepeaterCliParams instance) =>
    <String, dynamic>{
      'command': instance.command,
      'confirm_name': ?instance.confirmName,
      'public_key': instance.publicKey,
    };
