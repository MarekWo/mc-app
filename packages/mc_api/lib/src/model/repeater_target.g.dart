// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_target.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterTargetCWProxy {
  RepeaterTarget publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterTarget(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterTarget(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterTarget call({String publicKey});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterTarget.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterTarget.copyWith.fieldName(...)`
class _$RepeaterTargetCWProxyImpl implements _$RepeaterTargetCWProxy {
  const _$RepeaterTargetCWProxyImpl(this._value);

  final RepeaterTarget _value;

  @override
  RepeaterTarget publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterTarget(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterTarget(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterTarget call({Object? publicKey = const $CopyWithPlaceholder()}) {
    return RepeaterTarget(
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $RepeaterTargetCopyWith on RepeaterTarget {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterTarget.copyWith(...)` or like so:`instanceOfRepeaterTarget.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterTargetCWProxy get copyWith => _$RepeaterTargetCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterTarget _$RepeaterTargetFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterTarget', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['public_key']);
      final val = RepeaterTarget(
        publicKey: $checkedConvert('public_key', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$RepeaterTargetToJson(RepeaterTarget instance) =>
    <String, dynamic>{'public_key': instance.publicKey};
