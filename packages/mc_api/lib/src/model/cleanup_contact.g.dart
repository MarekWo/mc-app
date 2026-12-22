// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_contact.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupContactCWProxy {
  CleanupContact distanceKm(num? distanceKm);

  CleanupContact firstSeen(int? firstSeen);

  CleanupContact ignored(bool ignored);

  CleanupContact lastSeen(int? lastSeen);

  CleanupContact name(String name);

  CleanupContact newer(CleanupContactNewer? newer);

  CleanupContact onDevice(bool onDevice);

  CleanupContact publicKey(String publicKey);

  CleanupContact reasons(List<String> reasons);

  CleanupContact type(int type);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupContact(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupContact(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupContact call({
    num? distanceKm,
    int? firstSeen,
    bool ignored,
    int? lastSeen,
    String name,
    CleanupContactNewer? newer,
    bool onDevice,
    String publicKey,
    List<String> reasons,
    int type,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupContact.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupContact.copyWith.fieldName(...)`
class _$CleanupContactCWProxyImpl implements _$CleanupContactCWProxy {
  const _$CleanupContactCWProxyImpl(this._value);

  final CleanupContact _value;

  @override
  CleanupContact distanceKm(num? distanceKm) => this(distanceKm: distanceKm);

  @override
  CleanupContact firstSeen(int? firstSeen) => this(firstSeen: firstSeen);

  @override
  CleanupContact ignored(bool ignored) => this(ignored: ignored);

  @override
  CleanupContact lastSeen(int? lastSeen) => this(lastSeen: lastSeen);

  @override
  CleanupContact name(String name) => this(name: name);

  @override
  CleanupContact newer(CleanupContactNewer? newer) => this(newer: newer);

  @override
  CleanupContact onDevice(bool onDevice) => this(onDevice: onDevice);

  @override
  CleanupContact publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  CleanupContact reasons(List<String> reasons) => this(reasons: reasons);

  @override
  CleanupContact type(int type) => this(type: type);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupContact(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupContact(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupContact call({
    Object? distanceKm = const $CopyWithPlaceholder(),
    Object? firstSeen = const $CopyWithPlaceholder(),
    Object? ignored = const $CopyWithPlaceholder(),
    Object? lastSeen = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? newer = const $CopyWithPlaceholder(),
    Object? onDevice = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? reasons = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
  }) {
    return CleanupContact(
      distanceKm: distanceKm == const $CopyWithPlaceholder()
          ? _value.distanceKm
          // ignore: cast_nullable_to_non_nullable
          : distanceKm as num?,
      firstSeen: firstSeen == const $CopyWithPlaceholder()
          ? _value.firstSeen
          // ignore: cast_nullable_to_non_nullable
          : firstSeen as int?,
      ignored: ignored == const $CopyWithPlaceholder()
          ? _value.ignored
          // ignore: cast_nullable_to_non_nullable
          : ignored as bool,
      lastSeen: lastSeen == const $CopyWithPlaceholder()
          ? _value.lastSeen
          // ignore: cast_nullable_to_non_nullable
          : lastSeen as int?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      newer: newer == const $CopyWithPlaceholder()
          ? _value.newer
          // ignore: cast_nullable_to_non_nullable
          : newer as CleanupContactNewer?,
      onDevice: onDevice == const $CopyWithPlaceholder()
          ? _value.onDevice
          // ignore: cast_nullable_to_non_nullable
          : onDevice as bool,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
      reasons: reasons == const $CopyWithPlaceholder()
          ? _value.reasons
          // ignore: cast_nullable_to_non_nullable
          : reasons as List<String>,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as int,
    );
  }
}

extension $CleanupContactCopyWith on CleanupContact {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupContact.copyWith(...)` or like so:`instanceOfCleanupContact.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupContactCWProxy get copyWith => _$CleanupContactCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupContact _$CleanupContactFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'CleanupContact',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'distance_km',
            'first_seen',
            'ignored',
            'last_seen',
            'name',
            'newer',
            'on_device',
            'public_key',
            'reasons',
            'type',
          ],
        );
        final val = CleanupContact(
          distanceKm: $checkedConvert('distance_km', (v) => v as num?),
          firstSeen: $checkedConvert('first_seen', (v) => (v as num?)?.toInt()),
          ignored: $checkedConvert('ignored', (v) => v as bool),
          lastSeen: $checkedConvert('last_seen', (v) => (v as num?)?.toInt()),
          name: $checkedConvert('name', (v) => v as String),
          newer: $checkedConvert(
            'newer',
            (v) => v == null
                ? null
                : CleanupContactNewer.fromJson(v as Map<String, dynamic>),
          ),
          onDevice: $checkedConvert('on_device', (v) => v as bool),
          publicKey: $checkedConvert('public_key', (v) => v as String),
          reasons: $checkedConvert(
            'reasons',
            (v) => (v as List<dynamic>).map((e) => e as String).toList(),
          ),
          type: $checkedConvert('type', (v) => (v as num).toInt()),
        );
        return val;
      },
      fieldKeyMap: const {
        'distanceKm': 'distance_km',
        'firstSeen': 'first_seen',
        'lastSeen': 'last_seen',
        'onDevice': 'on_device',
        'publicKey': 'public_key',
      },
    );

Map<String, dynamic> _$CleanupContactToJson(CleanupContact instance) =>
    <String, dynamic>{
      'distance_km': instance.distanceKm,
      'first_seen': instance.firstSeen,
      'ignored': instance.ignored,
      'last_seen': instance.lastSeen,
      'name': instance.name,
      'newer': instance.newer?.toJson(),
      'on_device': instance.onDevice,
      'public_key': instance.publicKey,
      'reasons': instance.reasons,
      'type': instance.type,
    };
