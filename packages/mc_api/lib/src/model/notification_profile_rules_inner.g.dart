// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_profile_rules_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationProfileRulesInnerCWProxy {
  NotificationProfileRulesInner type(
    NotificationProfileRulesInnerTypeEnum type,
  );

  NotificationProfileRulesInner value(String? value);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileRulesInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileRulesInner(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileRulesInner call({
    NotificationProfileRulesInnerTypeEnum type,
    String? value,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationProfileRulesInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationProfileRulesInner.copyWith.fieldName(...)`
class _$NotificationProfileRulesInnerCWProxyImpl
    implements _$NotificationProfileRulesInnerCWProxy {
  const _$NotificationProfileRulesInnerCWProxyImpl(this._value);

  final NotificationProfileRulesInner _value;

  @override
  NotificationProfileRulesInner type(
    NotificationProfileRulesInnerTypeEnum type,
  ) => this(type: type);

  @override
  NotificationProfileRulesInner value(String? value) => this(value: value);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileRulesInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileRulesInner(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileRulesInner call({
    Object? type = const $CopyWithPlaceholder(),
    Object? value = const $CopyWithPlaceholder(),
  }) {
    return NotificationProfileRulesInner(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as NotificationProfileRulesInnerTypeEnum,
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as String?,
    );
  }
}

extension $NotificationProfileRulesInnerCopyWith
    on NotificationProfileRulesInner {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationProfileRulesInner.copyWith(...)` or like so:`instanceOfNotificationProfileRulesInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationProfileRulesInnerCWProxy get copyWith =>
      _$NotificationProfileRulesInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationProfileRulesInner _$NotificationProfileRulesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationProfileRulesInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type']);
  final val = NotificationProfileRulesInner(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$NotificationProfileRulesInnerTypeEnumEnumMap,
        v,
        unknownValue:
            NotificationProfileRulesInnerTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    value: $checkedConvert('value', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$NotificationProfileRulesInnerToJson(
  NotificationProfileRulesInner instance,
) => <String, dynamic>{
  'type': _$NotificationProfileRulesInnerTypeEnumEnumMap[instance.type]!,
  'value': ?instance.value,
};

const _$NotificationProfileRulesInnerTypeEnumEnumMap = {
  NotificationProfileRulesInnerTypeEnum.mention: 'mention',
  NotificationProfileRulesInnerTypeEnum.text: 'text',
  NotificationProfileRulesInnerTypeEnum.sender: 'sender',
  NotificationProfileRulesInnerTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
