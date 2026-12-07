// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_auto_add.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactAutoAddCWProxy {
  ContactAutoAdd hopLimit(int? hopLimit);

  ContactAutoAdd overwriteOldest(bool? overwriteOldest);

  ContactAutoAdd supported(bool supported);

  ContactAutoAdd types(ContactAutoAddTypes? types);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactAutoAdd(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactAutoAdd(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactAutoAdd call({
    int? hopLimit,
    bool? overwriteOldest,
    bool supported,
    ContactAutoAddTypes? types,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactAutoAdd.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactAutoAdd.copyWith.fieldName(...)`
class _$ContactAutoAddCWProxyImpl implements _$ContactAutoAddCWProxy {
  const _$ContactAutoAddCWProxyImpl(this._value);

  final ContactAutoAdd _value;

  @override
  ContactAutoAdd hopLimit(int? hopLimit) => this(hopLimit: hopLimit);

  @override
  ContactAutoAdd overwriteOldest(bool? overwriteOldest) =>
      this(overwriteOldest: overwriteOldest);

  @override
  ContactAutoAdd supported(bool supported) => this(supported: supported);

  @override
  ContactAutoAdd types(ContactAutoAddTypes? types) => this(types: types);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactAutoAdd(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactAutoAdd(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactAutoAdd call({
    Object? hopLimit = const $CopyWithPlaceholder(),
    Object? overwriteOldest = const $CopyWithPlaceholder(),
    Object? supported = const $CopyWithPlaceholder(),
    Object? types = const $CopyWithPlaceholder(),
  }) {
    return ContactAutoAdd(
      hopLimit: hopLimit == const $CopyWithPlaceholder()
          ? _value.hopLimit
          // ignore: cast_nullable_to_non_nullable
          : hopLimit as int?,
      overwriteOldest: overwriteOldest == const $CopyWithPlaceholder()
          ? _value.overwriteOldest
          // ignore: cast_nullable_to_non_nullable
          : overwriteOldest as bool?,
      supported: supported == const $CopyWithPlaceholder()
          ? _value.supported
          // ignore: cast_nullable_to_non_nullable
          : supported as bool,
      types: types == const $CopyWithPlaceholder()
          ? _value.types
          // ignore: cast_nullable_to_non_nullable
          : types as ContactAutoAddTypes?,
    );
  }
}

extension $ContactAutoAddCopyWith on ContactAutoAdd {
  /// Returns a callable class that can be used as follows: `instanceOfContactAutoAdd.copyWith(...)` or like so:`instanceOfContactAutoAdd.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactAutoAddCWProxy get copyWith => _$ContactAutoAddCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactAutoAdd _$ContactAutoAddFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ContactAutoAdd',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'hop_limit',
            'overwrite_oldest',
            'supported',
            'types',
          ],
        );
        final val = ContactAutoAdd(
          hopLimit: $checkedConvert('hop_limit', (v) => (v as num?)?.toInt()),
          overwriteOldest: $checkedConvert(
            'overwrite_oldest',
            (v) => v as bool?,
          ),
          supported: $checkedConvert('supported', (v) => v as bool),
          types: $checkedConvert(
            'types',
            (v) => v == null
                ? null
                : ContactAutoAddTypes.fromJson(v as Map<String, dynamic>),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'hopLimit': 'hop_limit',
        'overwriteOldest': 'overwrite_oldest',
      },
    );

Map<String, dynamic> _$ContactAutoAddToJson(ContactAutoAdd instance) =>
    <String, dynamic>{
      'hop_limit': instance.hopLimit,
      'overwrite_oldest': instance.overwriteOldest,
      'supported': instance.supported,
      'types': instance.types?.toJson(),
    };
