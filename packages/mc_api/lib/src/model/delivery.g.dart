// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeliveryCWProxy {
  Delivery attempt(int? attempt);

  Delivery hashSize(int hashSize);

  Delivery maxAttempts(int? maxAttempts);

  Delivery path(String? path);

  Delivery route(String? route);

  Delivery snr(num? snr);

  Delivery status(String status);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Delivery(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Delivery(...).copyWith(id: 12, name: "My name")
  /// ````
  Delivery call({
    int? attempt,
    int hashSize,
    int? maxAttempts,
    String? path,
    String? route,
    num? snr,
    String status,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDelivery.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDelivery.copyWith.fieldName(...)`
class _$DeliveryCWProxyImpl implements _$DeliveryCWProxy {
  const _$DeliveryCWProxyImpl(this._value);

  final Delivery _value;

  @override
  Delivery attempt(int? attempt) => this(attempt: attempt);

  @override
  Delivery hashSize(int hashSize) => this(hashSize: hashSize);

  @override
  Delivery maxAttempts(int? maxAttempts) => this(maxAttempts: maxAttempts);

  @override
  Delivery path(String? path) => this(path: path);

  @override
  Delivery route(String? route) => this(route: route);

  @override
  Delivery snr(num? snr) => this(snr: snr);

  @override
  Delivery status(String status) => this(status: status);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Delivery(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Delivery(...).copyWith(id: 12, name: "My name")
  /// ````
  Delivery call({
    Object? attempt = const $CopyWithPlaceholder(),
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? maxAttempts = const $CopyWithPlaceholder(),
    Object? path = const $CopyWithPlaceholder(),
    Object? route = const $CopyWithPlaceholder(),
    Object? snr = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return Delivery(
      attempt: attempt == const $CopyWithPlaceholder()
          ? _value.attempt
          // ignore: cast_nullable_to_non_nullable
          : attempt as int?,
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as int,
      maxAttempts: maxAttempts == const $CopyWithPlaceholder()
          ? _value.maxAttempts
          // ignore: cast_nullable_to_non_nullable
          : maxAttempts as int?,
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as String?,
      route: route == const $CopyWithPlaceholder()
          ? _value.route
          // ignore: cast_nullable_to_non_nullable
          : route as String?,
      snr: snr == const $CopyWithPlaceholder()
          ? _value.snr
          // ignore: cast_nullable_to_non_nullable
          : snr as num?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as String,
    );
  }
}

extension $DeliveryCopyWith on Delivery {
  /// Returns a callable class that can be used as follows: `instanceOfDelivery.copyWith(...)` or like so:`instanceOfDelivery.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeliveryCWProxy get copyWith => _$DeliveryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Delivery _$DeliveryFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Delivery',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'attempt',
        'hash_size',
        'max_attempts',
        'path',
        'route',
        'snr',
        'status',
      ],
    );
    final val = Delivery(
      attempt: $checkedConvert('attempt', (v) => (v as num?)?.toInt()),
      hashSize: $checkedConvert('hash_size', (v) => (v as num).toInt()),
      maxAttempts: $checkedConvert('max_attempts', (v) => (v as num?)?.toInt()),
      path: $checkedConvert('path', (v) => v as String?),
      route: $checkedConvert('route', (v) => v as String?),
      snr: $checkedConvert('snr', (v) => v as num?),
      status: $checkedConvert('status', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {'hashSize': 'hash_size', 'maxAttempts': 'max_attempts'},
);

Map<String, dynamic> _$DeliveryToJson(Delivery instance) => <String, dynamic>{
  'attempt': instance.attempt,
  'hash_size': instance.hashSize,
  'max_attempts': instance.maxAttempts,
  'path': instance.path,
  'route': instance.route,
  'snr': instance.snr,
  'status': instance.status,
};
