// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_profile_write_rules_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationProfileWriteRulesInnerCWProxy {
  NotificationProfileWriteRulesInner type(
    NotificationProfileWriteRulesInnerTypeEnum type,
  );

  NotificationProfileWriteRulesInner value(String? value);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileWriteRulesInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileWriteRulesInner(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileWriteRulesInner call({
    NotificationProfileWriteRulesInnerTypeEnum type,
    String? value,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationProfileWriteRulesInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationProfileWriteRulesInner.copyWith.fieldName(...)`
class _$NotificationProfileWriteRulesInnerCWProxyImpl
    implements _$NotificationProfileWriteRulesInnerCWProxy {
  const _$NotificationProfileWriteRulesInnerCWProxyImpl(this._value);

  final NotificationProfileWriteRulesInner _value;

  @override
  NotificationProfileWriteRulesInner type(
    NotificationProfileWriteRulesInnerTypeEnum type,
  ) => this(type: type);

  @override
  NotificationProfileWriteRulesInner value(String? value) => this(value: value);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileWriteRulesInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileWriteRulesInner(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileWriteRulesInner call({
    Object? type = const $CopyWithPlaceholder(),
    Object? value = const $CopyWithPlaceholder(),
  }) {
    return NotificationProfileWriteRulesInner(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as NotificationProfileWriteRulesInnerTypeEnum,
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as String?,
    );
  }
}

extension $NotificationProfileWriteRulesInnerCopyWith
    on NotificationProfileWriteRulesInner {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationProfileWriteRulesInner.copyWith(...)` or like so:`instanceOfNotificationProfileWriteRulesInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationProfileWriteRulesInnerCWProxy get copyWith =>
      _$NotificationProfileWriteRulesInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationProfileWriteRulesInner _$NotificationProfileWriteRulesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationProfileWriteRulesInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['type']);
  final val = NotificationProfileWriteRulesInner(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$NotificationProfileWriteRulesInnerTypeEnumEnumMap,
        v,
        unknownValue:
            NotificationProfileWriteRulesInnerTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    value: $checkedConvert('value', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$NotificationProfileWriteRulesInnerToJson(
  NotificationProfileWriteRulesInner instance,
) => <String, dynamic>{
  'type': _$NotificationProfileWriteRulesInnerTypeEnumEnumMap[instance.type]!,
  'value': ?instance.value,
};

const _$NotificationProfileWriteRulesInnerTypeEnumEnumMap = {
  NotificationProfileWriteRulesInnerTypeEnum.mention: 'mention',
  NotificationProfileWriteRulesInnerTypeEnum.text: 'text',
  NotificationProfileWriteRulesInnerTypeEnum.sender: 'sender',
  NotificationProfileWriteRulesInnerTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
