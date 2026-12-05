// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuthSettingsCWProxy {
  AuthSettings demo(bool demo);

  AuthSettings passwordManagedByEnv(bool passwordManagedByEnv);

  AuthSettings viewerCanSend(bool viewerCanSend);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthSettings call({bool demo, bool passwordManagedByEnv, bool viewerCanSend});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuthSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuthSettings.copyWith.fieldName(...)`
class _$AuthSettingsCWProxyImpl implements _$AuthSettingsCWProxy {
  const _$AuthSettingsCWProxyImpl(this._value);

  final AuthSettings _value;

  @override
  AuthSettings demo(bool demo) => this(demo: demo);

  @override
  AuthSettings passwordManagedByEnv(bool passwordManagedByEnv) =>
      this(passwordManagedByEnv: passwordManagedByEnv);

  @override
  AuthSettings viewerCanSend(bool viewerCanSend) =>
      this(viewerCanSend: viewerCanSend);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthSettings call({
    Object? demo = const $CopyWithPlaceholder(),
    Object? passwordManagedByEnv = const $CopyWithPlaceholder(),
    Object? viewerCanSend = const $CopyWithPlaceholder(),
  }) {
    return AuthSettings(
      demo: demo == const $CopyWithPlaceholder()
          ? _value.demo
          // ignore: cast_nullable_to_non_nullable
          : demo as bool,
      passwordManagedByEnv: passwordManagedByEnv == const $CopyWithPlaceholder()
          ? _value.passwordManagedByEnv
          // ignore: cast_nullable_to_non_nullable
          : passwordManagedByEnv as bool,
      viewerCanSend: viewerCanSend == const $CopyWithPlaceholder()
          ? _value.viewerCanSend
          // ignore: cast_nullable_to_non_nullable
          : viewerCanSend as bool,
    );
  }
}

extension $AuthSettingsCopyWith on AuthSettings {
  /// Returns a callable class that can be used as follows: `instanceOfAuthSettings.copyWith(...)` or like so:`instanceOfAuthSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuthSettingsCWProxy get copyWith => _$AuthSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSettings _$AuthSettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AuthSettings',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'demo',
            'password_managed_by_env',
            'viewer_can_send',
          ],
        );
        final val = AuthSettings(
          demo: $checkedConvert('demo', (v) => v as bool),
          passwordManagedByEnv: $checkedConvert(
            'password_managed_by_env',
            (v) => v as bool,
          ),
          viewerCanSend: $checkedConvert('viewer_can_send', (v) => v as bool),
        );
        return val;
      },
      fieldKeyMap: const {
        'passwordManagedByEnv': 'password_managed_by_env',
        'viewerCanSend': 'viewer_can_send',
      },
    );

Map<String, dynamic> _$AuthSettingsToJson(AuthSettings instance) =>
    <String, dynamic>{
      'demo': instance.demo,
      'password_managed_by_env': instance.passwordManagedByEnv,
      'viewer_can_send': instance.viewerCanSend,
    };
