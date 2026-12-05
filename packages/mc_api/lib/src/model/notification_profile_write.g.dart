// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_profile_write.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationProfileWriteCWProxy {
  NotificationProfileWrite match(NotificationProfileWriteMatchEnum? match);

  NotificationProfileWrite name(String name);

  NotificationProfileWrite rules(
    List<NotificationProfileWriteRulesInner> rules,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileWrite(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileWrite(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileWrite call({
    NotificationProfileWriteMatchEnum? match,
    String name,
    List<NotificationProfileWriteRulesInner> rules,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationProfileWrite.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationProfileWrite.copyWith.fieldName(...)`
class _$NotificationProfileWriteCWProxyImpl
    implements _$NotificationProfileWriteCWProxy {
  const _$NotificationProfileWriteCWProxyImpl(this._value);

  final NotificationProfileWrite _value;

  @override
  NotificationProfileWrite match(NotificationProfileWriteMatchEnum? match) =>
      this(match: match);

  @override
  NotificationProfileWrite name(String name) => this(name: name);

  @override
  NotificationProfileWrite rules(
    List<NotificationProfileWriteRulesInner> rules,
  ) => this(rules: rules);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfileWrite(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfileWrite(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfileWrite call({
    Object? match = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? rules = const $CopyWithPlaceholder(),
  }) {
    return NotificationProfileWrite(
      match: match == const $CopyWithPlaceholder()
          ? _value.match
          // ignore: cast_nullable_to_non_nullable
          : match as NotificationProfileWriteMatchEnum?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      rules: rules == const $CopyWithPlaceholder()
          ? _value.rules
          // ignore: cast_nullable_to_non_nullable
          : rules as List<NotificationProfileWriteRulesInner>,
    );
  }
}

extension $NotificationProfileWriteCopyWith on NotificationProfileWrite {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationProfileWrite.copyWith(...)` or like so:`instanceOfNotificationProfileWrite.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationProfileWriteCWProxy get copyWith =>
      _$NotificationProfileWriteCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationProfileWrite _$NotificationProfileWriteFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationProfileWrite', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'rules']);
  final val = NotificationProfileWrite(
    match: $checkedConvert(
      'match',
      (v) => $enumDecodeNullable(
        _$NotificationProfileWriteMatchEnumEnumMap,
        v,
        unknownValue: NotificationProfileWriteMatchEnum.unknownDefaultOpenApi,
      ),
    ),
    name: $checkedConvert('name', (v) => v as String),
    rules: $checkedConvert(
      'rules',
      (v) => (v as List<dynamic>)
          .map(
            (e) => NotificationProfileWriteRulesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationProfileWriteToJson(
  NotificationProfileWrite instance,
) => <String, dynamic>{
  'match': ?_$NotificationProfileWriteMatchEnumEnumMap[instance.match],
  'name': instance.name,
  'rules': instance.rules.map((e) => e.toJson()).toList(),
};

const _$NotificationProfileWriteMatchEnumEnumMap = {
  NotificationProfileWriteMatchEnum.any: 'any',
  NotificationProfileWriteMatchEnum.all: 'all',
  NotificationProfileWriteMatchEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
