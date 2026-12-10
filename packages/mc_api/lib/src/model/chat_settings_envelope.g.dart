// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_settings_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChatSettingsEnvelopeCWProxy {
  ChatSettingsEnvelope chat(ChatSettings chat);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChatSettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChatSettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ChatSettingsEnvelope call({ChatSettings chat});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChatSettingsEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChatSettingsEnvelope.copyWith.fieldName(...)`
class _$ChatSettingsEnvelopeCWProxyImpl
    implements _$ChatSettingsEnvelopeCWProxy {
  const _$ChatSettingsEnvelopeCWProxyImpl(this._value);

  final ChatSettingsEnvelope _value;

  @override
  ChatSettingsEnvelope chat(ChatSettings chat) => this(chat: chat);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChatSettingsEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChatSettingsEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ChatSettingsEnvelope call({Object? chat = const $CopyWithPlaceholder()}) {
    return ChatSettingsEnvelope(
      chat: chat == const $CopyWithPlaceholder()
          ? _value.chat
          // ignore: cast_nullable_to_non_nullable
          : chat as ChatSettings,
    );
  }
}

extension $ChatSettingsEnvelopeCopyWith on ChatSettingsEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfChatSettingsEnvelope.copyWith(...)` or like so:`instanceOfChatSettingsEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChatSettingsEnvelopeCWProxy get copyWith =>
      _$ChatSettingsEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatSettingsEnvelope _$ChatSettingsEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ChatSettingsEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['chat']);
  final val = ChatSettingsEnvelope(
    chat: $checkedConvert(
      'chat',
      (v) => ChatSettings.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ChatSettingsEnvelopeToJson(
  ChatSettingsEnvelope instance,
) => <String, dynamic>{'chat': instance.chat.toJson()};
