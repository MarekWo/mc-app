// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_auto_add_types.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactAutoAddTypesCWProxy {
  ContactAutoAddTypes chat(bool? chat);

  ContactAutoAddTypes repeater(bool? repeater);

  ContactAutoAddTypes room(bool? room);

  ContactAutoAddTypes sensor(bool? sensor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactAutoAddTypes(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactAutoAddTypes(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactAutoAddTypes call({
    bool? chat,
    bool? repeater,
    bool? room,
    bool? sensor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactAutoAddTypes.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactAutoAddTypes.copyWith.fieldName(...)`
class _$ContactAutoAddTypesCWProxyImpl implements _$ContactAutoAddTypesCWProxy {
  const _$ContactAutoAddTypesCWProxyImpl(this._value);

  final ContactAutoAddTypes _value;

  @override
  ContactAutoAddTypes chat(bool? chat) => this(chat: chat);

  @override
  ContactAutoAddTypes repeater(bool? repeater) => this(repeater: repeater);

  @override
  ContactAutoAddTypes room(bool? room) => this(room: room);

  @override
  ContactAutoAddTypes sensor(bool? sensor) => this(sensor: sensor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactAutoAddTypes(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactAutoAddTypes(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactAutoAddTypes call({
    Object? chat = const $CopyWithPlaceholder(),
    Object? repeater = const $CopyWithPlaceholder(),
    Object? room = const $CopyWithPlaceholder(),
    Object? sensor = const $CopyWithPlaceholder(),
  }) {
    return ContactAutoAddTypes(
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

extension $ContactAutoAddTypesCopyWith on ContactAutoAddTypes {
  /// Returns a callable class that can be used as follows: `instanceOfContactAutoAddTypes.copyWith(...)` or like so:`instanceOfContactAutoAddTypes.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactAutoAddTypesCWProxy get copyWith =>
      _$ContactAutoAddTypesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactAutoAddTypes _$ContactAutoAddTypesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactAutoAddTypes', json, ($checkedConvert) {
      final val = ContactAutoAddTypes(
        chat: $checkedConvert('chat', (v) => v as bool?),
        repeater: $checkedConvert('repeater', (v) => v as bool?),
        room: $checkedConvert('room', (v) => v as bool?),
        sensor: $checkedConvert('sensor', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$ContactAutoAddTypesToJson(
  ContactAutoAddTypes instance,
) => <String, dynamic>{
  'chat': ?instance.chat,
  'repeater': ?instance.repeater,
  'room': ?instance.room,
  'sensor': ?instance.sensor,
};
