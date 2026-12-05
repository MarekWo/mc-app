// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_changed.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PasswordChangedCWProxy {
  PasswordChanged changed(bool changed);

  PasswordChanged sessionsEnded(int sessionsEnded);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PasswordChanged(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PasswordChanged(...).copyWith(id: 12, name: "My name")
  /// ````
  PasswordChanged call({bool changed, int sessionsEnded});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPasswordChanged.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPasswordChanged.copyWith.fieldName(...)`
class _$PasswordChangedCWProxyImpl implements _$PasswordChangedCWProxy {
  const _$PasswordChangedCWProxyImpl(this._value);

  final PasswordChanged _value;

  @override
  PasswordChanged changed(bool changed) => this(changed: changed);

  @override
  PasswordChanged sessionsEnded(int sessionsEnded) =>
      this(sessionsEnded: sessionsEnded);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PasswordChanged(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PasswordChanged(...).copyWith(id: 12, name: "My name")
  /// ````
  PasswordChanged call({
    Object? changed = const $CopyWithPlaceholder(),
    Object? sessionsEnded = const $CopyWithPlaceholder(),
  }) {
    return PasswordChanged(
      changed: changed == const $CopyWithPlaceholder()
          ? _value.changed
          // ignore: cast_nullable_to_non_nullable
          : changed as bool,
      sessionsEnded: sessionsEnded == const $CopyWithPlaceholder()
          ? _value.sessionsEnded
          // ignore: cast_nullable_to_non_nullable
          : sessionsEnded as int,
    );
  }
}

extension $PasswordChangedCopyWith on PasswordChanged {
  /// Returns a callable class that can be used as follows: `instanceOfPasswordChanged.copyWith(...)` or like so:`instanceOfPasswordChanged.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PasswordChangedCWProxy get copyWith => _$PasswordChangedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordChanged _$PasswordChangedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PasswordChanged', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['changed', 'sessions_ended']);
      final val = PasswordChanged(
        changed: $checkedConvert('changed', (v) => v as bool),
        sessionsEnded: $checkedConvert(
          'sessions_ended',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'sessionsEnded': 'sessions_ended'});

Map<String, dynamic> _$PasswordChangedToJson(PasswordChanged instance) =>
    <String, dynamic>{
      'changed': instance.changed,
      'sessions_ended': instance.sessionsEnded,
    };
