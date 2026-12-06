// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notify_frame.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotifyFrameCWProxy {
  NotifyFrame conversation(String? conversation);

  NotifyFrame cursor(String? cursor);

  NotifyFrame message(String message);

  NotifyFrame preview(String preview);

  NotifyFrame profile(NotifyFrameProfile? profile);

  NotifyFrame radio(String? radio);

  NotifyFrame reason(NotifyFrameReasonEnum reason);

  NotifyFrame sender(String sender);

  NotifyFrame sound(bool sound);

  NotifyFrame title(String title);

  NotifyFrame ts(int? ts);

  NotifyFrame txtType(int txtType);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifyFrame(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifyFrame(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifyFrame call({
    String? conversation,
    String? cursor,
    String message,
    String preview,
    NotifyFrameProfile? profile,
    String? radio,
    NotifyFrameReasonEnum reason,
    String sender,
    bool sound,
    String title,
    int? ts,
    int txtType,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfNotifyFrame.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfNotifyFrame.copyWith.fieldName(...)`
class _$NotifyFrameCWProxyImpl implements _$NotifyFrameCWProxy {
  const _$NotifyFrameCWProxyImpl(this._value);

  final NotifyFrame _value;

  @override
  NotifyFrame conversation(String? conversation) =>
      this(conversation: conversation);

  @override
  NotifyFrame cursor(String? cursor) => this(cursor: cursor);

  @override
  NotifyFrame message(String message) => this(message: message);

  @override
  NotifyFrame preview(String preview) => this(preview: preview);

  @override
  NotifyFrame profile(NotifyFrameProfile? profile) => this(profile: profile);

  @override
  NotifyFrame radio(String? radio) => this(radio: radio);

  @override
  NotifyFrame reason(NotifyFrameReasonEnum reason) => this(reason: reason);

  @override
  NotifyFrame sender(String sender) => this(sender: sender);

  @override
  NotifyFrame sound(bool sound) => this(sound: sound);

  @override
  NotifyFrame title(String title) => this(title: title);

  @override
  NotifyFrame ts(int? ts) => this(ts: ts);

  @override
  NotifyFrame txtType(int txtType) => this(txtType: txtType);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `NotifyFrame(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// NotifyFrame(...).copyWith(id: 12, name: "My name")
  /// ````
  NotifyFrame call({
    Object? conversation = const $CopyWithPlaceholder(),
    Object? cursor = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? preview = const $CopyWithPlaceholder(),
    Object? profile = const $CopyWithPlaceholder(),
    Object? radio = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? sender = const $CopyWithPlaceholder(),
    Object? sound = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? ts = const $CopyWithPlaceholder(),
    Object? txtType = const $CopyWithPlaceholder(),
  }) {
    return NotifyFrame(
      conversation: conversation == const $CopyWithPlaceholder()
          ? _value.conversation
          // ignore: cast_nullable_to_non_nullable
          : conversation as String?,
      cursor: cursor == const $CopyWithPlaceholder()
          ? _value.cursor
          // ignore: cast_nullable_to_non_nullable
          : cursor as String?,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      preview: preview == const $CopyWithPlaceholder()
          ? _value.preview
          // ignore: cast_nullable_to_non_nullable
          : preview as String,
      profile: profile == const $CopyWithPlaceholder()
          ? _value.profile
          // ignore: cast_nullable_to_non_nullable
          : profile as NotifyFrameProfile?,
      radio: radio == const $CopyWithPlaceholder()
          ? _value.radio
          // ignore: cast_nullable_to_non_nullable
          : radio as String?,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as NotifyFrameReasonEnum,
      sender: sender == const $CopyWithPlaceholder()
          ? _value.sender
          // ignore: cast_nullable_to_non_nullable
          : sender as String,
      sound: sound == const $CopyWithPlaceholder()
          ? _value.sound
          // ignore: cast_nullable_to_non_nullable
          : sound as bool,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      ts: ts == const $CopyWithPlaceholder()
          ? _value.ts
          // ignore: cast_nullable_to_non_nullable
          : ts as int?,
      txtType: txtType == const $CopyWithPlaceholder()
          ? _value.txtType
          // ignore: cast_nullable_to_non_nullable
          : txtType as int,
    );
  }
}

extension $NotifyFrameCopyWith on NotifyFrame {
  /// Returns a callable class that can be used as follows: `instanceOfNotifyFrame.copyWith(...)` or like so:`instanceOfNotifyFrame.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotifyFrameCWProxy get copyWith => _$NotifyFrameCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotifyFrame _$NotifyFrameFromJson(Map<String, dynamic> json) =>
    $checkedCreate('NotifyFrame', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'conversation',
          'message',
          'preview',
          'profile',
          'reason',
          'sender',
          'sound',
          'title',
          'ts',
          'txt_type',
        ],
      );
      final val = NotifyFrame(
        conversation: $checkedConvert('conversation', (v) => v as String?),
        cursor: $checkedConvert('cursor', (v) => v as String?),
        message: $checkedConvert('message', (v) => v as String),
        preview: $checkedConvert('preview', (v) => v as String),
        profile: $checkedConvert(
          'profile',
          (v) => v == null
              ? null
              : NotifyFrameProfile.fromJson(v as Map<String, dynamic>),
        ),
        radio: $checkedConvert('radio', (v) => v as String?),
        reason: $checkedConvert(
          'reason',
          (v) => $enumDecode(
            _$NotifyFrameReasonEnumEnumMap,
            v,
            unknownValue: NotifyFrameReasonEnum.unknownDefaultOpenApi,
          ),
        ),
        sender: $checkedConvert('sender', (v) => v as String),
        sound: $checkedConvert('sound', (v) => v as bool),
        title: $checkedConvert('title', (v) => v as String),
        ts: $checkedConvert('ts', (v) => (v as num?)?.toInt()),
        txtType: $checkedConvert('txt_type', (v) => (v as num).toInt()),
      );
      return val;
    }, fieldKeyMap: const {'txtType': 'txt_type'});

Map<String, dynamic> _$NotifyFrameToJson(NotifyFrame instance) =>
    <String, dynamic>{
      'conversation': instance.conversation,
      'cursor': ?instance.cursor,
      'message': instance.message,
      'preview': instance.preview,
      'profile': instance.profile?.toJson(),
      'radio': ?instance.radio,
      'reason': _$NotifyFrameReasonEnumEnumMap[instance.reason]!,
      'sender': instance.sender,
      'sound': instance.sound,
      'title': instance.title,
      'ts': instance.ts,
      'txt_type': instance.txtType,
    };

const _$NotifyFrameReasonEnumEnumMap = {
  NotifyFrameReasonEnum.channel: 'channel',
  NotifyFrameReasonEnum.profile: 'profile',
  NotifyFrameReasonEnum.dm: 'dm',
  NotifyFrameReasonEnum.room: 'room',
  NotifyFrameReasonEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
