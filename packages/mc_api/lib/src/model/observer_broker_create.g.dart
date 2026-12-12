// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_broker_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverBrokerCreateCWProxy {
  ObserverBrokerCreate host(String? host);

  ObserverBrokerCreate isDisabled(bool? isDisabled);

  ObserverBrokerCreate name(String? name);

  ObserverBrokerCreate password(String? password);

  ObserverBrokerCreate port(int? port);

  ObserverBrokerCreate preset(String? preset);

  ObserverBrokerCreate tlsVerify(bool? tlsVerify);

  ObserverBrokerCreate useTls(bool? useTls);

  ObserverBrokerCreate username(String? username);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerCreate call({
    String? host,
    bool? isDisabled,
    String? name,
    String? password,
    int? port,
    String? preset,
    bool? tlsVerify,
    bool? useTls,
    String? username,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverBrokerCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverBrokerCreate.copyWith.fieldName(...)`
class _$ObserverBrokerCreateCWProxyImpl
    implements _$ObserverBrokerCreateCWProxy {
  const _$ObserverBrokerCreateCWProxyImpl(this._value);

  final ObserverBrokerCreate _value;

  @override
  ObserverBrokerCreate host(String? host) => this(host: host);

  @override
  ObserverBrokerCreate isDisabled(bool? isDisabled) =>
      this(isDisabled: isDisabled);

  @override
  ObserverBrokerCreate name(String? name) => this(name: name);

  @override
  ObserverBrokerCreate password(String? password) => this(password: password);

  @override
  ObserverBrokerCreate port(int? port) => this(port: port);

  @override
  ObserverBrokerCreate preset(String? preset) => this(preset: preset);

  @override
  ObserverBrokerCreate tlsVerify(bool? tlsVerify) => this(tlsVerify: tlsVerify);

  @override
  ObserverBrokerCreate useTls(bool? useTls) => this(useTls: useTls);

  @override
  ObserverBrokerCreate username(String? username) => this(username: username);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerCreate call({
    Object? host = const $CopyWithPlaceholder(),
    Object? isDisabled = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? password = const $CopyWithPlaceholder(),
    Object? port = const $CopyWithPlaceholder(),
    Object? preset = const $CopyWithPlaceholder(),
    Object? tlsVerify = const $CopyWithPlaceholder(),
    Object? useTls = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
  }) {
    return ObserverBrokerCreate(
      host: host == const $CopyWithPlaceholder()
          ? _value.host
          // ignore: cast_nullable_to_non_nullable
          : host as String?,
      isDisabled: isDisabled == const $CopyWithPlaceholder()
          ? _value.isDisabled
          // ignore: cast_nullable_to_non_nullable
          : isDisabled as bool?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
      port: port == const $CopyWithPlaceholder()
          ? _value.port
          // ignore: cast_nullable_to_non_nullable
          : port as int?,
      preset: preset == const $CopyWithPlaceholder()
          ? _value.preset
          // ignore: cast_nullable_to_non_nullable
          : preset as String?,
      tlsVerify: tlsVerify == const $CopyWithPlaceholder()
          ? _value.tlsVerify
          // ignore: cast_nullable_to_non_nullable
          : tlsVerify as bool?,
      useTls: useTls == const $CopyWithPlaceholder()
          ? _value.useTls
          // ignore: cast_nullable_to_non_nullable
          : useTls as bool?,
      username: username == const $CopyWithPlaceholder()
          ? _value.username
          // ignore: cast_nullable_to_non_nullable
          : username as String?,
    );
  }
}

extension $ObserverBrokerCreateCopyWith on ObserverBrokerCreate {
  /// Returns a callable class that can be used as follows: `instanceOfObserverBrokerCreate.copyWith(...)` or like so:`instanceOfObserverBrokerCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverBrokerCreateCWProxy get copyWith =>
      _$ObserverBrokerCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverBrokerCreate _$ObserverBrokerCreateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ObserverBrokerCreate',
  json,
  ($checkedConvert) {
    final val = ObserverBrokerCreate(
      host: $checkedConvert('host', (v) => v as String?),
      isDisabled: $checkedConvert('is_disabled', (v) => v as bool?),
      name: $checkedConvert('name', (v) => v as String?),
      password: $checkedConvert('password', (v) => v as String?),
      port: $checkedConvert('port', (v) => (v as num?)?.toInt()),
      preset: $checkedConvert('preset', (v) => v as String?),
      tlsVerify: $checkedConvert('tls_verify', (v) => v as bool?),
      useTls: $checkedConvert('use_tls', (v) => v as bool?),
      username: $checkedConvert('username', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'isDisabled': 'is_disabled',
    'tlsVerify': 'tls_verify',
    'useTls': 'use_tls',
  },
);

Map<String, dynamic> _$ObserverBrokerCreateToJson(
  ObserverBrokerCreate instance,
) => <String, dynamic>{
  'host': ?instance.host,
  'is_disabled': ?instance.isDisabled,
  'name': ?instance.name,
  'password': ?instance.password,
  'port': ?instance.port,
  'preset': ?instance.preset,
  'tls_verify': ?instance.tlsVerify,
  'use_tls': ?instance.useTls,
  'username': ?instance.username,
};
