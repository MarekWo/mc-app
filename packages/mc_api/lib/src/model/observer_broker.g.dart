// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_broker.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverBrokerCWProxy {
  ObserverBroker connected(bool connected);

  ObserverBroker hasPassword(bool hasPassword);

  ObserverBroker host(String host);

  ObserverBroker id(int id);

  ObserverBroker isDisabled(bool isDisabled);

  ObserverBroker lastError(String? lastError);

  ObserverBroker name(String name);

  ObserverBroker port(int? port);

  ObserverBroker preset(String? preset);

  ObserverBroker tlsVerify(bool tlsVerify);

  ObserverBroker tokenAuth(bool tokenAuth);

  ObserverBroker useTls(bool useTls);

  ObserverBroker username(String username);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBroker(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBroker(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBroker call({
    bool connected,
    bool hasPassword,
    String host,
    int id,
    bool isDisabled,
    String? lastError,
    String name,
    int? port,
    String? preset,
    bool tlsVerify,
    bool tokenAuth,
    bool useTls,
    String username,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverBroker.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverBroker.copyWith.fieldName(...)`
class _$ObserverBrokerCWProxyImpl implements _$ObserverBrokerCWProxy {
  const _$ObserverBrokerCWProxyImpl(this._value);

  final ObserverBroker _value;

  @override
  ObserverBroker connected(bool connected) => this(connected: connected);

  @override
  ObserverBroker hasPassword(bool hasPassword) =>
      this(hasPassword: hasPassword);

  @override
  ObserverBroker host(String host) => this(host: host);

  @override
  ObserverBroker id(int id) => this(id: id);

  @override
  ObserverBroker isDisabled(bool isDisabled) => this(isDisabled: isDisabled);

  @override
  ObserverBroker lastError(String? lastError) => this(lastError: lastError);

  @override
  ObserverBroker name(String name) => this(name: name);

  @override
  ObserverBroker port(int? port) => this(port: port);

  @override
  ObserverBroker preset(String? preset) => this(preset: preset);

  @override
  ObserverBroker tlsVerify(bool tlsVerify) => this(tlsVerify: tlsVerify);

  @override
  ObserverBroker tokenAuth(bool tokenAuth) => this(tokenAuth: tokenAuth);

  @override
  ObserverBroker useTls(bool useTls) => this(useTls: useTls);

  @override
  ObserverBroker username(String username) => this(username: username);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverBroker(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverBroker(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverBroker call({
    Object? connected = const $CopyWithPlaceholder(),
    Object? hasPassword = const $CopyWithPlaceholder(),
    Object? host = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? isDisabled = const $CopyWithPlaceholder(),
    Object? lastError = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? port = const $CopyWithPlaceholder(),
    Object? preset = const $CopyWithPlaceholder(),
    Object? tlsVerify = const $CopyWithPlaceholder(),
    Object? tokenAuth = const $CopyWithPlaceholder(),
    Object? useTls = const $CopyWithPlaceholder(),
    Object? username = const $CopyWithPlaceholder(),
  }) {
    return ObserverBroker(
      connected: connected == const $CopyWithPlaceholder()
          ? _value.connected
          // ignore: cast_nullable_to_non_nullable
          : connected as bool,
      hasPassword: hasPassword == const $CopyWithPlaceholder()
          ? _value.hasPassword
          // ignore: cast_nullable_to_non_nullable
          : hasPassword as bool,
      host: host == const $CopyWithPlaceholder()
          ? _value.host
          // ignore: cast_nullable_to_non_nullable
          : host as String,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
      isDisabled: isDisabled == const $CopyWithPlaceholder()
          ? _value.isDisabled
          // ignore: cast_nullable_to_non_nullable
          : isDisabled as bool,
      lastError: lastError == const $CopyWithPlaceholder()
          ? _value.lastError
          // ignore: cast_nullable_to_non_nullable
          : lastError as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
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
          : tlsVerify as bool,
      tokenAuth: tokenAuth == const $CopyWithPlaceholder()
          ? _value.tokenAuth
          // ignore: cast_nullable_to_non_nullable
          : tokenAuth as bool,
      useTls: useTls == const $CopyWithPlaceholder()
          ? _value.useTls
          // ignore: cast_nullable_to_non_nullable
          : useTls as bool,
      username: username == const $CopyWithPlaceholder()
          ? _value.username
          // ignore: cast_nullable_to_non_nullable
          : username as String,
    );
  }
}

extension $ObserverBrokerCopyWith on ObserverBroker {
  /// Returns a callable class that can be used as follows: `instanceOfObserverBroker.copyWith(...)` or like so:`instanceOfObserverBroker.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverBrokerCWProxy get copyWith => _$ObserverBrokerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverBroker _$ObserverBrokerFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ObserverBroker',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'connected',
            'has_password',
            'host',
            'id',
            'is_disabled',
            'last_error',
            'name',
            'port',
            'preset',
            'tls_verify',
            'token_auth',
            'use_tls',
            'username',
          ],
        );
        final val = ObserverBroker(
          connected: $checkedConvert('connected', (v) => v as bool),
          hasPassword: $checkedConvert('has_password', (v) => v as bool),
          host: $checkedConvert('host', (v) => v as String),
          id: $checkedConvert('id', (v) => (v as num).toInt()),
          isDisabled: $checkedConvert('is_disabled', (v) => v as bool),
          lastError: $checkedConvert('last_error', (v) => v as String?),
          name: $checkedConvert('name', (v) => v as String),
          port: $checkedConvert('port', (v) => (v as num?)?.toInt()),
          preset: $checkedConvert('preset', (v) => v as String?),
          tlsVerify: $checkedConvert('tls_verify', (v) => v as bool),
          tokenAuth: $checkedConvert('token_auth', (v) => v as bool),
          useTls: $checkedConvert('use_tls', (v) => v as bool),
          username: $checkedConvert('username', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'hasPassword': 'has_password',
        'isDisabled': 'is_disabled',
        'lastError': 'last_error',
        'tlsVerify': 'tls_verify',
        'tokenAuth': 'token_auth',
        'useTls': 'use_tls',
      },
    );

Map<String, dynamic> _$ObserverBrokerToJson(ObserverBroker instance) =>
    <String, dynamic>{
      'connected': instance.connected,
      'has_password': instance.hasPassword,
      'host': instance.host,
      'id': instance.id,
      'is_disabled': instance.isDisabled,
      'last_error': instance.lastError,
      'name': instance.name,
      'port': instance.port,
      'preset': instance.preset,
      'tls_verify': instance.tlsVerify,
      'token_auth': instance.tokenAuth,
      'use_tls': instance.useTls,
      'username': instance.username,
    };
