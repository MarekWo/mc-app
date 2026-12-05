// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuthSettingsUpdateCWProxy {
  AuthSettingsUpdate viewerCanSend(bool? viewerCanSend);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthSettingsUpdate call({bool? viewerCanSend});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuthSettingsUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuthSettingsUpdate.copyWith.fieldName(...)`
class _$AuthSettingsUpdateCWProxyImpl implements _$AuthSettingsUpdateCWProxy {
  const _$AuthSettingsUpdateCWProxyImpl(this._value);

  final AuthSettingsUpdate _value;

  @override
  AuthSettingsUpdate viewerCanSend(bool? viewerCanSend) =>
      this(viewerCanSend: viewerCanSend);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuthSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuthSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  AuthSettingsUpdate call({
    Object? viewerCanSend = const $CopyWithPlaceholder(),
  }) {
    return AuthSettingsUpdate(
      viewerCanSend: viewerCanSend == const $CopyWithPlaceholder()
          ? _value.viewerCanSend
          // ignore: cast_nullable_to_non_nullable
          : viewerCanSend as bool?,
    );
  }
}

extension $AuthSettingsUpdateCopyWith on AuthSettingsUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfAuthSettingsUpdate.copyWith(...)` or like so:`instanceOfAuthSettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuthSettingsUpdateCWProxy get copyWith =>
      _$AuthSettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSettingsUpdate _$AuthSettingsUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuthSettingsUpdate', json, ($checkedConvert) {
      final val = AuthSettingsUpdate(
        viewerCanSend: $checkedConvert('viewer_can_send', (v) => v as bool?),
      );
      return val;
    }, fieldKeyMap: const {'viewerCanSend': 'viewer_can_send'});

Map<String, dynamic> _$AuthSettingsUpdateToJson(AuthSettingsUpdate instance) =>
    <String, dynamic>{'viewer_can_send': ?instance.viewerCanSend};
