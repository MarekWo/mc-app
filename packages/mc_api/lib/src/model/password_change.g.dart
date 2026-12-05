// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_change.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PasswordChangeCWProxy {
  PasswordChange current(String current);

  PasswordChange new_(String new_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PasswordChange(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PasswordChange(...).copyWith(id: 12, name: "My name")
  /// ````
  PasswordChange call({String current, String new_});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPasswordChange.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPasswordChange.copyWith.fieldName(...)`
class _$PasswordChangeCWProxyImpl implements _$PasswordChangeCWProxy {
  const _$PasswordChangeCWProxyImpl(this._value);

  final PasswordChange _value;

  @override
  PasswordChange current(String current) => this(current: current);

  @override
  PasswordChange new_(String new_) => this(new_: new_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PasswordChange(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PasswordChange(...).copyWith(id: 12, name: "My name")
  /// ````
  PasswordChange call({
    Object? current = const $CopyWithPlaceholder(),
    Object? new_ = const $CopyWithPlaceholder(),
  }) {
    return PasswordChange(
      current: current == const $CopyWithPlaceholder()
          ? _value.current
          // ignore: cast_nullable_to_non_nullable
          : current as String,
      new_: new_ == const $CopyWithPlaceholder()
          ? _value.new_
          // ignore: cast_nullable_to_non_nullable
          : new_ as String,
    );
  }
}

extension $PasswordChangeCopyWith on PasswordChange {
  /// Returns a callable class that can be used as follows: `instanceOfPasswordChange.copyWith(...)` or like so:`instanceOfPasswordChange.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PasswordChangeCWProxy get copyWith => _$PasswordChangeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordChange _$PasswordChangeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PasswordChange', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['current', 'new']);
      final val = PasswordChange(
        current: $checkedConvert('current', (v) => v as String),
        new_: $checkedConvert('new', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'new_': 'new'});

Map<String, dynamic> _$PasswordChangeToJson(PasswordChange instance) =>
    <String, dynamic>{'current': instance.current, 'new': instance.new_};
