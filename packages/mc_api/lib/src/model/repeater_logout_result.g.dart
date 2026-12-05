// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_logout_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterLogoutResultCWProxy {
  RepeaterLogoutResult loggedOut(bool loggedOut);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterLogoutResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterLogoutResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterLogoutResult call({bool loggedOut});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterLogoutResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterLogoutResult.copyWith.fieldName(...)`
class _$RepeaterLogoutResultCWProxyImpl
    implements _$RepeaterLogoutResultCWProxy {
  const _$RepeaterLogoutResultCWProxyImpl(this._value);

  final RepeaterLogoutResult _value;

  @override
  RepeaterLogoutResult loggedOut(bool loggedOut) => this(loggedOut: loggedOut);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterLogoutResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterLogoutResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterLogoutResult call({
    Object? loggedOut = const $CopyWithPlaceholder(),
  }) {
    return RepeaterLogoutResult(
      loggedOut: loggedOut == const $CopyWithPlaceholder()
          ? _value.loggedOut
          // ignore: cast_nullable_to_non_nullable
          : loggedOut as bool,
    );
  }
}

extension $RepeaterLogoutResultCopyWith on RepeaterLogoutResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterLogoutResult.copyWith(...)` or like so:`instanceOfRepeaterLogoutResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterLogoutResultCWProxy get copyWith =>
      _$RepeaterLogoutResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterLogoutResult _$RepeaterLogoutResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RepeaterLogoutResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['logged_out']);
  final val = RepeaterLogoutResult(
    loggedOut: $checkedConvert('logged_out', (v) => v as bool),
  );
  return val;
}, fieldKeyMap: const {'loggedOut': 'logged_out'});

Map<String, dynamic> _$RepeaterLogoutResultToJson(
  RepeaterLogoutResult instance,
) => <String, dynamic>{'logged_out': instance.loggedOut};
