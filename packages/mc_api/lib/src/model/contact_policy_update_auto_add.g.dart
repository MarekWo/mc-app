// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_policy_update_auto_add.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactPolicyUpdateAutoAddCWProxy {
  ContactPolicyUpdateAutoAdd hopLimit(int? hopLimit);

  ContactPolicyUpdateAutoAdd overwriteOldest(bool? overwriteOldest);

  ContactPolicyUpdateAutoAdd types(ContactPolicyUpdateAutoAddTypes? types);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyUpdateAutoAdd(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyUpdateAutoAdd(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyUpdateAutoAdd call({
    int? hopLimit,
    bool? overwriteOldest,
    ContactPolicyUpdateAutoAddTypes? types,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactPolicyUpdateAutoAdd.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactPolicyUpdateAutoAdd.copyWith.fieldName(...)`
class _$ContactPolicyUpdateAutoAddCWProxyImpl
    implements _$ContactPolicyUpdateAutoAddCWProxy {
  const _$ContactPolicyUpdateAutoAddCWProxyImpl(this._value);

  final ContactPolicyUpdateAutoAdd _value;

  @override
  ContactPolicyUpdateAutoAdd hopLimit(int? hopLimit) =>
      this(hopLimit: hopLimit);

  @override
  ContactPolicyUpdateAutoAdd overwriteOldest(bool? overwriteOldest) =>
      this(overwriteOldest: overwriteOldest);

  @override
  ContactPolicyUpdateAutoAdd types(ContactPolicyUpdateAutoAddTypes? types) =>
      this(types: types);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyUpdateAutoAdd(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyUpdateAutoAdd(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyUpdateAutoAdd call({
    Object? hopLimit = const $CopyWithPlaceholder(),
    Object? overwriteOldest = const $CopyWithPlaceholder(),
    Object? types = const $CopyWithPlaceholder(),
  }) {
    return ContactPolicyUpdateAutoAdd(
      hopLimit: hopLimit == const $CopyWithPlaceholder()
          ? _value.hopLimit
          // ignore: cast_nullable_to_non_nullable
          : hopLimit as int?,
      overwriteOldest: overwriteOldest == const $CopyWithPlaceholder()
          ? _value.overwriteOldest
          // ignore: cast_nullable_to_non_nullable
          : overwriteOldest as bool?,
      types: types == const $CopyWithPlaceholder()
          ? _value.types
          // ignore: cast_nullable_to_non_nullable
          : types as ContactPolicyUpdateAutoAddTypes?,
    );
  }
}

extension $ContactPolicyUpdateAutoAddCopyWith on ContactPolicyUpdateAutoAdd {
  /// Returns a callable class that can be used as follows: `instanceOfContactPolicyUpdateAutoAdd.copyWith(...)` or like so:`instanceOfContactPolicyUpdateAutoAdd.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactPolicyUpdateAutoAddCWProxy get copyWith =>
      _$ContactPolicyUpdateAutoAddCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactPolicyUpdateAutoAdd _$ContactPolicyUpdateAutoAddFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ContactPolicyUpdateAutoAdd',
  json,
  ($checkedConvert) {
    final val = ContactPolicyUpdateAutoAdd(
      hopLimit: $checkedConvert('hop_limit', (v) => (v as num?)?.toInt()),
      overwriteOldest: $checkedConvert('overwrite_oldest', (v) => v as bool?),
      types: $checkedConvert(
        'types',
        (v) => v == null
            ? null
            : ContactPolicyUpdateAutoAddTypes.fromJson(
                v as Map<String, dynamic>,
              ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'hopLimit': 'hop_limit',
    'overwriteOldest': 'overwrite_oldest',
  },
);

Map<String, dynamic> _$ContactPolicyUpdateAutoAddToJson(
  ContactPolicyUpdateAutoAdd instance,
) => <String, dynamic>{
  'hop_limit': ?instance.hopLimit,
  'overwrite_oldest': ?instance.overwriteOldest,
  'types': ?instance.types?.toJson(),
};
