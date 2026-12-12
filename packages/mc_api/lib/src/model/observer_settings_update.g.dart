// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverSettingsUpdateCWProxy {
  ObserverSettingsUpdate advertIntervalHours(int? advertIntervalHours);

  ObserverSettingsUpdate enabled(bool? enabled);

  ObserverSettingsUpdate iata(String? iata);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverSettingsUpdate call({
    int? advertIntervalHours,
    bool? enabled,
    String? iata,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverSettingsUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverSettingsUpdate.copyWith.fieldName(...)`
class _$ObserverSettingsUpdateCWProxyImpl
    implements _$ObserverSettingsUpdateCWProxy {
  const _$ObserverSettingsUpdateCWProxyImpl(this._value);

  final ObserverSettingsUpdate _value;

  @override
  ObserverSettingsUpdate advertIntervalHours(int? advertIntervalHours) =>
      this(advertIntervalHours: advertIntervalHours);

  @override
  ObserverSettingsUpdate enabled(bool? enabled) => this(enabled: enabled);

  @override
  ObserverSettingsUpdate iata(String? iata) => this(iata: iata);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverSettingsUpdate call({
    Object? advertIntervalHours = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
    Object? iata = const $CopyWithPlaceholder(),
  }) {
    return ObserverSettingsUpdate(
      advertIntervalHours: advertIntervalHours == const $CopyWithPlaceholder()
          ? _value.advertIntervalHours
          // ignore: cast_nullable_to_non_nullable
          : advertIntervalHours as int?,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool?,
      iata: iata == const $CopyWithPlaceholder()
          ? _value.iata
          // ignore: cast_nullable_to_non_nullable
          : iata as String?,
    );
  }
}

extension $ObserverSettingsUpdateCopyWith on ObserverSettingsUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfObserverSettingsUpdate.copyWith(...)` or like so:`instanceOfObserverSettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverSettingsUpdateCWProxy get copyWith =>
      _$ObserverSettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverSettingsUpdate _$ObserverSettingsUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ObserverSettingsUpdate',
  json,
  ($checkedConvert) {
    final val = ObserverSettingsUpdate(
      advertIntervalHours: $checkedConvert(
        'advert_interval_hours',
        (v) => (v as num?)?.toInt(),
      ),
      enabled: $checkedConvert('enabled', (v) => v as bool?),
      iata: $checkedConvert('iata', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {'advertIntervalHours': 'advert_interval_hours'},
);

Map<String, dynamic> _$ObserverSettingsUpdateToJson(
  ObserverSettingsUpdate instance,
) => <String, dynamic>{
  'advert_interval_hours': ?instance.advertIntervalHours,
  'enabled': ?instance.enabled,
  'iata': ?instance.iata,
};
