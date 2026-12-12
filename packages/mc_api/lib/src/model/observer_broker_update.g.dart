// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_broker_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverBrokerUpdateCWProxy {
  ObserverBrokerUpdate host(String? host);

  ObserverBrokerUpdate isDisabled(bool? isDisabled);

  ObserverBrokerUpdate name(String? name);

  ObserverBrokerUpdate password(String? password);

  ObserverBrokerUpdate port(int? port);

  ObserverBrokerUpdate preset(String? preset);

  ObserverBrokerUpdate tlsVerify(bool? tlsVerify);

  ObserverBrokerUpdate useTls(bool? useTls);

  ObserverBrokerUpdate username(String? username);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerUpdate call({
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

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverBrokerUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverBrokerUpdate.copyWith.fieldName(...)`
class _$ObserverBrokerUpdateCWProxyImpl
    implements _$ObserverBrokerUpdateCWProxy {
  const _$ObserverBrokerUpdateCWProxyImpl(this._value);

  final ObserverBrokerUpdate _value;

  @override
  ObserverBrokerUpdate host(String? host) => this(host: host);

  @override
  ObserverBrokerUpdate isDisabled(bool? isDisabled) =>
      this(isDisabled: isDisabled);

  @override
  ObserverBrokerUpdate name(String? name) => this(name: name);

  @override
  ObserverBrokerUpdate password(String? password) => this(password: password);

  @override
  ObserverBrokerUpdate port(int? port) => this(port: port);

  @override
  ObserverBrokerUpdate preset(String? preset) => this(preset: preset);

  @override
  ObserverBrokerUpdate tlsVerify(bool? tlsVerify) => this(tlsVerify: tlsVerify);

  @override
  ObserverBrokerUpdate useTls(bool? useTls) => this(useTls: useTls);

  @override
  ObserverBrokerUpdate username(String? username) => this(username: username);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBrokerUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBrokerUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBrokerUpdate call({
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
    return ObserverBrokerUpdate(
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

extension $ObserverBrokerUpdateCopyWith on ObserverBrokerUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfObserverBrokerUpdate.copyWith(...)` or like so:`instanceOfObserverBrokerUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverBrokerUpdateCWProxy get copyWith =>
      _$ObserverBrokerUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverBrokerUpdate _$ObserverBrokerUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ObserverBrokerUpdate',
  json,
  ($checkedConvert) {
    final val = ObserverBrokerUpdate(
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

Map<String, dynamic> _$ObserverBrokerUpdateToJson(
  ObserverBrokerUpdate instance,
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
