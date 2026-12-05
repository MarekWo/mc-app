// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_contact.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PendingContactCWProxy {
  PendingContact lastAdvert(int? lastAdvert);

  PendingContact lat(num? lat);

  PendingContact lon(num? lon);

  PendingContact name(String name);

  PendingContact publicKey(String publicKey);

  PendingContact type(int type);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PendingContact(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PendingContact(...).copyWith(id: 12, name: "My name")
  /// ````
  PendingContact call({
    int? lastAdvert,
    num? lat,
    num? lon,
    String name,
    String publicKey,
    int type,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPendingContact.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPendingContact.copyWith.fieldName(...)`
class _$PendingContactCWProxyImpl implements _$PendingContactCWProxy {
  const _$PendingContactCWProxyImpl(this._value);

  final PendingContact _value;

  @override
  PendingContact lastAdvert(int? lastAdvert) => this(lastAdvert: lastAdvert);

  @override
  PendingContact lat(num? lat) => this(lat: lat);

  @override
  PendingContact lon(num? lon) => this(lon: lon);

  @override
  PendingContact name(String name) => this(name: name);

  @override
  PendingContact publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  PendingContact type(int type) => this(type: type);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PendingContact(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PendingContact(...).copyWith(id: 12, name: "My name")
  /// ````
  PendingContact call({
    Object? lastAdvert = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
  }) {
    return PendingContact(
      lastAdvert: lastAdvert == const $CopyWithPlaceholder()
          ? _value.lastAdvert
          // ignore: cast_nullable_to_non_nullable
          : lastAdvert as int?,
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num?,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as int,
    );
  }
}

extension $PendingContactCopyWith on PendingContact {
  /// Returns a callable class that can be used as follows: `instanceOfPendingContact.copyWith(...)` or like so:`instanceOfPendingContact.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PendingContactCWProxy get copyWith => _$PendingContactCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingContact _$PendingContactFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'PendingContact',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'last_advert',
        'lat',
        'lon',
        'name',
        'public_key',
        'type',
      ],
    );
    final val = PendingContact(
      lastAdvert: $checkedConvert('last_advert', (v) => (v as num?)?.toInt()),
      lat: $checkedConvert('lat', (v) => v as num?),
      lon: $checkedConvert('lon', (v) => v as num?),
      name: $checkedConvert('name', (v) => v as String),
      publicKey: $checkedConvert('public_key', (v) => v as String),
      type: $checkedConvert('type', (v) => (v as num).toInt()),
    );
    return val;
  },
  fieldKeyMap: const {'lastAdvert': 'last_advert', 'publicKey': 'public_key'},
);

Map<String, dynamic> _$PendingContactToJson(PendingContact instance) =>
    <String, dynamic>{
      'last_advert': instance.lastAdvert,
      'lat': instance.lat,
      'lon': instance.lon,
      'name': instance.name,
      'public_key': instance.publicKey,
      'type': instance.type,
    };
