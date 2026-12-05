// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notify_frame_profile.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotifyFrameProfileCWProxy {
  NotifyFrameProfile id(String id);

  NotifyFrameProfile name(String? name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifyFrameProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifyFrameProfile(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifyFrameProfile call({String id, String? name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotifyFrameProfile.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotifyFrameProfile.copyWith.fieldName(...)`
class _$NotifyFrameProfileCWProxyImpl implements _$NotifyFrameProfileCWProxy {
  const _$NotifyFrameProfileCWProxyImpl(this._value);

  final NotifyFrameProfile _value;

  @override
  NotifyFrameProfile id(String id) => this(id: id);

  @override
  NotifyFrameProfile name(String? name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifyFrameProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifyFrameProfile(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifyFrameProfile call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return NotifyFrameProfile(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
    );
  }
}

extension $NotifyFrameProfileCopyWith on NotifyFrameProfile {
  /// Returns a callable class that can be used as follows: `instanceOfNotifyFrameProfile.copyWith(...)` or like so:`instanceOfNotifyFrameProfile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotifyFrameProfileCWProxy get copyWith =>
      _$NotifyFrameProfileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotifyFrameProfile _$NotifyFrameProfileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NotifyFrameProfile', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name']);
      final val = NotifyFrameProfile(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$NotifyFrameProfileToJson(NotifyFrameProfile instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
