// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_profile.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationProfileCWProxy {
  NotificationProfile id(String id);

  NotificationProfile match(NotificationProfileMatchEnum match);

  NotificationProfile name(String name);

  NotificationProfile rules(List<NotificationProfileRulesInner> rules);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfile(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfile call({
    String id,
    NotificationProfileMatchEnum match,
    String name,
    List<NotificationProfileRulesInner> rules,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotificationProfile.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotificationProfile.copyWith.fieldName(...)`
class _$NotificationProfileCWProxyImpl implements _$NotificationProfileCWProxy {
  const _$NotificationProfileCWProxyImpl(this._value);

  final NotificationProfile _value;

  @override
  NotificationProfile id(String id) => this(id: id);

  @override
  NotificationProfile match(NotificationProfileMatchEnum match) =>
      this(match: match);

  @override
  NotificationProfile name(String name) => this(name: name);

  @override
  NotificationProfile rules(List<NotificationProfileRulesInner> rules) =>
      this(rules: rules);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotificationProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotificationProfile(...).copyWith(id: 12, name: "My name")
  /// ````
  NotificationProfile call({
    Object? id = const $CopyWithPlaceholder(),
    Object? match = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? rules = const $CopyWithPlaceholder(),
  }) {
    return NotificationProfile(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      match: match == const $CopyWithPlaceholder()
          ? _value.match
          // ignore: cast_nullable_to_non_nullable
          : match as NotificationProfileMatchEnum,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      rules: rules == const $CopyWithPlaceholder()
          ? _value.rules
          // ignore: cast_nullable_to_non_nullable
          : rules as List<NotificationProfileRulesInner>,
    );
  }
}

extension $NotificationProfileCopyWith on NotificationProfile {
  /// Returns a callable class that can be used as follows: `instanceOfNotificationProfile.copyWith(...)` or like so:`instanceOfNotificationProfile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationProfileCWProxy get copyWith =>
      _$NotificationProfileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationProfile _$NotificationProfileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NotificationProfile', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'match', 'name', 'rules']);
      final val = NotificationProfile(
        id: $checkedConvert('id', (v) => v as String),
        match: $checkedConvert(
          'match',
          (v) => $enumDecode(
            _$NotificationProfileMatchEnumEnumMap,
            v,
            unknownValue: NotificationProfileMatchEnum.unknownDefaultOpenApi,
          ),
        ),
        name: $checkedConvert('name', (v) => v as String),
        rules: $checkedConvert(
          'rules',
          (v) => (v as List<dynamic>)
              .map(
                (e) => NotificationProfileRulesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$NotificationProfileToJson(
  NotificationProfile instance,
) => <String, dynamic>{
  'id': instance.id,
  'match': _$NotificationProfileMatchEnumEnumMap[instance.match]!,
  'name': instance.name,
  'rules': instance.rules.map((e) => e.toJson()).toList(),
};

const _$NotificationProfileMatchEnumEnumMap = {
  NotificationProfileMatchEnum.any: 'any',
  NotificationProfileMatchEnum.all: 'all',
  NotificationProfileMatchEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
