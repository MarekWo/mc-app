// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterUpdateCWProxy {
  RepeaterUpdate password(String? password);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterUpdate call({String? password});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterUpdate.copyWith.fieldName(...)`
class _$RepeaterUpdateCWProxyImpl implements _$RepeaterUpdateCWProxy {
  const _$RepeaterUpdateCWProxyImpl(this._value);

  final RepeaterUpdate _value;

  @override
  RepeaterUpdate password(String? password) => this(password: password);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterUpdate call({Object? password = const $CopyWithPlaceholder()}) {
    return RepeaterUpdate(
      password: password == const $CopyWithPlaceholder()
          ? _value.password
          // ignore: cast_nullable_to_non_nullable
          : password as String?,
    );
  }
}

extension $RepeaterUpdateCopyWith on RepeaterUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterUpdate.copyWith(...)` or like so:`instanceOfRepeaterUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterUpdateCWProxy get copyWith => _$RepeaterUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterUpdate _$RepeaterUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterUpdate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['password']);
      final val = RepeaterUpdate(
        password: $checkedConvert('password', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RepeaterUpdateToJson(RepeaterUpdate instance) =>
    <String, dynamic>{'password': instance.password};
