// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_info_auth.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ServerInfoAuthCWProxy {
  ServerInfoAuth demo(bool demo);

  ServerInfoAuth enabled(bool enabled);

  ServerInfoAuth methods(List<ServerInfoAuthMethodsEnum> methods);

  ServerInfoAuth setupRequired(bool setupRequired);

  ServerInfoAuth tokenHeader(String tokenHeader);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ServerInfoAuth(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ServerInfoAuth(...).copyWith(id: 12, name: "My name")
  /// ````
  ServerInfoAuth call({
    bool demo,
    bool enabled,
    List<ServerInfoAuthMethodsEnum> methods,
    bool setupRequired,
    String tokenHeader,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfServerInfoAuth.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfServerInfoAuth.copyWith.fieldName(...)`
class _$ServerInfoAuthCWProxyImpl implements _$ServerInfoAuthCWProxy {
  const _$ServerInfoAuthCWProxyImpl(this._value);

  final ServerInfoAuth _value;

  @override
  ServerInfoAuth demo(bool demo) => this(demo: demo);

  @override
  ServerInfoAuth enabled(bool enabled) => this(enabled: enabled);

  @override
  ServerInfoAuth methods(List<ServerInfoAuthMethodsEnum> methods) =>
      this(methods: methods);

  @override
  ServerInfoAuth setupRequired(bool setupRequired) =>
      this(setupRequired: setupRequired);

  @override
  ServerInfoAuth tokenHeader(String tokenHeader) =>
      this(tokenHeader: tokenHeader);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ServerInfoAuth(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ServerInfoAuth(...).copyWith(id: 12, name: "My name")
  /// ````
  ServerInfoAuth call({
    Object? demo = const $CopyWithPlaceholder(),
    Object? enabled = const $CopyWithPlaceholder(),
    Object? methods = const $CopyWithPlaceholder(),
    Object? setupRequired = const $CopyWithPlaceholder(),
    Object? tokenHeader = const $CopyWithPlaceholder(),
  }) {
    return ServerInfoAuth(
      demo: demo == const $CopyWithPlaceholder()
          ? _value.demo
          // ignore: cast_nullable_to_non_nullable
          : demo as bool,
      enabled: enabled == const $CopyWithPlaceholder()
          ? _value.enabled
          // ignore: cast_nullable_to_non_nullable
          : enabled as bool,
      methods: methods == const $CopyWithPlaceholder()
          ? _value.methods
          // ignore: cast_nullable_to_non_nullable
          : methods as List<ServerInfoAuthMethodsEnum>,
      setupRequired: setupRequired == const $CopyWithPlaceholder()
          ? _value.setupRequired
          // ignore: cast_nullable_to_non_nullable
          : setupRequired as bool,
      tokenHeader: tokenHeader == const $CopyWithPlaceholder()
          ? _value.tokenHeader
          // ignore: cast_nullable_to_non_nullable
          : tokenHeader as String,
    );
  }
}

extension $ServerInfoAuthCopyWith on ServerInfoAuth {
  /// Returns a callable class that can be used as follows: `instanceOfServerInfoAuth.copyWith(...)` or like so:`instanceOfServerInfoAuth.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ServerInfoAuthCWProxy get copyWith => _$ServerInfoAuthCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServerInfoAuth _$ServerInfoAuthFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ServerInfoAuth',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'demo',
            'enabled',
            'methods',
            'setup_required',
            'token_header',
          ],
        );
        final val = ServerInfoAuth(
          demo: $checkedConvert('demo', (v) => v as bool),
          enabled: $checkedConvert('enabled', (v) => v as bool),
          methods: $checkedConvert(
            'methods',
            (v) => (v as List<dynamic>)
                .map(
                  (e) => $enumDecode(
                    _$ServerInfoAuthMethodsEnumEnumMap,
                    e,
                    unknownValue:
                        ServerInfoAuthMethodsEnum.unknownDefaultOpenApi,
                  ),
                )
                .toList(),
          ),
          setupRequired: $checkedConvert('setup_required', (v) => v as bool),
          tokenHeader: $checkedConvert('token_header', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'setupRequired': 'setup_required',
        'tokenHeader': 'token_header',
      },
    );

Map<String, dynamic> _$ServerInfoAuthToJson(ServerInfoAuth instance) =>
    <String, dynamic>{
      'demo': instance.demo,
      'enabled': instance.enabled,
      'methods': instance.methods
          .map((e) => _$ServerInfoAuthMethodsEnumEnumMap[e]!)
          .toList(),
      'setup_required': instance.setupRequired,
      'token_header': instance.tokenHeader,
    };

const _$ServerInfoAuthMethodsEnumEnumMap = {
  ServerInfoAuthMethodsEnum.pairingCode: 'pairing_code',
  ServerInfoAuthMethodsEnum.password: 'password',
  ServerInfoAuthMethodsEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
