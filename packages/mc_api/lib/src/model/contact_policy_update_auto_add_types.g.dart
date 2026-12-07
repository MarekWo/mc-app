// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_policy_update_auto_add_types.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactPolicyUpdateAutoAddTypesCWProxy {
  ContactPolicyUpdateAutoAddTypes chat(bool? chat);

  ContactPolicyUpdateAutoAddTypes repeater(bool? repeater);

  ContactPolicyUpdateAutoAddTypes room(bool? room);

  ContactPolicyUpdateAutoAddTypes sensor(bool? sensor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyUpdateAutoAddTypes(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyUpdateAutoAddTypes(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyUpdateAutoAddTypes call({
    bool? chat,
    bool? repeater,
    bool? room,
    bool? sensor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactPolicyUpdateAutoAddTypes.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactPolicyUpdateAutoAddTypes.copyWith.fieldName(...)`
class _$ContactPolicyUpdateAutoAddTypesCWProxyImpl
    implements _$ContactPolicyUpdateAutoAddTypesCWProxy {
  const _$ContactPolicyUpdateAutoAddTypesCWProxyImpl(this._value);

  final ContactPolicyUpdateAutoAddTypes _value;

  @override
  ContactPolicyUpdateAutoAddTypes chat(bool? chat) => this(chat: chat);

  @override
  ContactPolicyUpdateAutoAddTypes repeater(bool? repeater) =>
      this(repeater: repeater);

  @override
  ContactPolicyUpdateAutoAddTypes room(bool? room) => this(room: room);

  @override
  ContactPolicyUpdateAutoAddTypes sensor(bool? sensor) => this(sensor: sensor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactPolicyUpdateAutoAddTypes(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactPolicyUpdateAutoAddTypes(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactPolicyUpdateAutoAddTypes call({
    Object? chat = const $CopyWithPlaceholder(),
    Object? repeater = const $CopyWithPlaceholder(),
    Object? room = const $CopyWithPlaceholder(),
    Object? sensor = const $CopyWithPlaceholder(),
  }) {
    return ContactPolicyUpdateAutoAddTypes(
      chat: chat == const $CopyWithPlaceholder()
          ? _value.chat
          // ignore: cast_nullable_to_non_nullable
          : chat as bool?,
      repeater: repeater == const $CopyWithPlaceholder()
          ? _value.repeater
          // ignore: cast_nullable_to_non_nullable
          : repeater as bool?,
      room: room == const $CopyWithPlaceholder()
          ? _value.room
          // ignore: cast_nullable_to_non_nullable
          : room as bool?,
      sensor: sensor == const $CopyWithPlaceholder()
          ? _value.sensor
          // ignore: cast_nullable_to_non_nullable
          : sensor as bool?,
    );
  }
}

extension $ContactPolicyUpdateAutoAddTypesCopyWith
    on ContactPolicyUpdateAutoAddTypes {
  /// Returns a callable class that can be used as follows: `instanceOfContactPolicyUpdateAutoAddTypes.copyWith(...)` or like so:`instanceOfContactPolicyUpdateAutoAddTypes.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactPolicyUpdateAutoAddTypesCWProxy get copyWith =>
      _$ContactPolicyUpdateAutoAddTypesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactPolicyUpdateAutoAddTypes _$ContactPolicyUpdateAutoAddTypesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ContactPolicyUpdateAutoAddTypes', json, ($checkedConvert) {
  final val = ContactPolicyUpdateAutoAddTypes(
    chat: $checkedConvert('chat', (v) => v as bool?),
    repeater: $checkedConvert('repeater', (v) => v as bool?),
    room: $checkedConvert('room', (v) => v as bool?),
    sensor: $checkedConvert('sensor', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$ContactPolicyUpdateAutoAddTypesToJson(
  ContactPolicyUpdateAutoAddTypes instance,
) => <String, dynamic>{
  'chat': ?instance.chat,
  'repeater': ?instance.repeater,
  'room': ?instance.room,
  'sensor': ?instance.sensor,
};
