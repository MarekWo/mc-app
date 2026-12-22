// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_kept_back_reasons.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupKeptBackReasonsCWProxy {
  CleanupKeptBackReasons blocked(int blocked);

  CleanupKeptBackReasons directMessages(int directMessages);

  CleanupKeptBackReasons myRepeater(int myRepeater);

  CleanupKeptBackReasons protected(int protected);

  CleanupKeptBackReasons room(int room);

  CleanupKeptBackReasons savedPath(int savedPath);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupKeptBackReasons(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupKeptBackReasons(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupKeptBackReasons call({
    int blocked,
    int directMessages,
    int myRepeater,
    int protected,
    int room,
    int savedPath,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupKeptBackReasons.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupKeptBackReasons.copyWith.fieldName(...)`
class _$CleanupKeptBackReasonsCWProxyImpl
    implements _$CleanupKeptBackReasonsCWProxy {
  const _$CleanupKeptBackReasonsCWProxyImpl(this._value);

  final CleanupKeptBackReasons _value;

  @override
  CleanupKeptBackReasons blocked(int blocked) => this(blocked: blocked);

  @override
  CleanupKeptBackReasons directMessages(int directMessages) =>
      this(directMessages: directMessages);

  @override
  CleanupKeptBackReasons myRepeater(int myRepeater) =>
      this(myRepeater: myRepeater);

  @override
  CleanupKeptBackReasons protected(int protected) => this(protected: protected);

  @override
  CleanupKeptBackReasons room(int room) => this(room: room);

  @override
  CleanupKeptBackReasons savedPath(int savedPath) => this(savedPath: savedPath);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupKeptBackReasons(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupKeptBackReasons(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupKeptBackReasons call({
    Object? blocked = const $CopyWithPlaceholder(),
    Object? directMessages = const $CopyWithPlaceholder(),
    Object? myRepeater = const $CopyWithPlaceholder(),
    Object? protected = const $CopyWithPlaceholder(),
    Object? room = const $CopyWithPlaceholder(),
    Object? savedPath = const $CopyWithPlaceholder(),
  }) {
    return CleanupKeptBackReasons(
      blocked: blocked == const $CopyWithPlaceholder()
          ? _value.blocked
          // ignore: cast_nullable_to_non_nullable
          : blocked as int,
      directMessages: directMessages == const $CopyWithPlaceholder()
          ? _value.directMessages
          // ignore: cast_nullable_to_non_nullable
          : directMessages as int,
      myRepeater: myRepeater == const $CopyWithPlaceholder()
          ? _value.myRepeater
          // ignore: cast_nullable_to_non_nullable
          : myRepeater as int,
      protected: protected == const $CopyWithPlaceholder()
          ? _value.protected
          // ignore: cast_nullable_to_non_nullable
          : protected as int,
      room: room == const $CopyWithPlaceholder()
          ? _value.room
          // ignore: cast_nullable_to_non_nullable
          : room as int,
      savedPath: savedPath == const $CopyWithPlaceholder()
          ? _value.savedPath
          // ignore: cast_nullable_to_non_nullable
          : savedPath as int,
    );
  }
}

extension $CleanupKeptBackReasonsCopyWith on CleanupKeptBackReasons {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupKeptBackReasons.copyWith(...)` or like so:`instanceOfCleanupKeptBackReasons.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupKeptBackReasonsCWProxy get copyWith =>
      _$CleanupKeptBackReasonsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupKeptBackReasons _$CleanupKeptBackReasonsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'CleanupKeptBackReasons',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'blocked',
        'direct_messages',
        'my_repeater',
        'protected',
        'room',
        'saved_path',
      ],
    );
    final val = CleanupKeptBackReasons(
      blocked: $checkedConvert('blocked', (v) => (v as num).toInt()),
      directMessages: $checkedConvert(
        'direct_messages',
        (v) => (v as num).toInt(),
      ),
      myRepeater: $checkedConvert('my_repeater', (v) => (v as num).toInt()),
      protected: $checkedConvert('protected', (v) => (v as num).toInt()),
      room: $checkedConvert('room', (v) => (v as num).toInt()),
      savedPath: $checkedConvert('saved_path', (v) => (v as num).toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'directMessages': 'direct_messages',
    'myRepeater': 'my_repeater',
    'savedPath': 'saved_path',
  },
);

Map<String, dynamic> _$CleanupKeptBackReasonsToJson(
  CleanupKeptBackReasons instance,
) => <String, dynamic>{
  'blocked': instance.blocked,
  'direct_messages': instance.directMessages,
  'my_repeater': instance.myRepeater,
  'protected': instance.protected,
  'room': instance.room,
  'saved_path': instance.savedPath,
};
