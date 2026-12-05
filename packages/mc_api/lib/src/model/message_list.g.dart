// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MessageListCWProxy {
  MessageList messages(List<Message> messages);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessageList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessageList(...).copyWith(id: 12, name: "My name")
  /// ````
  MessageList call({List<Message> messages});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMessageList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMessageList.copyWith.fieldName(...)`
class _$MessageListCWProxyImpl implements _$MessageListCWProxy {
  const _$MessageListCWProxyImpl(this._value);

  final MessageList _value;

  @override
  MessageList messages(List<Message> messages) => this(messages: messages);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessageList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessageList(...).copyWith(id: 12, name: "My name")
  /// ````
  MessageList call({Object? messages = const $CopyWithPlaceholder()}) {
    return MessageList(
      messages: messages == const $CopyWithPlaceholder()
          ? _value.messages
          // ignore: cast_nullable_to_non_nullable
          : messages as List<Message>,
    );
  }
}

extension $MessageListCopyWith on MessageList {
  /// Returns a callable class that can be used as follows: `instanceOfMessageList.copyWith(...)` or like so:`instanceOfMessageList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MessageListCWProxy get copyWith => _$MessageListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageList _$MessageListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MessageList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['messages']);
      final val = MessageList(
        messages: $checkedConvert(
          'messages',
          (v) => (v as List<dynamic>)
              .map((e) => Message.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MessageListToJson(MessageList instance) =>
    <String, dynamic>{
      'messages': instance.messages.map((e) => e.toJson()).toList(),
    };
