// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_info.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ServerInfoCWProxy {
  ServerInfo apiRevision(int apiRevision);

  ServerInfo apiVersion(int apiVersion);

  ServerInfo auth(ServerInfoAuth auth);

  ServerInfo build(String build);

  ServerInfo features(List<String> features);

  ServerInfo instance(String instance);

  ServerInfo minApp(String? minApp);

  ServerInfo name(String name);

  ServerInfo version(String version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ServerInfo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ServerInfo(...).copyWith(id: 12, name: "My name")
  /// ````
  ServerInfo call({
    int apiRevision,
    int apiVersion,
    ServerInfoAuth auth,
    String build,
    List<String> features,
    String instance,
    String? minApp,
    String name,
    String version,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfServerInfo.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfServerInfo.copyWith.fieldName(...)`
class _$ServerInfoCWProxyImpl implements _$ServerInfoCWProxy {
  const _$ServerInfoCWProxyImpl(this._value);

  final ServerInfo _value;

  @override
  ServerInfo apiRevision(int apiRevision) => this(apiRevision: apiRevision);

  @override
  ServerInfo apiVersion(int apiVersion) => this(apiVersion: apiVersion);

  @override
  ServerInfo auth(ServerInfoAuth auth) => this(auth: auth);

  @override
  ServerInfo build(String build) => this(build: build);

  @override
  ServerInfo features(List<String> features) => this(features: features);

  @override
  ServerInfo instance(String instance) => this(instance: instance);

  @override
  ServerInfo minApp(String? minApp) => this(minApp: minApp);

  @override
  ServerInfo name(String name) => this(name: name);

  @override
  ServerInfo version(String version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ServerInfo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ServerInfo(...).copyWith(id: 12, name: "My name")
  /// ````
  ServerInfo call({
    Object? apiRevision = const $CopyWithPlaceholder(),
    Object? apiVersion = const $CopyWithPlaceholder(),
    Object? auth = const $CopyWithPlaceholder(),
    Object? build = const $CopyWithPlaceholder(),
    Object? features = const $CopyWithPlaceholder(),
    Object? instance = const $CopyWithPlaceholder(),
    Object? minApp = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return ServerInfo(
      apiRevision: apiRevision == const $CopyWithPlaceholder()
          ? _value.apiRevision
          // ignore: cast_nullable_to_non_nullable
          : apiRevision as int,
      apiVersion: apiVersion == const $CopyWithPlaceholder()
          ? _value.apiVersion
          // ignore: cast_nullable_to_non_nullable
          : apiVersion as int,
      auth: auth == const $CopyWithPlaceholder()
          ? _value.auth
          // ignore: cast_nullable_to_non_nullable
          : auth as ServerInfoAuth,
      build: build == const $CopyWithPlaceholder()
          ? _value.build
          // ignore: cast_nullable_to_non_nullable
          : build as String,
      features: features == const $CopyWithPlaceholder()
          ? _value.features
          // ignore: cast_nullable_to_non_nullable
          : features as List<String>,
      instance: instance == const $CopyWithPlaceholder()
          ? _value.instance
          // ignore: cast_nullable_to_non_nullable
          : instance as String,
      minApp: minApp == const $CopyWithPlaceholder()
          ? _value.minApp
          // ignore: cast_nullable_to_non_nullable
          : minApp as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $ServerInfoCopyWith on ServerInfo {
  /// Returns a callable class that can be used as follows: `instanceOfServerInfo.copyWith(...)` or like so:`instanceOfServerInfo.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ServerInfoCWProxy get copyWith => _$ServerInfoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServerInfo _$ServerInfoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'ServerInfo',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'api_revision',
        'api_version',
        'auth',
        'build',
        'features',
        'instance',
        'min_app',
        'name',
        'version',
      ],
    );
    final val = ServerInfo(
      apiRevision: $checkedConvert('api_revision', (v) => (v as num).toInt()),
      apiVersion: $checkedConvert('api_version', (v) => (v as num).toInt()),
      auth: $checkedConvert(
        'auth',
        (v) => ServerInfoAuth.fromJson(v as Map<String, dynamic>),
      ),
      build: $checkedConvert('build', (v) => v as String),
      features: $checkedConvert(
        'features',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      instance: $checkedConvert('instance', (v) => v as String),
      minApp: $checkedConvert('min_app', (v) => v as String?),
      name: $checkedConvert('name', (v) => v as String),
      version: $checkedConvert('version', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {
    'apiRevision': 'api_revision',
    'apiVersion': 'api_version',
    'minApp': 'min_app',
  },
);

Map<String, dynamic> _$ServerInfoToJson(ServerInfo instance) =>
    <String, dynamic>{
      'api_revision': instance.apiRevision,
      'api_version': instance.apiVersion,
      'auth': instance.auth.toJson(),
      'build': instance.build,
      'features': instance.features,
      'instance': instance.instance,
      'min_app': instance.minApp,
      'name': instance.name,
      'version': instance.version,
    };
