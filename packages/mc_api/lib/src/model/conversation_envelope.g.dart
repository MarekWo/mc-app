// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ConversationEnvelopeCWProxy {
  ConversationEnvelope conversation(Conversation conversation);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ConversationEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ConversationEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ConversationEnvelope call({Conversation conversation});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfConversationEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfConversationEnvelope.copyWith.fieldName(...)`
class _$ConversationEnvelopeCWProxyImpl
    implements _$ConversationEnvelopeCWProxy {
  const _$ConversationEnvelopeCWProxyImpl(this._value);

  final ConversationEnvelope _value;

  @override
  ConversationEnvelope conversation(Conversation conversation) =>
      this(conversation: conversation);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ConversationEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ConversationEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  ConversationEnvelope call({
    Object? conversation = const $CopyWithPlaceholder(),
  }) {
    return ConversationEnvelope(
      conversation: conversation == const $CopyWithPlaceholder()
          ? _value.conversation
          // ignore: cast_nullable_to_non_nullable
          : conversation as Conversation,
    );
  }
}

extension $ConversationEnvelopeCopyWith on ConversationEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfConversationEnvelope.copyWith(...)` or like so:`instanceOfConversationEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ConversationEnvelopeCWProxy get copyWith =>
      _$ConversationEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationEnvelope _$ConversationEnvelopeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConversationEnvelope', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['conversation']);
  final val = ConversationEnvelope(
    conversation: $checkedConvert(
      'conversation',
      (v) => Conversation.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ConversationEnvelopeToJson(
  ConversationEnvelope instance,
) => <String, dynamic>{'conversation': instance.conversation.toJson()};
